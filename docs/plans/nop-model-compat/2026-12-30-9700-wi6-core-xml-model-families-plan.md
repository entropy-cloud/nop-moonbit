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
| `moon-test-member` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all`（Phase 1 执行回填：证据承载面落位 nop-compat/runner，Phase 2 落位如变化再按 phase 更新） |
| `moon-info` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon info`（同上） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-30-9700-wi6-core-xml-model-families-plan.md` |

环境前置：nopDir 共享 worktree `../nop-entropy-wt/nop-entropy-master` 可检出（只读消费）；无需 PostgreSQL（`NOP_PG_LIVE_TESTS` 不设）；无端口/秘钥。

## Phase 1 — view + xml-model 两族全量加载/校验证据

Targets: `nop-compat/runner/`（或沿 WI4 先例的证据承载模块，执行时按 codebase-map 定位）、`docs/architecture/nop-compatibility-work-slicing.md`（如证据形态与 §2.1 出现偏差需回写）、本计划
Skill: `nop-git`

- [x] Decision: view 947 与 xml-model 582 两族的加载/校验能力落位模块与 harness 形态钉死（沿 WI4 xbiz 全量 harness 先例：全量遍历可检出 src 项 + inventory `sha256` 对账 + `EXPECTED_VIEW_COUNT=947` / `EXPECTED_XML_MODEL_COUNT=582` fail-closed 计数守卫 + 缺文件/哈希不符探针），记入计划正文或 owner doc。**落位钉死时必须同步回填 Infrastructure 表 `moon-test-member` / `moon-info` 两行的实际 member 路径（评审 round-1 P2-1 义务：这些 verify key 不得保持占位进入使用）。**
  - **Phase 1 Decision 记录（执行者，2026-12-30，冷启动独立复证）**：落位模块 = `nop-compat/runner`（view/xml-model 在本仓无 in-tree MoonBit 消费方 module——`moon.work` 60 成员无 nop-page/nop-xml 类承载；而 runner 已是 WI1 处置表 `model_inventory_data.mbt` 与 WI2 ORM 闭包语料 `model_orm_closure_data.mbt` 的模型族证据承载面，plan Targets 首选即 runner）。harness 形态 = WI4 xbiz 先例 verbatim：①语料 verbatim 嵌入 `model_view_corpus.mbt`（474 src 项）/ `model_xmlmodel_corpus.mbt`（291 src 项），由生成器 `nop-compat/tools/gen-model-xml-corpus.mjs` 从 nopDir live 文件产出（generated output，regenerate-not-hand-edit；`$`→`\u{24}` 转义承载插值安全，本工具链无块字符串）；②sha256 守卫 `model_xml_sha256.mbt`（FIPS 180-4 本地面，nop-biz-model/nop-rpc-model 先例形同构拷贝）；③良构 XML 解析底座=已交付 `entropy-cloud/nop-serialization/xml`（`xml_corpus_root`，XmlError fail-closed），加载/校验外部可观察结果=well-formed + 根元素在群 + `x:schema` 挂载非空（view 474/474 根 `<view>` + schema=/nop/schema/xui/xview.xdef；xml-model 根种 39/schema 值种 30/无 schema 15，语料冻结锚 fail-closed）；④fail-closed 计数守卫 `EXPECTED_VIEW_COUNT=947`/`EXPECTED_VIEW_SRC_COUNT=474`/`EXPECTED_VIEW_BUILD_COUNT=473`、`EXPECTED_XMLMODEL_COUNT=582`/291/291（沿 WI2 ORM `EXPECTED_ORM_COUNT` 先例命名），测试内经 `classify_family` 与 runner 处置表行三方恒等对账；⑤构建副本（view 473 / xml-model 291）registered carrier parity-wi4：只登记计数、不做加载断言（WI1/parity WI3 裁决口径）。⑥负例探针：篡改文本 sha 守卫红、畸形 XML 解析红（MoonBit 测试面）+ 计数漂移/缺文件/哈希不符三类工具侧红（`reconcile-model-families.mjs` / `check-model-hashes.mjs` doctored 副本实跑 exit 1）。Infrastructure 表 `moon-test-member` / `moon-info` 两行已回填（评审 P2-1 义务闭合）。moon.mod 增 `entropy-cloud/nop-serialization@0.1.0` 依赖（runner moon.pkg 引 xml 包所需）。
- [x] Add: view 族 474 个可检出 src 项逐文件加载/校验向量，构建副本（473，`target/`+`_tmp` 路径段）按 WI1/parity WI3 裁决口径登记 carrier、不做加载断言。
- [x] Add: xml-model 族 291 个可检出 src 项逐文件加载/校验向量（src=build 完全一致，全量断言无豁免）。
- [x] Proof: 两族全量测试绿 + 计数守卫/探针红路实测（计数漂移、删文件、哈希不符各至少一次负例）；`moon-test-all` / `moon-check` / `moon-check-all` / `moon-fmt` exit 0。
- [x] Proof: `reconcile-model-families.mjs`、`check-model-hashes.mjs` 实跑 exit 0 不回退。

Exit Criteria:

- [x] view 947 / xml-model 582 全量加载/校验证据落地，计数三方（inventory ↔ runner 处置表 ↔ 实测）恒等，fail-closed 负例红。
- [x] No owner-doc update required（§2.1 已拥有切片边界；加载/校验外部可观察结果=well-formed XML + 根元素 + schema 挂载契约，与 scope §4.2 外部边界声明无冲突，渲染/深语义仍归其他 roadmap，零回写）。
- [x] `docs/logs/` 决策项记入（工作树内 `{roadmap-slug}` 后缀日志文件）。

## Phase 2 — xdef + xmeta 两族全量加载/校验证据（DSL 语义 owner 边界保留）

Targets: `nop-compat/runner/` 或证据承载模块（同 Phase 1 落位）、`modules/nop-xdefs` / `modules/nop-metadata` / `modules/nop-delta`（如需复用既有加载面）、本计划
Skill: none

- [x] Decision: xdef/xmeta 的全量加载口径钉死——加载/解析/校验的外部可观察结果（well-formed XML、x:extends/Delta 边解析成功、必要 schema 装载成功）为证据面；xdef 校验语义正确性、xmeta 运行时求值语义明确划出边界归 `nop-dsl-compat`（§2.1 owner 边界），边界文字记入计划正文。
  - **Phase 2 Decision 记录（执行者，2026-12-30，冷启动独立执行）**：证据口径 = 外部可观察加载/解析/校验结果四面：①well-formed XML 解析（底座复用已交付 `entropy-cloud/nop-serialization/xml`，XmlError fail-closed 不降级）；②根元素在场；③`x:schema` 挂载声明时必须非空（必要 schema 装载面；xmeta 族允许无声明的模板 fragment，`xdef` 族 183/183 全挂载）；④`x:extends`/Delta 声明边必须非空且根元素可解析挂载（声明边外部可观察面——Delta 实际解析/合并语义不在本面）。**明确划出（OUT）**：xdef 校验语义正确性、xmeta 运行时求值/展开语义归 `nop-dsl-compat` 对应 work item，本计划不承担不回吞（§2.1 owner 边界）。face ① 为 namespace-LOOSE 语法良构（well-formed）口径：前缀未绑 xmlns 声明仍可解析加载（与 runner 解析器行为一致），命名空间绑定正确性不在本计划证据面（WI16 对账时按此口径读表）。**落位选择**：不复用 `modules/nop-xdefs`/`modules/nop-metadata`/`modules/nop-delta` 的运行时加载面——其加载语义本体即 DSL 校验/求值语义（OUT 边界内），且测试面零宿主 IO 的 offline verbatim 语料形态是 Phase 1 已交付、已独立审计的证据承载面（WI1 处置表三方恒等也在 runner）；沿 Decision 允许口径采用与 Phase 1 相同的 well-formed + schema-mount 底座，生成器 `gen-model-xml-corpus.mjs` 扩族复用。**新 fail-closed 负锚**：xmeta src 含 1 个 by-design 畸形 test fixture（`nop-dev-tools/nop-actuator/src/test/resources/_vfs/nop/actuator/test/bad-model.xmeta`，根 `<xmeta>`、未闭合 `<prop>`）——pinned 良构口径下不可加载，显式断言解析红、不 skip 不 mask；**唯一 carrier 提案（Phase 3 裁定）**：`xmeta:nop-actuator-bad-model-fixture`（by-design 畸形 test fixture）。**nopDir HEAD 漂移处理**：生成期 HEAD 81cb3cb7（复测时 7de15179，live 漂移中）vs pin 5b0e96ca——`migration.xdef` live 字节漂移，生成器新增只读 pin 恢复兜底（`git show <pin>:<path>`，只读不触碰 nopDir；pin 字节 sha256 与 inventory 逐位合验后才嵌入；若 HEAD==pin 时失配则硬红 exit 2），漂移归因 registered carrier parity-wi4，与 WI1/parity WI3 裁决口径一致。Phase 1 audit P2 已折入：生成器 `${build.length}` 数字插值 bug 修复（构建副本 473/291 正确呈现），四语料重生成，view/xml-model 两文件 diff 确认仅 header 行（`构建副本 undefined` → `构建副本 473/291`）其余字节恒等。
- [x] Add: xdef 族 183 个可检出 src 项逐文件加载/校验向量 + `EXPECTED_XDEF_COUNT=358` fail-closed 计数守卫（total 口径含 175 构建副本按裁决登记 carrier）。
- [x] Add: xmeta 族 515 个可检出 src 项逐文件加载/校验向量 + `EXPECTED_XMETA_COUNT=1028` 计数守卫（513 构建副本同上）。
- [x] Proof: 两族全量测试绿 + 负例实测（同 Phase 1 三类探针）；`moon-test-all` / `moon-check` / `moon-fmt` exit 0；`reconcile-model-families.mjs` / `check-model-hashes.mjs` exit 0。

Exit Criteria:

- [x] xdef 358 / xmeta 1028 全量加载/校验证据落地，四方计数恒等，DSL 语义 owner 边界以文字钉死且未回吞。
- [x] No owner-doc update required（边界文字落计划正文即视为满足；如需 owner doc 增补则本项转为落位记录）。
- [x] `docs/logs/` 按需记入或注明无新决策。

## Phase 3 — 四族闭合：唯一 carrier、fail-closed 负例与 owner 标签一致性

Targets: `nop-compat/runner/model_inventory_data.mbt`（如需补 carrier 字段）、`nop-compat/tools/`、本计划
Skill: none

- [x] Decision: 四族内全部不可加载/不支持项逐项裁定——每个记唯一 carrier（登记 WI16 或具名 carrier 文件），不留模糊项；裁定清单与理由记入计划正文。
  - **Phase 3 Decision 记录（执行者 model-wi6-phase3-executor，2026-12-30，冷启动独立执行）——四族不可加载/不支持项裁定清单（0 未裁定项）**：
    1. `xmeta` 族 bad-model fixture（`nop-dev-tools/nop-actuator/src/test/resources/_vfs/nop/actuator/test/bad-model.xmeta`，根 `<xmeta>`、未闭合 `<prop>`，pin 5b0e96ca… inventory 逐位计数在内）→ **唯一 carrier = `xmeta:nop-actuator-bad-model-fixture`**（by-design 畸形 test fixture；pinned 良构口径下不可加载）。登记载体 = 本具名 Decision 记录（先例：WI2/WI4 均以 plan Decision 正文登记 carrier，如 record/扩容唯一 carrier=parity-wi4）；**roadmap WI16 为正式登记通道但归 coordinator tick，本执行者不触 roadmap**——已向 coordinator 升旗请其把该 carrier 名落 WI16。处置：保持计数在 515 src 内、fail-closed 红锚显式断言解析红，不 skip 不 mask。
    2. 四族构建副本 view 473 / xdef 175 / xmeta 513 / xml-model 291（合计 1452）→ **standing carrier = `parity-wi4`**（WI1/parity WI3 既有裁决：只登记计数 `EXPECTED_*_BUILD_COUNT` + 处置表行三方恒等，不做加载断言、不做哈希重算）。本执行独立复证 standing 登记在案（runner 处置表行、wbtest 三方恒等断言、reconcile 工具 ok 行均显式承载），无需新 carrier。
    3. 全量 sweep 结论（四族 1463 src 逐项证据面复扫）：**无其他不可加载/不支持项**——xmeta 1 个无 `x:schema` test 模板 fragment（well-formed，Phase 2 口径允许）、xdef 1 个 v-path schema 挂载项（well-formed）、xml-model 15 个无 `x:schema` 项（well-formed，`x:schema` 族内可省）均在四可观察面（well-formed / 根元素 / 声明 schema 非空 / 声明 extends 边非空）内可加载，属已支持集非豁免集。四族合计 **0 未裁定项、0 模糊项**。
- [x] Add: 未知 family fail-closed 负例覆盖本四族通道（喂入非 pin 49 族枚举的 family 值断言 typed Err / 非零 exit，双向：runner 侧 + reconcile 工具侧）。
- [x] Proof: 四族 owner 标签与 roadmap/slicing §2 表逐行一致（均为 `nop-model-compat WI6`、classes=`full-load`、无残留 `WI6 登记` 待裁决字样）；`model_inventory_check()` 绿；`reconcile-model-families.mjs` / `check-model-hashes.mjs` exit 0。
- [x] Proof: 四族合计 2915 items 计数守卫 fail-closed 实测（篡改任一族计数即红）。

Exit Criteria:

- [x] 四族闭合：0 未裁定项、唯一 carrier 落位、fail-closed 负例红、owner 标签逐行对账通过。
- [x] No owner-doc update required（裁定清单与负例证据均为本计划面交付；§2.1/scope 无新边界出现，零回写）。
- [x] `docs/logs/` 按需记入（worktree 内 `{roadmap-slug}` 日志已追加 Phase 3 条目）。

## Phase 4 — 独立审核、finding 修复与收口

Targets: `docs/logs/{year}/`（worktree 内 `{roadmap-slug}` 日志）、本计划
Skill: none

- [x] Fix: 独立 closure audit dispatch 后逐条消费 findings 并复跑验证直至 pass（findings 记入 `## Closure Findings

- [x] (minor, closure auditor round 1) reconcile-model-families.mjs 对称修复：double-fault 分支 `inventory declared ${declared.get(f)}` 同样泄漏 JS `undefined` → `?? 0`（exit 语义不变；node --test 14/14 复跑绿）。`，如有）。（Phase 3 audit 两 minor 已折入修复：见 `## Closure Findings

- [x] (minor, closure auditor round 1) reconcile-model-families.mjs 对称修复：double-fault 分支 `inventory declared ${declared.get(f)}` 同样泄漏 JS `undefined` → `?? 0`（exit 语义不变；node --test 14/14 复跑绿）。`；剩余 closure audit dispatch 由 coordinator 执行）
- [x] Proof: 全树四后端绿不回退（`moon-test-all` / `moon-check-all` RAW 尾行）；`age-docs` / `plan-check` exit 0；`node tools/check-test-counts.mjs <新基线>` exit 0（如测试计数变化）；若 parity-wi4 重钉已落地，四族 `reconcile-model-families.mjs` / `check-model-hashes.mjs` 重对账记录（Coordinator ruling 3）。（全键新鲜复跑 RAW 见 Verification；测试计数与 Phase 3 基线一致，无新基线；parity-wi4 未重钉，两守卫 drift-registered 3/5511 口径不变 exit 0）
- [x] Proof: bug note / lesson 评估结论（含否定结论）记入收口日志条目。（见 `docs/logs/2026/12-30-nop-model-compat.md` Phase 4 条目）

Exit Criteria:

- [x] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [x] 全树门禁不回退；四族证据链（本计划唯一结果面）完整可复跑。（closure auditor fresh 复跑 RAW：wasm 2426/2426·wasm-gc 2365+4·js 2371/2371·native 2429+2 exit 0；两守卫 + node --test 14/14 + check-test-counts exit 0）
- [x] `docs/logs/` 收口条目落位（worktree 内，随 plan commit 交付）。

## Execution

- Executor: model-wi6-executor
- Phase 1（view + xml-model 全量证据）: model-wi6-executor 为独立子代理、冷启动（2026-12-30）。
- Phase 1（view + xml-model 全量证据）: 落位 Decision = `nop-compat/runner`（沿 WI4 xbiz 先例：生成器 verbatim 嵌入 + FIPS 180-4 sha256 + entropy-cloud/nop-serialization/xml fail-closed 解析 + `EXPECTED_VIEW_COUNT=947`/`EXPECTED_XMLMODEL_COUNT=582` SRC/BUILD 拆分守卫；`moon-test-member`/`moon-info` 已回填 runner 路径，评审 P2-1 义务闭合）。live 实测锚：view src 474 全部根 `<view>`+schema=/nop/schema/xui/xview.xdef；xml-model src 291 根种 39/schema 值种 30/无 schema 15。门禁：moon-test-all 四后端 wasm 2412/2412·wasm-gc 2351+4·js 2357/2357·native 2415+2 exit 0；两守卫 exit 0 不回退（HEAD 漂移 ef511985→a2de06e→6f72389 均 drift-registered 归 parity-wi4）；负例红例全演示（计数漂移 mjs+MoonBit、缺文件、哈希不符、畸形 XML）。
- Phase 2（xdef + xmeta 全量证据）: model-wi6-phase2-executor（独立子代理，冷启动）2026-12-30 完成——Decision 钉死四可观察面（well-formed XML / root 在群 / 声明 x:schema 非空 / 声明 x:extends 边非空可解析），OUT 边界（xdef 校验语义、xmeta 运行时求值 → nop-dsl-compat）落计划正文未回吞；xdef 183 src + 守卫 358、xmeta 515 src + 守卫 1028 落 corpus（12466/29985 行）+12 测试；bad-model.xmeta 畸形 fixture 以 fail-closed 红锚保留计数、carrier 提案 `xmeta:nop-actuator-bad-model-fixture`（终裁归 Phase 3）；生成器 P2 修复再生（四 corpus 除 header 行字节恒等）；nopDir 漂移经只读 pin-recovery 处理。门禁：wasm 2424/2424·wasm-gc 2363+4·js 2369/2369·native 2427+2 exit 0（较 Phase 1 恰 +12 测试）；两守卫 exit 0；负例红例全演示。
- Phase 3（四族闭合）: model-wi6-phase3-executor（独立子代理，冷启动）2026-12-30 完成——carrier 裁定 0 未裁定项（bad-model.xmeta → 唯一命名 carrier `xmeta:nop-actuator-bad-model-fixture`，计数内红锚；构建副本 1452 → standing carrier parity-wi4 count-only；1463 src 全扫无其他不可加载项）；unknown-family 负例双向落地（runner wbtest ghost 值 + tools/model-family-guards.test.mjs 14 pass）；owner 标签逐行断言 + 2915 聚合守卫红例；门禁 wasm 2426/2426·wasm-gc 2365+4·js 2371/2371·native 2429+2 exit 0。协调者补记：WI16 forward-booking note（xmeta carrier 于 WI16 对账入表）。
- dispatch audit #audit-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-3-c7e55b18 to model-wi6-phase3-auditor
- accepted #audit-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-3-c7e55b18: Phase 3 closure audit PASS by model-wi6-phase3-auditor（独立子代理，冷启动）——全量而非抽样复验：1463/1463 src sha256 对 nopDir 全合（1 项 pin recovery=漂移归档 parity-wi4；0 硬性不符）、恰 1 项解析失败=bad-model fixture 与 Decision 一致、构建副本 count-only 口径核验、双向负例与 owner 标签独立复证、门禁 RAW 相符、计划/回执语法/日志/守卫全过、三处零触碰。2 minor（①四可观察面 face① 为 namespace-loose 语法良构——建议 Decision 补一句澄清以免 WI16 误读，归 Phase 4 折叠；②reconcile 未知 family 输出 `undefined` 措辞瑕疵，exit 码正确）不阻塞。
- dispatch audit #audit-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-2-a9c17d43 to model-wi6-phase2-auditor
- accepted #audit-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-2-a9c17d43: Phase 2 closure audit PASS by model-wi6-phase2-auditor（独立子代理，冷启动）——P2 折叠实证（再生四 corpus 字节恒等、header「构建副本 473/291/175/513」无 undefined）、wbtest 断言与四 faces 逐一对应且无语义越界、计数独立重算四方恒等（2915 items）、20/20 抽样 sha256 全合、fixture 诚实性（存在/畸形/红锚/计数不变/carrier 提案在案）、门禁守卫 RAW 复跑相符、计划/日志真实性、三处零触碰。1 minor（runner 成员级 test 实跑全 worktree native 图——moon 自该目录跑全模块图，check-test-counts 仍 fail-closed）不阻塞。
- dispatch audit #audit-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-1-d41b7e62 to model-wi6-phase1-auditor
- accepted #audit-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-1-d41b7e62: Phase 1 closure audit PASS by model-wi6-phase1-auditor（独立子代理，冷启动，≠起草/评审/执行）——生成器再生字节恒等（generated-not-hand-edit 实证）、12 文件抽样 sha256 全合、四后端门禁与两守卫独立复跑 RAW 相符、负例复跑红（EXPECTED 947→946 FAILED 后还原）、计划勾选真实且 P2-1 闭合、log-order exit 0、suite 镜像/Nop 侧/主 checkout 零触碰。1 P2（生成器 header `${build.length}` 数字插值打错 → 两 corpus header「构建副本 undefined」，仅注释面，修复+再生归 Phase 2）+ 1 minor（工具默认 nopDir 相对仓库根，worktree 内须 --nop-dir 显式 override，fail-closed 行为正确）不阻塞。
- Phase 3（四族闭合）: 执行者 model-wi6-phase3-executor（独立子代理，冷启动，2026-12-30）。裁定清单（0 未裁定项）= Phase 3 Decision 记录：bad-model.xmeta → 具名 carrier `xmeta:nop-actuator-bad-model-fixture`（本记录为登记载体；WI16 正式落名升旗 coordinator，roadmap 零触碰）；四族构建副本 1452 → standing carrier parity-wi4 复证在案；全量 sweep 无其他不可加载/不支持项。未知 family fail-closed 负例双向新增：runner 侧 wbtest `four-family channel: family values outside the pinned 49-family enumeration fail closed` + 工具侧 model-family-guards 新测试 `reconcile: renamed core-XML-family value fails closed (exit 1)`；新增 `four-family aggregate closure 2915 + owner-label row identity` 聚合守卫（2915 = 1463 src + 1452 build，四族行 owner=`nop-model-compat WI6`/classes=`full-load`/carrier 空逐行断言）。红例 live 实证：reconcile doctored --data（view→view-ghost）exit 1、（xmeta total 1027）exit 1；MoonBit 侧 EXPECTED_XMETA_COUNT 1027 → FAILED `1027 != 1028` + `2914 != 2915` 后还原还原后绿。门禁 exit 0（RAW 见 Verification）：moon check --deny-warn / --target all / moon fmt --check / moon test --target all（wasm 2426/2426 · wasm-gc 2365+4 · js 2371/2371 · native 2429+2 = Phase 2 +2）、`check-test-counts.mjs 2426,2369,2371,2431`、moon info 无 tracked mbti diff、model_inventory_check() 绿（member 测试面）、reconcile / hashes（--nop-dir 显式）exit 0（hashes drift-registered 3/5511 归 parity-wi4）。suite 镜像 / Nop 侧 / 主 checkout 零触碰。
- Phase 2（xdef + xmeta 全量证据）: 执行者 model-wi6-phase2-executor（独立子代理，冷启动，2026-12-30）。Decision 口径 = well-formed XML + 根元素 + x:schema 声明时非空 + x:extends 声明边非空（见 Phase 2 Decision 记录；DSL 语义 OUT 归 nop-dsl-compat）。live 实测锚：xdef src 183 全 well-formed、x:schema 182×/nop/schema/xdef.xdef + 1×v-path、根级 x:extends 11（值种 6：super 5 等）；xmeta src 515 = well-formed 514（meta 根全量，带 schema 513 = 510×xmeta.xdef + 3×/test/test.xdef、无 schema 1）+ 1 畸形 fixture（bad-model.xmeta，fail-closed 负锚，carrier 提案 `xmeta:nop-actuator-bad-model-fixture` 归 Phase 3）、根级 x:extends 248。门禁（全 worktree 实跑 exit 0）：moon check --deny-warn / --target all / moon fmt --check / moon test --target all（RAW 尾行 wasm 2424/2424·wasm-gc 2363+4·js 2369/2369·native 2427+2，= Phase 1 基线 +12 test）；`node tools/check-test-counts.mjs 2424,2367,2369,2429` exit 0；moon info 无 tracked mbti diff；reconcile-model-families.mjs / check-model-hashes.mjs（均 --nop-dir 显式）exit 0（hashes drift-registered：HEAD 7de15179 vs pin，3/5511 归 parity-wi4）。负例红例全演示：计数漂移 MoonBit 侧（EXPECTED_XDEF_COUNT 358→357 FAILED `357 != 358` 后还原还原后绿）+ reconcile 工具侧（xdef total 357 exit 1）；缺文件（check-model-hashes doctored inventory exit 1 missing src item）；哈希不符（doctored inventory at-pin 复演 exit 1 hard red）；畸形 XML（bad-model fixture 断言解析红 + 畸形探针红）；生成器兜底红例 live 实证（sha mismatch 硬红 exit 2 于兜底落地前）。Phase 1 audit P2 折入：header bug 修复 + 四语料重生成 + view/xml-model diff 仅 header 行确认。suite 镜像 / Nop 侧 / 主 checkout 零触碰（pin 字节经 `git show` 只读恢复，nopDir 无写）。

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-1-8f3c04b9 to model-wi6-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-1-8f3c04b9
  （冷启动独立评审：§2.1 切片一致性逐字核对通过（四族计数 947/358/1028/582=2915、4-phase 骨架、owner 边界原文携带）；inventory 与 runner 处置表四族行、守卫工具实存、WI4 xbiz harness 先例落位（modules/nop-biz-model + check-xbiz-closure.mjs）、suite 镜像只读非目标、roadmap 覆盖与非吸收、receipt 区占位规范全部独立复证。findings：P2-1 `moon-test-member`/`moon-info` 占位须在 Phase 1 落位钉死时同步回填实际 member 路径（已采纳：写入 Phase 1 Decision 项义务）；P2-2 「按需」措辞偏软（非阻塞，Exit Criteria 已有「或注明无新决策」可验证出口）；minor 工作树尚未创建（激活前正常，dispatch 时创建）。无 P0/P1。）

## Verification

- pass moon-check exec-nmodwi6-4-1 exit=0 payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7
- pass moon-check-all exec-nmodwi6-4-2 exit=0 payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7
- pass moon-fmt exec-nmodwi6-4-3 exit=0 payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7
- pass moon-test-all exec-nmodwi6-4-4 exit=0 payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7
- pass moon-test-member exec-nmodwi6-4-5 exit=0 payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7
- pass moon-info exec-nmodwi6-4-6 exit=0 payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7
- pass age-docs exec-nmodwi6-4-7 exit=0 payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7
- pass plan-check exec-nmodwi6-4-8 exit=0 payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7
- payload 06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7 base=37c4484dabe847ea87d3b8618d7ab58cf1793649 paths=["docs/logs/2026/12-30-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-30-9700-wi6-core-xml-model-families-plan.md","moon.mod","nop-compat/runner/model_view_corpus.mbt","nop-compat/runner/model_xdef_corpus.mbt","nop-compat/runner/model_xmeta_corpus.mbt","nop-compat/runner/model_xml_corpus.mbt","nop-compat/runner/model_xml_corpus_wbtest.mbt","nop-compat/runner/model_xml_sha256.mbt","nop-compat/runner/model_xmlmodel_corpus.mbt","nop-compat/runner/moon.pkg","nop-compat/tools/gen-model-xml-corpus.mjs","nop-compat/tools/model-family-guards.test.mjs","nop-compat/tools/reconcile-model-families.mjs"]

RAW 尾行与证据明细（payload = 全门 RAW 证据束 sha256，Phase 4 执行者全键新鲜复跑）：moon-check-all（250 tasks）/ moon-fmt / moon-info RAW 见束；moon-test-all RAW 尾行 wasm 2426/2426 · wasm-gc 2365+4 · js 2371/2371 · native 2429+2（= Phase 3 基线，无回退）；moon-test-member（`cd nop-compat/runner && moon test --target all`）RAW 同上四尾行；moon info 后 tracked `*.mbti` 零 diff；guards：`reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-entropy-master` exit 0（49 families / 11008 = 5511 + 5497 三方对齐）、`check-model-hashes.mjs --nop-dir …` exit 0 drift-registered（3/5511 归 carrier parity-wi4）；`node --test nop-compat/tools/model-family-guards.test.mjs` 14 pass / 0 fail；`node tools/check-test-counts.mjs 2426,2369,2371,2431` exit 0；`node tools/check-log-order.mjs` exit 0。plan-check exit 0（收口 Phase 4 finding-fix / gate-proof 已 tick、Closure audit 留 coordinator；`独立 closure acceptance required` 为 dispatch 前预期状态，语法检查 pass）。

负例红例（Phase 3，全部 reversible/还原后绿）：MoonBit 侧 EXPECTED_XMETA_COUNT 1028→1027 → 2 test FAILED（`1027 != 1028`、`2914 != 2915`）后还原还原后绿；reconcile 工具侧 doctored --data（xmeta total 1027）exit 1、doctored --data（view→view-ghost 未知 family）exit 1 双向 fail-closed 行全文捕获。

## Closure Findings

- [x] (minor, closure auditor round 1) reconcile-model-families.mjs 对称修复：double-fault 分支 `inventory declared ${declared.get(f)}` 同样泄漏 JS `undefined` → `?? 0`（exit 语义不变；node --test 14/14 复跑绿）。

（Phase 3 audit #audit-20261230-…-3-c7e55b18 两 minor 折入记录，Phase 4 执行者 model-wi6-phase4-executor，2026-12-30）

- minor-1（Phase 2 Decision 澄清）：四可观察面 face ① 为 namespace-LOOSE 语法良构（well-formed）口径——前缀未绑 xmlns 声明仍可解析加载，与 runner 解析器行为一致；命名空间绑定正确性不在证据面。已补入 Phase 2 Decision 记录正文（消除 WI16 对账误读）。
- minor-2（reconcile 工具措辞瑕疵）：`reconcile-model-families.mjs` per-family recount 失配消息在 family 无 inventory item 时输出 JS `undefined`（`item recount undefined != table total N`）；已改为 `recount.get(f) ?? 0` 输出实际计数 0。exit 码与 fail-closed 行为不变；`node --test nop-compat/tools/model-family-guards.test.mjs` 14/14 绿（测试未断言旧消息文本，零改动）。
- 无 P0/P1 findings；两 minor 修复后全部门禁新鲜复跑 exit 0（RAW 见 Verification）。

## Closure

- dispatch audit #audit-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-4-2f9b81d4 to model-wi6-closure-auditor
- accepted #audit-20261230-2026-12-30-9700-wi6-core-xml-model-families-plan-4-2f9b81d4: final closure audit PASS by model-wi6-closure-auditor（独立子代理，冷启动，第 4 个互异角色，≠起草/评审/三期执行与审计）——全量 fresh 门禁复跑（wasm 2426/2426·wasm-gc 2365+4·js 2371/2371·native 2429+2 exit 0）、snapshot fixed point 独立复现、P1 Executor 行格式修复后 plan-status 无 executor identity 错、minor 修复语义核验（reconcile `?? 0` 两处、doctored 红例 exit 1 fail-closed 不变、node --test 14/14）、四族结果面完备（2915 守卫/唯一 carrier/WI16 forward-booking/边界未回吞/镜像零触碰）、log 与守卫全绿；1 minor（reconcile double-fault `declared` 分支 undefined，协调者已对称修复 `?? 0` 并入 Closure Findings）。payload=06c0eddc602daadf4393d4f2ef94bdf52eb945979c9a518271ac5c5e6dc6adb7 ownership=whole-files

## Deferred But Adjudicated

## Coordinator forward-booking note（2026-12-30，lead，Phase 3 收口补记）

- `xmeta:nop-actuator-bad-model-fixture`（bad-model.xmeta，nop-dev-tools/nop-actuator 测试 fixture，计数内 fail-closed 红锚）：正式入表通道为 `nop-model-compat` WI16（slicing §2.4「49-family carrier 对账：0 空白/重复」）——WI16 执行其 Phase 3 对账时必须把本 carrier 写入 xmeta 处置表行（届时表行 carrier 由空转为该唯一 carrier），不得作为静默豁免或剔除。本指针为协调者登记的跨计划义务，roadmap 勾选不因此提前。

### 模型面 dsl case 缺口（view/xml-model 无 dsl feature；xdef/xmeta 仅 7 scenario）

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: suite 镜像只读（v1.0.0 digest 锁定），模型面 case 扩容由本 roadmap WI13 登记缺口、经 nop-parity-acceptance WI4/WI6 在 Nop 侧扩容后换钉消费；本计划以 runner/模块内全量加载/校验 harness 兑现证据，不以 case 存在为通过口径。
- Successor Required: `yes`（WI13 登记 + nop-parity-acceptance 扩容；非本计划 successor plan）
