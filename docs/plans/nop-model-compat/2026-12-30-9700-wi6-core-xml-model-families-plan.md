---
status: active
mission: nop-model-compat
work-item: M2-WI6
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-30-9700-wi6-core-xml-model-families-plan 核心 XML 模型族全量兼容覆盖

> Source: `docs/roadmaps/nop-model-compat-roadmap.md` M2-WI6；切片设计 `docs/architecture/nop-compatibility-work-slicing.md` §2.1；Owner: `docs/architecture/nop-compatibility-scope.md` §4.5
> Related: deps WI1 ✓（`docs/plans/nop-model-compat/2026-12-29-7800-wi1-model-inventory-harness-plan.md` 已交付：49-family 处置表 + `reconcile-model-families.mjs` / `check-model-hashes.mjs` 守卫）。同族先例：WI2（ORM 闭包）✓、WI3（api）✓、WI4（xbiz 912 全量）✓、WI5（codegen 契约）✓。Deliverable：核心 XML 模型族（view/xdef/xmeta/xml-model）兼容证据链。
> Coordinator rulings（2026-12-30，lead）：(1) plan-id `9700` 确认（既有 7700/7800/8200/8800/9300 顺延）；(2) 证据承载模块落位为 Phase 1 首个 Decision 项，执行开工时按 `docs/context/codebase-map.md` 与 WI4 xbiz 912 harness 实际落位钉死，不预设；(3) nopDir HEAD 漂移按 WI1/parity WI3 已裁决口径条件性收口——若收口前 parity-wi4 落地重钉，Phase 4 proof 须对四族重跑 `reconcile-model-families.mjs`/`check-model-hashes.mjs` 并记录重对账，不豁免；(4) 执行在 roadmap 专用 worktree（`../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`）内进行，日志带 `{roadmap-slug}` 后缀。

## Current Baseline

- 固定 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` inventory（`nop-compat/suite/inventories/nop-builtin-models.json`，11008 items / 49 families）中本计划四族实测计数：view 947（src 474 / build 473）、xdef 358（src 183 / build 175）、xmeta 1028（src 515 / build 513）、xml-model 582（src 291 / build 291），合计 4 families / 2915 items。runner 处置表 `nop-compat/runner/model_inventory_data.mbt` 对应行已存在，四族 classes 均为 `full-load`、owner 均= `nop-model-compat WI6`、carrier 均为空——即 WI1 已钉定处置口径，本计划交付的是四族**全量加载/校验证据**去填实这些行。
- 既有 harness（WI1 交付，实跑 exit 0）：`nop-compat/tools/reconcile-model-families.mjs`（inventory 声明 ↔ runner 处置表 ↔ nopDir `../nop-entropy-wt/nop-entropy-master` 可检出资源三方对账，未知 family 双向 fail-closed）、`nop-compat/tools/check-model-hashes.mjs`（可检出 src 子集逐项 sha256 守卫）、`nop-compat/runner/model_inventory.mbt` 的 `model_inventory_check()`（49 族不变量，`model_inventory_tests.mbt:28` 实测绿）。
- 模型加载既有面：xdef/xmeta 加载已有 Delta/继承基本承载（suite 只读镜像 `nop-compat/suite/cases/dsl/xdef/` 5 scenario、`cases/dsl/xmeta/` 2 scenario；modules/nop-xdefs、modules/nop-metadata、modules/nop-delta）；view/xml-model 族在本仓 MoonBit 侧尚无逐文件全量加载/校验证据（xbiz WI4 的 912 全量 harness 是最接近的先例形态）。
- 套件镜像规则（`docs/architecture/nop-compat-suite.md` §2 + roadmap Cross-Cutting）：`nop-compat/suite/` 为 v1.0.0 固定版本**只读镜像**，digest 锁定，本计划零触碰；dsl surface 无 view/xml-model feature、xdef/xmeta case 仅 7 个 scenario——模型面 case 缺口由本 roadmap WI13 登记并经 nop-parity-acceptance WI4/WI6 在 Nop 侧扩容，登记项不得视为已覆盖。
- nopDir（`../nop-entropy-wt/nop-entropy-master`）HEAD 当前漂移于 pin（WI1 实报 2/5511 src 差异=pin 漂移归因，carrier parity-wi4）；四族证据以仓库可检出资源 + 镜像声明哈希对账为基线，沿 parity WI3/WI1 已裁决口径，不重算不重审（条件性收口见 Coordinator ruling 3）。

## Goals

- 四族（view 947 / xdef 358 / xmeta 1028 / xml-model 582）在固定 pin 口径下的**全量逐文件加载/校验证据链**，保留 `full-load` disposition class；这些族无 `eval`/`generate` class，不扩出求值/生成义务（§2.1 原文边界）。
- 逐族加载/校验向量化落位（形态沿 WI4 xbiz 912 全量 harness 先例：runner/或 module 内全量遍历 + `EXPECTED_*` 计数守卫 fail-closed + 篡改/缺文件探针），四族计数与 inventory 声明、runner 处置表三方恒等。
- 不支持子集/构造（若有）登记**唯一 carrier**，未知 family fail-closed 负例保持红；xdef/xmeta 的 DSL 加载语义、Delta/继承与元模型语义边界保持在 `nop-dsl-compat` 对应 work item，本计划只交付模型族全量覆盖证据（§2.1 owner 边界）。
- 发布要件：四后端全绿不回退、全树门禁不回退、涉及模块 README/mbti 更新、Nop 侧与 suite 镜像零触碰。

## Non-Goals

- suite 镜像任何新增/修改（含 view/xml-model 的 dsl case——登记 WI13，走 nop-parity-acceptance 扩容通道）。
- xdef/xmeta/view 的求值、渲染、执行语义（xdef 校验语义、xmeta 运行时求值、view 页面渲染、xml-model 深语义分别归 nop-dsl-compat / 相关运行时 roadmap；本计划只对齐加载/校验的外部可观察结果）。
- inventory 全量重算与重钉（parity-wi4 载体已裁决递延）；nopDir HEAD 漂移归因重审。
- xbiz/orm/api 等其他 45 族（WI2–WI5、WI14–WI17、各跨 roadmap carrier 承接）。

## Task Route

- Type: `implementation`（模型族全量加载/校验证据 harness 与向量化）
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` §2.1（切片边界与 4-phase 骨架）、`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5（全量强制门槛、外部边界限定）、`docs/architecture/nop-compat-suite.md`（只读镜像规则）、`docs/architecture/nop-compatibility-and-parity-testing.md`（verify-only 消费口径）
- Skill Selection Basis: 执行涉及 git/工作区纪律时用 `nop-git`；需求已由 §2.1 钉死，无需 `nop-grillme`。

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd <涉及 member 模块> && moon test --target all`（按 phase 实际落位模块填定，执行时回填本行括注路径） |
| `moon-info` | `cd <涉及 member 模块> && moon info`（同上） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-30-9700-wi6-core-xml-model-families-plan.md` |

环境前置：nopDir 共享 worktree `../nop-entropy-wt/nop-entropy-master` 可检出（只读消费）；无需 PostgreSQL（`NOP_PG_LIVE_TESTS` 不设）；无端口/秘钥。

## Phase 1 — view + xml-model 两族全量加载/校验证据

Targets: `nop-compat/runner/`（或沿 WI4 先例的证据承载模块，执行时按 codebase-map 定位）、`docs/architecture/nop-compatibility-work-slicing.md`（如证据形态与 §2.1 出现偏差需回写）、本计划
Skill: `nop-git`

- [ ] Decision: view 947 与 xml-model 582 两族的加载/校验能力落位模块与 harness 形态钉死（沿 WI4 xbiz 全量 harness 先例：全量遍历可检出 src 项 + inventory `sha256` 对账 + `EXPECTED_VIEW_COUNT=947` / `EXPECTED_XML_MODEL_COUNT=582` fail-closed 计数守卫 + 缺文件/哈希不符探针），记入计划正文或 owner doc。**落位钉死时必须同步回填 Infrastructure 表 `moon-test-member` / `moon-info` 两行的实际 member 路径（评审 round-1 P2-1 义务：这些 verify key 不得保持占位进入使用）。**
- [ ] Add: view 族 474 个可检出 src 项逐文件加载/校验向量，构建副本（473，`target/`+`_tmp` 路径段）按 WI1/parity WI3 裁决口径登记 carrier、不做加载断言。
- [ ] Add: xml-model 族 291 个可检出 src 项逐文件加载/校验向量（src=build 完全一致，全量断言无豁免）。
- [ ] Proof: 两族全量测试绿 + 计数守卫/探针红路实测（计数漂移、删文件、哈希不符各至少一次负例）；`moon-test-all` / `moon-check` / `moon-check-all` / `moon-fmt` exit 0。
- [ ] Proof: `reconcile-model-families.mjs`、`check-model-hashes.mjs` 实跑 exit 0 不回退。

Exit Criteria:

- [ ] view 947 / xml-model 582 全量加载/校验证据落地，计数三方（inventory ↔ runner 处置表 ↔ 实测）恒等，fail-closed 负例红。
- [ ] No owner-doc update required（§2.1 已拥有切片边界；若加载语义发现与 scope §4.2 外部边界声明冲突，则在同 phase 回写 scope 并记录）。
- [ ] `docs/logs/` 决策项记入（工作树内 `{roadmap-slug}` 后缀日志文件）。

## Phase 2 — xdef + xmeta 两族全量加载/校验证据（DSL 语义 owner 边界保留）

Targets: `nop-compat/runner/` 或证据承载模块（同 Phase 1 落位）、`modules/nop-xdefs` / `modules/nop-metadata` / `modules/nop-delta`（如需复用既有加载面）、本计划
Skill: none

- [ ] Decision: xdef/xmeta 的全量加载口径钉死——加载/解析/校验的外部可观察结果（well-formed XML、x:extends/Delta 边解析成功、必要 schema 装载成功）为证据面；xdef 校验语义正确性、xmeta 运行时求值语义明确划出边界归 `nop-dsl-compat`（§2.1 owner 边界），边界文字记入计划正文。
- [ ] Add: xdef 族 183 个可检出 src 项逐文件加载/校验向量 + `EXPECTED_XDEF_COUNT=358` fail-closed 计数守卫（total 口径含 175 构建副本按裁决登记 carrier）。
- [ ] Add: xmeta 族 515 个可检出 src 项逐文件加载/校验向量 + `EXPECTED_XMETA_COUNT=1028` 计数守卫（513 构建副本同上）。
- [ ] Proof: 两族全量测试绿 + 负例实测（同 Phase 1 三类探针）；`moon-test-all` / `moon-check` / `moon-fmt` exit 0；`reconcile-model-families.mjs` / `check-model-hashes.mjs` exit 0。

Exit Criteria:

- [ ] xdef 358 / xmeta 1028 全量加载/校验证据落地，四方计数恒等，DSL 语义 owner 边界以文字钉死且未回吞。
- [ ] No owner-doc update required（边界文字落计划正文即视为满足；如需 owner doc 增补则本项转为落位记录）。
- [ ] `docs/logs/` 按需记入或注明无新决策。

## Phase 3 — 四族闭合：唯一 carrier、fail-closed 负例与 owner 标签一致性

Targets: `nop-compat/runner/model_inventory_data.mbt`（如需补 carrier 字段）、`nop-compat/tools/`、本计划
Skill: none

- [ ] Decision: 四族内全部不可加载/不支持项逐项裁定——每个记唯一 carrier（登记 WI16 或具名 carrier 文件），不留模糊项；裁定清单与理由记入计划正文。
- [ ] Add: 未知 family fail-closed 负例覆盖本四族通道（喂入非 pin 49 族枚举的 family 值断言 typed Err / 非零 exit，双向：runner 侧 + reconcile 工具侧）。
- [ ] Proof: 四族 owner 标签与 roadmap/slicing §2 表逐行一致（均为 `nop-model-compat WI6`、classes=`full-load`、无残留 `WI6 登记` 待裁决字样）；`model_inventory_check()` 绿；`reconcile-model-families.mjs` / `check-model-hashes.mjs` exit 0。
- [ ] Proof: 四族合计 2915 items 计数守卫 fail-closed 实测（篡改任一族计数即红）。

Exit Criteria:

- [ ] 四族闭合：0 未裁定项、唯一 carrier 落位、fail-closed 负例红、owner 标签逐行对账通过。
- [ ] No owner-doc update required。
- [ ] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: `docs/logs/{year}/`（worktree 内 `{roadmap-slug}` 日志）、本计划
Skill: none

- [ ] Fix: 独立 closure audit dispatch 后逐条消费 findings 并复跑验证直至 pass（findings 记入 `## Closure Findings`，如有）。
- [ ] Proof: 全树四后端绿不回退（`moon-test-all` / `moon-check-all` RAW 尾行）；`age-docs` / `plan-check` exit 0；`node tools/check-test-counts.mjs <新基线>` exit 0（如测试计数变化）；若 parity-wi4 重钉已落地，四族 `reconcile-model-families.mjs` / `check-model-hashes.mjs` 重对账记录（Coordinator ruling 3）。
- [ ] Proof: bug note / lesson 评估结论（含否定结论）记入收口日志条目。

Exit Criteria:

- [ ] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [ ] 全树门禁不回退；四族证据链（本计划唯一结果面）完整可复跑。
- [ ] `docs/logs/` 收口条目落位（worktree 内，随 plan commit 交付）。

## Execution

- Executor: （由 coordinator dispatch 的独立 executor session id 落位）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-1-8f3c04b9 to model-wi6-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-1-8f3c04b9
  （冷启动独立评审：§2.1 切片一致性逐字核对通过（四族计数 947/358/1028/582=2915、4-phase 骨架、owner 边界原文携带）；inventory 与 runner 处置表四族行、守卫工具实存、WI4 xbiz harness 先例落位（modules/nop-biz-model + check-xbiz-closure.mjs）、suite 镜像只读非目标、roadmap 覆盖与非吸收、receipt 区占位规范全部独立复证。findings：P2-1 `moon-test-member`/`moon-info` 占位须在 Phase 1 落位钉死时同步回填实际 member 路径（已采纳：写入 Phase 1 Decision 项义务）；P2-2 「按需」措辞偏软（非阻塞，Exit Criteria 已有「或注明无新决策」可验证出口）；minor 工作树尚未创建（激活前正常，dispatch 时创建）。无 P0/P1。）

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

## Closure

（审计回执于独立审计接受时按 ledger 语法落位：`- dispatch audit ...` → `- accepted <audit-id>: <结论> payload=<64hex> ownership=whole-files`；本节现为占位，不预写格式行）

## Deferred But Adjudicated

### 模型面 dsl case 缺口（view/xml-model 无 dsl feature；xdef/xmeta 仅 7 scenario）

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: suite 镜像只读（v1.0.0 digest 锁定），模型面 case 扩容由本 roadmap WI13 登记缺口、经 nop-parity-acceptance WI4/WI6 在 Nop 侧扩容后换钉消费；本计划以 runner/模块内全量加载/校验 harness 兑现证据，不以 case 存在为通过口径。
- Successor Required: `yes`（WI13 登记 + nop-parity-acceptance 扩容；非本计划 successor plan）
