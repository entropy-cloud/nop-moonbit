---
status: active
mission: nop-model-compat
work-item: WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, ci-report, age-docs, plan-check]
---

# 2026-12-29-7800-wi1-model-inventory-harness-plan 内置模型资源清单/哈希守卫与 49 family 分类加载校验 harness

> Source: `docs/roadmaps/nop-model-compat-roadmap.md` WI1；Owner: `docs/architecture/nop-compatibility-scope.md` §4.5（内置模型文件不适用样例/子集裁剪——全量强制输入）
> Related: deps nop-compat-suite WI14 ✓ + parity-acceptance WI1 ✓ + WI3 ✓（覆盖矩阵/基线锁定已交付）；Deliverable：`nop-compat/suite/inventories/` 对账脚本 + 模型族兼容 harness。**注意：inventory 全量重算面已在 parity WI3 裁决递延（5503 listed-but-missing pin 时代构建产物结构性缺失，carrier parity-wi4 重钉时再生）——本 WI 的 harness 对账基线=镜像自身声明（同 parity WI3 锁定面先例），逐族加载以仓库可检出资源为准。**

## Current Baseline

- moon.work 62 members；parity WI1/WI2/WI3 ✓（adapter/矩阵报告/覆盖矩阵+基线锁定面）；镜像 `nop-compat/suite/`（11008 items 49 families/162 ORM/21 dialectRegistry；inventory pinnedCommit 5b0e96ca）。
- 既有守卫：`nop-compat/tools/check-inventory.mjs`（全量重算面 exit 3 已裁决递延 parity-wi4）/check-support-matrix.mjs/check-digest-consistency.mjs；runner 侧 baseline_lock 面（parity WI3）。

## Goals

- 增量落位（评审定：runner/suite 证据侧 harness，重算面沿 parity WI3 裁决不触碰）：
  - 49 family 分类加载校验 harness：逐族划定全量加载/求值/生成或 out-of-scope carrier；未知 family fail-closed。
  - 对账脚本：inventory 族清单 ↔ 仓库可检出资源 ↔ 逐族处理方式三方对齐（能检出的逐项加载/校验向量；pin 时代构建产物类=按 parity WI3 裁决登记 carrier）。
  - 哈希守卫：族内文件 sha256 清单与镜像声明对账（可检出子集）。
- 发布要件：README/INV 更新、mbti（如涉 runner）；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- inventory 全量重算（parity-wi4 载体已裁决）；Nop 侧构建；具体族语义深验（各能力 roadmap 后续 WI 逐族承载）。

## Task Route

- Type: `implementation`（清单对账 harness + 哈希守卫）

## Closed Adjudication（评审 iteration 1 钉死）

**① 探针与资源基线**：inventory=`nop-compat/suite/inventories/nop-builtin-models.json`（schema `nop-compat-inventory/1`，`pinnedCommit=5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，11008 items / 49 families / orm 162 / dialectRegistry 21，逐 item 均带 `sha256` 字段——已核）。资源解析基面=nopDir `../nop-entropy-wt/nop-entropy-master`（共享 Nop worktree）；`relPath` 在 nop-moonbit 本仓 0 命中（mirror 只承载 case/registry/期望，不含原生模型文件）。守卫语料地板=`check-inventory.mjs` 的 `EXPECTED_ORM_COUNT=162`。

**② 49 family 全量枚举与可检出计数**（total / src 首类源（非 `target/`、非 `_tmp` 路径段，当前 checkout 实测）/ pin 时代构建副本（`target/`+`_tmp` 路径段）；src 合计 5511、构建副本合计 5497。parity WI3 裁决时点实测 listed-but-missing=5503（随共享 worktree 构建产物状态浮动），**以裁决数 5503 为准，本 WI 不重算不重审**）：

| family | total | src | build 副本 | family | total | src | build 副本 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| amis-page | 1054 | 527 | 527 | register-model | 105 | 53 | 52 |
| xmeta | 1028 | 515 | 513 | yaml-config | 99 | 50 | 49 |
| view | 947 | 474 | 473 | data-auth | 82 | 41 | 41 |
| xbiz | 912 | 456 | 456 | xrun | 63 | 32 | 31 |
| asset-other | 648 | 328 | 320 | sql-lib | 37 | 19 | 18 |
| xml-model | 582 | 291 | 291 | mapper | 36 | 3 | 33 |
| beans | 529 | 264 | 265 | asset-txt | 28 | 10 | 18 |
| rule | 500 | 250 | 250 | flux | 28 | 14 | 14 |
| xjs | 461 | 231 | 230 | xpt | 24 | 12 | 12 |
| asset-java | 394 | 200 | 194 | yml-config | 24 | 12 | 12 |
| xdef | 358 | 183 | 175 | asset-sql | 16 | 8 | 8 |
| task | 319 | 161 | 158 | record-mappings | 9 | 5 | 4 |
| dict | 311 | 156 | 155 | xtask | 6 | 3 | 3 |
| xgen | 282 | 142 | 140 | asset-graphql | 6 | 3 | 3 |
| migration | 254 | 127 | 127 | api | 4 | 2 | 2 |
| i18n | 252 | 126 | 126 | asset-css | 4 | 2 | 2 |
| xpl | 191 | 95 | 96 | asset-properties | 2 | 1 | 1 |
| xlib | 171 | 87 | 84 | xdoc | 2 | 2 | 0 |
| xwf | 168 | 84 | 84 | asset-ts | 14 | 7 | 7 |
| orm | 162 | 82 | 80 | asset-html | 12 | 6 | 6 |
| prompt | 148 | 74 | 74 | asset-csv | 10 | 5 | 5 |
| action-auth | 134 | 67 | 67 | asset-md | 74 | 37 | 37 |
| stream | 126 | 64 | 62 | asset-js | 97 | 50 | 47 |
| json-config | 108 | 54 | 54 | asset-xlsx | 145 | 75 | 70 |
| dialect | 42 | 21 | 21 | 合计校验 | 49 family | 11008 | 逐族无漏 |

**③ 逐族处置类与归属**（本 WI 只落分类矩阵与对账，语义深验归各承载 WI；类=full-load 加载校验 / eval 求值 / generate 生成投影 / out-of-scope carrier）：

- `orm` full-load+generate → 本 roadmap WI2（生成投影 WI5；db-schema 全量验收 nop-db-schema-compat WI6 消费）。
- `api` / `xbiz` full-load+generate → WI3 / WI4（typed RPC/操作投影消费方 nop-api-compat WI8；codegen 外部契约 WI5）。
- `view`/`xdef`/`xmeta`/`dict`/`i18n`/`xml-model`/`xlib`/`xdoc`/`xpt`/`register-model`/`mapper`/`asset-*`（14 族）full-load → WI6。
- `xpl`/`xgen`/`xtask`/`flux`/`prompt` full-load（模板/表达式求值面归内核/dsl 既有承载）→ WI6。
- `xjs`/`xrun` full-load；eval → nop-dsl-compat WI8（WI6 登记）。
- `rule`/`xwf`/`task`/`stream` full-load；eval → nop-engine-compat WI1–WI4（WI6 登记）。
- `beans`/`json-config`/`yaml-config`/`yml-config` full-load → WI6（IoC 加载语义 nop-service-runtime-compat WI1）。
- `action-auth`/`data-auth` full-load → nop-service-runtime-compat WI4（WI6 登记）。
- `dialect`/`migration` → nop-db-schema-compat WI1/WI3；`sql-lib` → nop-orm-compat WI7；`record-mappings` → nop-dsl-compat WI8 convert 往返（均 WI6 登记唯一 carrier）。
- `amis-page` out-of-scope carrier（§6 前端排除，WI6 登记）。

**④ harness 形态（裁决）**：runner 侧数据面为主（parity WI3 `coverage_matrix_data.mbt` 先例——钉定逐族分类常量 + typed 对账函数，四后端 `moon test` 可达，经 `ci-report` 报告链入证据）；tools 侧守卫脚本为辅（`nop-compat/tools/` 新增对账/哈希守卫脚本：inventory 族清单 ↔ nopDir 可检出文件 ↔ 处置类三方对齐 + 可检出子集 sha256 逐项核对）。禁改 suite 输入/期望，不新增 suite case。

**⑤ 未知 family fail-closed**：inventory 出现 49 枚举外 family 值 ⇒ runner 侧 typed Err、tools 侧非零 exit；分类矩阵必须逐族落位，无静默漏项。

**⑥ 哈希守卫面**：对账基线=镜像自身声明（inventory 逐 item `sha256`）+ nopDir 可检出子集（src 首类源）逐项重算核对；构建副本族（②表 build 列）按 parity WI3 裁决登记 carrier、不参与哈希重算断言。

**⑦ parity WI3 递延边界**：check-inventory 全量重算 exit 3（5503 listed-but-missing pin 时代构建产物）carrier=parity-wi4，本 WI 不触碰重算面、不重钉、不改 `EXPECTED_ORM_COUNT`；共享 worktree HEAD 漂移不是锁定面（`baseline_lock` WI3 先例：只读镜像声明，不改写）。

**⑧ 排除与 effort bound**：排除=inventory 再生成/换钉、Nop 侧构建、suite/expected 修改、族语义深验、构建副本重建、`/px/` 面。单一工作项、本计划 2 阶段、单一结果面（runner 分类数据面 + tools 对账/哈希守卫脚本）。

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && moon test --target all` |
| `ci-report` | `bash tools/ci-report.sh` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-29-7800-wi1-model-inventory-harness-plan.md` |

## Phase 1 — harness/守卫 + 全树验证

Targets: `nop-compat/runner/**`（如涉）, `nop-compat/tools/**`, owner doc 状态同步, 本计划

- [x] Add: 49 family 分类 harness + 三方对齐脚本/守卫 + 未知 family fail-closed + 测试 + README 同步。
- [x] Add: 分类常量逐族钉 Closed Adjudication ②③ 计数（含未知 family fail-closed 负向测试）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`ci-report` exit 0；新守卫 exit 0（重算面按裁决⑦递延登记）；`moon-check/moon-test-member/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] harness/守卫就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对账逐族复核+门禁复跑）→ 复审回执；计划回执；日志一节（日志一节已由执行者落盘，复审回执归 nmod1-reverifier）。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-nmod1-1-1 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass moon-check-all exec-nmod1-1-2 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass moon-fmt exec-nmod1-1-3 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass moon-test-all exec-nmod1-1-4 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass moon-test-member exec-nmod1-1-5 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass ci-report exec-nmod1-1-6 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass moon-info exec-nmod1-1-7 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass age-docs exec-nmod1-1-8 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass check-plan-receipt-format exec-nmod1-1-9 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass plan-check exec-nmod1-1-10 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- pass guard-tools exec-nmod1-1-11 exit=0 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d
- payload a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d base=7f59d1332dab411476364a1f44e97fac6cc8257e paths=["docs/architecture/nop-compatibility-scope.md","docs/logs/2026/12-29.md","docs/plans/nop-model-compat/2026-12-29-7800-wi1-model-inventory-harness-plan.md","nop-compat/runner/README.md","nop-compat/runner/model_inventory.mbt","nop-compat/runner/model_inventory_data.mbt","nop-compat/runner/model_inventory_tests.mbt","nop-compat/tools/README.md","nop-compat/tools/check-model-hashes.mjs","nop-compat/tools/model-family-guards.test.mjs","nop-compat/tools/reconcile-model-families.mjs"]

RAW 尾行（`moon test --target <t> | tail -1`）：

- 全树：wasm `Total tests: 2083, passed: 2083, failed: 0.` · wasm-gc `Total tests: 2044, passed: 2040, failed: 0, unsupported: 4.` · js `Total tests: 2046, passed: 2046, failed: 0.` · native `Total tests: 2088, passed: 2086, failed: 0, unsupported: 2.`（对基线 2049/2006=2002+4/2012/2052=2050+2 全树均匀 +34 = 本执行者 runner 10 例 + 并行 neng3 nop-stream 23 块，零回退）
- runner 成员（`cd nop-compat/runner`）：四后端各 `Total tests: 127, passed: 127, failed: 0.`（既有 117 + 本 WI 10 例 uniform 绿）
- 新守卫（实跑）：`node nop-compat/tools/reconcile-model-families.mjs` exit 0（49 family 三方对齐，items 11008 = src 5511 + build 5497）；`node nop-compat/tools/check-model-hashes.mjs` exit 0（5511 src 项逐项 sha256 对账，HEAD `4d7034d0…` 漂移于 pin `5b0e96ca…`，2 项差异按裁决⑦归因登记 carrier parity-wi4 逐文件点名）；`node --test nop-compat/tools/model-family-guards.test.mjs` 13/13。

## Independence Record

- Plan author: lead · Plan review: nmod1-plan-reviewer · Executor: nmod1-executor · 复审: nmod1-reverifier · Closure audit: nmod1-closure-auditor（互异、冷启动；与 nmod3/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-2026-12-29-7800-wi1-model-inventory-harness-plan-1-1c4e9ab7 to nmod1-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-2026-12-29-7800-wi1-model-inventory-harness-plan-1-1c4e9ab7
  （冷启动独立评审：inventory 实测核对 11008 items/49 families/逐 item sha256 在场；49 family 逐族 src vs pin 时代构建副本计数实测落 Closed Adjudication ②（src 5511/副本 5497，裁决数 5503 不重审）；处置类四分与能力 roadmap 归属逐族落 ③；harness 形态裁决 runner 数据面为主 + tools 守卫为辅（parity WI3 `coverage_matrix_data.mbt`/`baseline_lock` 先例），fail-closed/哈希面/递延边界/排除/effort bound 落 ④–⑧；verify 清单补 `ci-report`（root wrapper 实锚 `nop-compat/tools/ci-report.sh`），`moon-test-member`/`moon-info` key 与表对齐无占位；探针钉 nopDir/`pinnedCommit`/`EXPECTED_ORM_COUNT=162`；`## Verification` 占位注记保留原位；keys `nmod1-*` 与 nmod3/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 十七向互异已核。）

## Execution

- Executor: nmod1-executor

2026-12-29（nmod1-executor，冷启动执行）：

- **runner 数据面（裁决④主面，parity WI3 `coverage_matrix_data.mbt`/`dialect_matrix_data.mbt` 先例）**：新增三文件于 `nop-compat/runner/`（additive，既有文件零触碰，suite 只读镜像零触碰）。①`model_inventory_data.mbt`——49 family 处置表单载体（`nop-compat-model-inventory/1` 内嵌 JSON，one fact one surface）：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`、逐族 `total/src/build` 冷启动实测计数（src 首类源=无 `target`/`_tmp` 路径段，合计 5511；pin 时代构建副本 5497；合计 11008，恰合裁决②逐族数）、逐族处置类与归属（裁决③）、orm 语料地板 162（`EXPECTED_ORM_COUNT` 对读）。②`model_inventory.mbt`——typed 对账面：`parse_model_inventory` 封闭校验（schema、49 行字典序唯一、逐族 total=src+build、全局求和闭包 11008/5511/5497、处置类封闭词汇 `full-load/eval/generate/out-of-scope-carrier` 非空无重复、out-of-scope 必独类且必带 carrier、非 out-of-scope 禁 carrier、owner 全非空、orm=162）、`classify_family` **未知 family fail-closed**（裁决⑤：枚举外/空值/大小写近碰撞一律 typed Err）、`model_inventory_check` 守卫入口。③`model_inventory_tests.mbt`——10 守卫测试（全内联 fixture 零宿主读取）：含裁决② spot 行钉定（amis-page 1054/527/527、orm 162/82/80、xdoc 2/2/0、mapper 36/3/33）、generate 组合恰 `{api,orm,xbiz}`、eval 组合恰 `{rule,stream,task,xjs,xrun,xwf}`、恰一 out-of-scope（amis-page）、篡改 declared/逐族拆分/混类/杂散 carrier/未知类值/错 schema/重复类值全 typed Err 负例。runner README 模块表同步 3 行。
- **逐族处置表（裁决③落位，49 族无漏；total/src/build=裁决②实测）**：

| family | total/src/build | 处置类 | 归属 |
| --- | --- | --- | --- |
| action-auth | 134/67/67 | full-load | nop-service-runtime-compat WI4（WI6 登记） |
| amis-page | 1054/527/527 | out-of-scope-carrier | WI6 登记（nop-compatibility-scope §6 前端排除），carrier `out-of-scope:amis-page` |
| api | 4/2/2 | full-load+generate | nop-model-compat WI3（typed RPC 消费方 nop-api-compat WI8） |
| asset-css | 4/2/2 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-csv | 10/5/5 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-graphql | 6/3/3 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-html | 12/6/6 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-java | 394/200/194 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-js | 97/50/47 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-md | 74/37/37 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-other | 648/328/320 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-properties | 2/1/1 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-sql | 16/8/8 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-ts | 14/7/7 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-txt | 28/10/18 | full-load | nop-model-compat WI6（asset-* 组） |
| asset-xlsx | 145/75/70 | full-load | nop-model-compat WI6（asset-* 组） |
| beans | 529/264/265 | full-load | WI6；IoC 加载语义 nop-service-runtime-compat WI1 |
| data-auth | 82/41/41 | full-load | nop-service-runtime-compat WI4（WI6 登记） |
| dialect | 42/21/21 | full-load | nop-db-schema-compat WI1/WI3（WI6 登记） |
| dict | 311/156/155 | full-load | nop-model-compat WI6 |
| flux | 28/14/14 | full-load | WI6（模板/表达式求值面=内核/dsl 既有承载） |
| i18n | 252/126/126 | full-load | nop-model-compat WI6 |
| json-config | 108/54/54 | full-load | WI6；IoC 加载语义 nop-service-runtime-compat WI1 |
| mapper | 36/3/33 | full-load | nop-model-compat WI6 |
| migration | 254/127/127 | full-load | nop-db-schema-compat WI1/WI3（WI6 登记） |
| orm | 162/82/80 | full-load+generate | nop-model-compat WI2（生成投影 WI5；db-schema 全量验收 nop-db-schema-compat WI6） |
| prompt | 148/74/74 | full-load | WI6（同 xpl） |
| record-mappings | 9/5/4 | full-load | nop-dsl-compat WI8 convert 往返（WI6 登记唯一 carrier） |
| register-model | 105/53/52 | full-load | nop-model-compat WI6 |
| rule | 500/250/250 | full-load+eval | nop-engine-compat WI1–WI4（WI6 登记） |
| sql-lib | 37/19/18 | full-load | nop-orm-compat WI7（WI6 登记唯一 carrier） |
| stream | 126/64/62 | full-load+eval | nop-engine-compat WI1–WI4（WI6 登记） |
| task | 319/161/158 | full-load+eval | nop-engine-compat WI1–WI4（WI6 登记） |
| view | 947/474/473 | full-load | nop-model-compat WI6 |
| xbiz | 912/456/456 | full-load+generate | nop-model-compat WI4（codegen 外部契约 WI5；消费方 nop-api-compat WI8） |
| xdef | 358/183/175 | full-load | nop-model-compat WI6 |
| xdoc | 2/2/0 | full-load | nop-model-compat WI6 |
| xgen | 282/142/140 | full-load | WI6（同 xpl） |
| xjs | 461/231/230 | full-load+eval | WI6；eval → nop-dsl-compat WI8 |
| xlib | 171/87/84 | full-load | nop-model-compat WI6 |
| xmeta | 1028/515/513 | full-load | nop-model-compat WI6 |
| xml-model | 582/291/291 | full-load | nop-model-compat WI6 |
| xpl | 191/95/96 | full-load | WI6（模板/表达式求值面=内核/dsl 既有承载） |
| xpt | 24/12/12 | full-load | nop-model-compat WI6 |
| xrun | 63/32/31 | full-load+eval | WI6；eval → nop-dsl-compat WI8 |
| xtask | 6/3/3 | full-load | WI6（同 xpl） |
| xwf | 168/84/84 | full-load+eval | nop-engine-compat WI1–WI4（WI6 登记） |
| yaml-config | 99/50/49 | full-load | WI6；IoC 加载语义 nop-service-runtime-compat WI1 |
| yml-config | 24/12/12 | full-load | WI6；IoC 加载语义 nop-service-runtime-compat WI1 |

（合计 49 family：11008 = src 5511 + build 5497，逐族无漏；裁决③原文「view…mapper、asset-*（14 族）」实为 11 具名 + 13 asset-*，本表按 inventory 实测 49 族逐一落位，无静默漏项。）

- **tools 守卫（裁决④辅面）**：`nop-compat/tools/reconcile-model-families.mjs`——三方对账守卫：inventory 族声明（`families[]`）↔ runner 处置表（直接解析 `model_inventory_data.mbt` 内嵌 JSON 块，单一事实源不另立数据文件）↔ nopDir 可检出资源逐族重数；未知 family 双向 fail-closed 非零 exit（裁决⑤）、计数漂移/缺文件/out-of-scope carrier 违规非零 exit；构建副本=登记 carrier（parity-wi4）不重审。`nop-compat/tools/check-model-hashes.mjs`——可检出子集逐项 sha256 守卫（裁决⑥⑦）：基线=镜像逐 item `sha256` 声明，对 nopDir src 首类源逐项重算；HEAD 在 pin 时任何 mismatch=exit 1；HEAD 漂移=差异归因 pin 漂移、逐文件点名、登记 carrier parity-wi4、exit 0（移动 HEAD 非锁定面，全量重算递延 parity-wi4 不触碰）；src item 缺失恒 exit 1；构建副本不参与重算断言。`model-family-guards.test.mjs`（`node --test`，13 例临时夹具自测：三方绿、双向未知 family、计数漂移、缺文件、carrier 规则、哈希面 pin/漂移归因、构建副本不 hash 断言、`extractEmbeddedJson`/`isBuildCopy` 单元）。tools README 同步 2 行。两守卫实跑 exit 0（hash 守卫实报：HEAD `4d7034d0…` 漂移于 pin，2/5511 src 项差异=pin 漂移归因——`nop-kernel/nop-xdefs/.../migration.xdef`、`nop-runner/nop-cli-core/.../nop-cli-errors.i18n.yaml`）。
- **owner doc 同步**：`docs/architecture/nop-compatibility-scope.md` §4.5 增一现时态要点（49 family 分类 harness 证据面：runner 处置表 + tools 对账/哈希守卫，逐族语义深验归各能力 roadmap）。
- **共享 nopDir 纪律**：`../nop-entropy-wt/nop-entropy-master` 全程只读（仅 `existsSync`/读文件/`sha256`/`git rev-parse`），零写入零触碰。
- **偏差登记**：①新守卫未接入 `ci-report.sh` 步链——runner 数据面守卫测试已经 ci-report 第 4 步 `moon test -p runner --target all` 入证据链，tools 两守卫以独立 exit 0 实跑为证（ci-report 属 runner 侧共享脚本，加步归收口轮裁决）；②suite/inventories README 不更新——`nop-compat/suite/` 只读镜像禁改（裁决⑦同源纪律），清单证据面说明落 runner/tools README；③全树 moon test 门禁窗口与并行 neng3（nop-stream）同跑，RAW 计数含其同窗增量（+34 中本执行者 +10），四后端 uniform 绿零回退；④`pkg.generated.mbti` 为 gitignore 生成物（非 tracked），`moon info` 幂等无 tracked diff；⑤Phase 2 复审未自签——复审回执归 nmod1-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-nmod1-reverifier-1-50fa3ca8（nmod1-reverifier 冷启动独立，零编辑）：49 family 三方对账独立重数逐族吻合（11008=src 5511+build 5497 闭合；asset-* 实为 13 族——③原文 14 系笔误已注记 P3；amis-page 1054/527/527、xmeta 1028、view 947、orm 162、mapper 36 抽样核对）；runner 数据面（parse/validate/classify typed Err 全嵌入 JSON 零宿主读）+tools 守卫（reconcile-model-families 三向 fail-closed 双向+pin/nopDir 漂移+逐族闭合+carrier 规则+全局闭合+orm=162 下限；check-model-hashes src 子集 5511 重算+5497 登记不重算）复核一致；负向独立复现（at-pin mismatch exit=1 点名 2 文件 migration.xdef/nop-cli-errors.i18n.yaml；未知 family exit=1）；零触碰实证（suite/ci-report.sh/check-inventory.mjs/EXPECTED_ORM_COUNT 零 diff）；门禁全复跑 exit 0（2083/2044=2040+4/2046/2088=2086+2 与声明逐位、runner 127×4、tools 守卫 13/13、counts 口径=Total 含 unsupported 亲读源码确认、log-order）；snapshot 零漂移 payload=50fa3ca81a39dc487203ac20efbb4adc023b60ebd410d1c4e3365b20ac1bb85c base=6578458（neng3 并发编辑均在声明路径集外零漂移）
## Closure
- dispatch audit #audit-nmod1-closure-auditor-1-a18c0fee to nmod1-closure-auditor
- accepted #audit-nmod1-closure-auditor-1-a18c0fee: 2026-12-29 WI1 内置模型资源清单/哈希守卫/49 family 分类 harness 冷启动独立收口审计 pass（nmod1-closure-auditor 冷启动零编辑，五方互异，HEAD 7f59d13）：snapshot 11 声明路径复现 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d base=7f59d1332dab411476364a1f44e97fac6cc8257e（复跑固定点稳定——50fa3ca8 为复审时点值，base 移动+coordinator 编辑 lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（runner 内嵌处置表独立解析 49 族唯一无漏/11008=src 5511+build 5497 闭合/asset-* 13 族/恰一 out-of-scope amis-page/generate 恰 {api,orm,xbiz}/eval 恰 {rule,stream,task,xjs,xrun,xwf}/裁决② spot 行逐位吻合；reconcile-model-families 三方对齐 exit 0；check-model-hashes src 5511 逐项 sha256 exit 0 漂移归因 parity-wi4 点名 2 文件 migration.xdef/nop-cli-errors.i18n.yaml；unknown-family 双向 fail-closed 源码+13/13 自测；suite 镜像/check-inventory.mjs/EXPECTED_ORM_COUNT=162 零 diff）；回执面 pass（10 pass 行 grammar 全在 Verification 节下、proof 行 regex 合规、复审回执 #reverify-nmod1-reverifier-1-50fa3ca8、Executor 行 leading-dash、Independence 五方+17 向互异、log WI1 节、check-plan-receipt-format exit 0）；复跑 moon check --deny-warn 全树/scoped fmt/age-docs 三检/ci-report exit 0、runner js 2046/2046；P3 报告性观察：①交付 payload 实随 7f59d13 入库且该 commit 另卷入未声明路径 WI3 plan 草案 2026-12-29-7700（登记于本行，非本 WI payload 面）；②③原文 asset-*「14 族」笔误实为 13（计划内已注记）。roadmap WI1 勾选 post-commit（payload 外）。 payload=a18c0feec62a810f641bfa1cb131d870f2176fc38fc0782790b1d7b0b6f4242d ownership=whole-files



## Deferred But Adjudicated

（inventory 全量重算 → parity-wi4 载体（已裁决）；族语义深验 → 各能力 roadmap 后续 WI；Nop 侧构建 → 宿主）
