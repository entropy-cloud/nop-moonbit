---
status: active
mission: nop-model-compat
work-item: WI14
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, check-inventory, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-11800-wi14-model-resource-config-families-plan 资源/配置模型族全量兼容覆盖

> 来源: `docs/roadmaps/nop-model-compat-roadmap.md` WI14（全行实读）；Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.2；Deliverable: 资源/配置模型族兼容证据链；deps: WI1 ✓。
> 切片义务（§2.2 实读）：族清单 dict / i18n / beans / json-config / yaml-config / yml-config；逐族全量加载/校验并保留 `full-load` 口径；beans/json-config/yaml-config/yml-config 的 IoC 配置加载语义归 `nop-service-runtime-compat` WI1，本切片只拥有模型族全量覆盖证据与唯一不支持 carrier；未知 family fail-closed；4-phase 骨架。
> 相关: deps WI1 ✓（inventory/哈希/处置表 harness）；同 roadmap 先例：WI6（核心 XML 四族全量证据链，最近结构模板）✓、WI13 ✓（缺口需求单判定口径消费）。
> 协调者裁定（2026-12-31，lead）：(1) bare WI14；plan-id `11800`（实核空位）。(2) worktree `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`；日志 slug 后缀形。(3) receipt 语法全套：canonical sections；receipt 区 bare prose；Closure accepted 行禁 `findings=` 字面记号（含反引号形）；单条裸 `- Executor:` 行 + 附注缩进 prose；conclusions 落 receipt sections 内；payload converge-then-commit 不动点、64 字符逐 token 复核、被替换旧 hash inventory 扫描（lesson 10 增补规则 dogfood）；base 哈希全长度；折叠声明以 grep 实证。(4) suite 只读、Nop 只读、登记≠覆盖纪律、roadmap WI14 勾选 = coordinator 专属。(5) 审计者排除 = nmod1–nmod5 五 actor + model-wi6-* + mwi7 四 actor + mwi13 四 actor + 跨 roadmap Independence Record 在案 actor + 本计划自有 actor（planner/plan-reviewer/executor/auditor 全互异）；re-audit-until-pass。(6) 零行为变更基线：证据承载以 harness/fixture/corpus 向量为主，仅消费既有加载面，不得为证据面新造生产语义。(7) **OQ1 裁定：pin 处置表重钉归本计划 Phase 1**（WI1 载体口径沿袭的 additive 数据再生，WI14 为该六族证据的 owner work-item——重钉属证据交付前置义务而非跨 WI 越界；构建副本 carrier parity-wi4 规则不变；drift 登记行同步更新；重钉逻辑零变更仅数据面再生，WI8 深审将对重钉 diff 全量复核）。(8) OQ2 裁定：§2.2 旧计数（beans 529/1323）勘误锚落本计划正文（历史叙述面不回改；lesson 18 口径：权威面=inventory 镜像已现值）。(9) OQ3 裁定：六族套件缺口增补留 WI8 深审 findings 通道（§5.3 唯一合法增补）+ WI16 对账携带，本计划不自行扩单。(10) OQ4 裁定：dict 族允许 additive 测试面 wbtest 向量消费既有加载器（零生产代码改动）。(11) OQ5 裁定：i18n 语料非 yaml 语法变体按 WI6 Phase 3 模式执行期定案（唯一 carrier 子集登记而非全量断言）。(12) 门禁基线 = WI13 后现值；测试计数预期零漂移（注释级/数据面改动不改计数；corpus 守卫增测试块则记录实际计数对账）。
> 规划探针（2026-12-31，实探在案，只读）：
> (1) **族计数实探（inventory @ pin `8d1d72abfe`，逐族实数）**：dict 311、i18n 252、beans 506、json-config 108、yaml-config 99、yml-config 24，合计 **6 families / 1300 items**。§2.2 原文「beans 529 / 共 1323 items」为 pin `5b0e96ca` 时代计数——按 WI13 需求单 §1.4 权威口径取现值，旧计数偏差如实登记（裁定 8）。
> (2) **runner 处置表实态**：六族行均已存在（owner = `nop-model-compat WI14`；classes 均 `full-load`、carrier 均空）——WI1 已钉处置口径，本计划交付六族全量加载/校验证据填实行。**当前 `model_inventory_data.mbt`/`reconcile-model-families.mjs`/`check-model-hashes.mjs` 仍钉 `5b0e96ca/11008`，对 v1.1.0 镜像实跑 exit 1（total 11008 != 10925；beans 529→506、xdef 358→368、xmeta 1028→1033 等行漂移）**——裁定 (7) 前置义务。
> (3) **MoonBit 侧加载面实探**：dict 族真实加载器 `modules/nop-datav/src/dict`（`dict_model_from_yaml`/DictError fail-closed）；yaml/json 语法底座 `modules/nop-serialization`；IoC 运行时 `modules/nop-ioc`（OUT）；i18n 无专用 module → 除 dict 外各族按 WI6 先例「外部可观察加载/解析/校验面」诚实范围交付。
> (4) **套件实态**：dsl surface 零 dict/i18n/beans/config feature 键——六族套件侧零 case；WI13 需求单 GAP 行不覆盖本六族（诚实消费结论：消费其判定/契约口径，不伪称关闭 GAP 行）。

## Current Baseline

- 固定 pin `8d1d72abfe…` inventory（v1.1.0 镜像，10925 items / 49 families）六族实测：dict 311、i18n 252、beans 506、json-config 108、yaml-config 99、yml-config 24 = 1300 items。
- 既有 harness（WI1 交付）：`reconcile-model-families.mjs`（三方对账、未知 family fail-closed）、`check-model-hashes.mjs`（src 逐项 sha256 守卫）、`check-inventory.mjs`、runner `model_inventory_check()` 49 族不变量。**当前对 v1.1.0 均 drift（pin 5b0e96ca 数据面）**——裁定 (7) 前置义务。
- 证据承载先例：WI6 全量 corpus harness 形态（生成器 verbatim 嵌入 + FIPS 180-4 sha256 本地面 + `EXPECTED_*_COUNT/_SRC_COUNT/_BUILD_COUNT` 三方恒等守卫 + 四类负例 + 构建副本 count-only carrier parity-wi4），生成器 `nop-compat/tools/gen-model-xml-corpus.mjs` 可扩族复用。
- MoonBit 加载面：dict 族真实加载器在树；yaml/json 底座 `nop-serialization`；IoC OUT。
- 套件镜像规则：v1.1.0 只读；dsl surface 零本六族 feature；登记≠覆盖按 WI13 需求单 §1.2。
- 门禁基线：main HEAD（WI13 后）现值；测试计数预期零漂移（裁定 12）。
- ISS-0054 边界：本切片六族不依赖 kernel-cli 注册通道；零 channel-gap 新行。

## Goals

- **pin 对账闭合（前置）**：处置表重钉至 inventory `8d1d72abfe`（49 行计数全量按现值再生，additive 数据面；owner 标签保持 `nop-model-compat WI14`），三工具/守卫 exit 0；旧 pin 计数退役勘误锚落本计划正文。
- **六族 1300 items 全量逐文件加载/校验证据链**（dict 311 / i18n 252 / beans 506 / json-config 108 / yaml-config 99 / yml-config 24），保留 `full-load`：dict = 真实加载器逐文件向量 + corpus 守卫双层；i18n/yaml/yml/json/beans = WI6 先例外部可观察面 + `EXPECTED_*` fail-closed 守卫 + 四类负例；**不落 IoC 装配/求值语义**（OUT 边界文字钉死）。
- **不支持子集唯一 carrier**：逐项裁定不可加载/不支持项，每个记唯一 carrier（Decision 正文 + WI16 forward-booking 升旗），0 未裁定项；未知 family fail-closed 负例覆盖六族通道。
- **登记边界 fail-loud**：suite 零字节；套件侧六族零 case 事实如实登记（Deferred 分类项先例形）；WI13 GAP 行不覆盖本六族——消费判定/语料口径，不伪称关闭 GAP 行。
- 发布要件：四后端全绿不回退、全树门禁不回退、涉及 README/mbti 更新、Nop 侧与 suite 零触碰。

## Non-Goals

- suite 镜像任何新增/修改（登记缺口走 WI13 §5.3 增补通道 + parity 扩容通道）。
- beans/config 四族 IoC 配置加载语义（归 nop-service-runtime-compat WI1）；dict 运行时转换消费面。
- Nop 参考实现任何代码变更；Nop 侧全程只读。
- inventory 全量重算与重钉（v1.1.0 镜像即权威）。
- 其余 43 族（WI2–WI7、WI15–WI17、跨 roadmap carrier 承接）。
- roadmap 任何勾选变更（coordinator 专属）。

## Task Route

- Type: `implementation`（模型族全量加载/校验证据 harness 与向量化 + 处置表 pin 重钉数据再生）
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` §2.2、`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5、`docs/architecture/nop-compat-suite.md`、`docs/requirements/nop-model-dsl-surface-gap-requirements.md` §1/§3（消费）
- Skill Selection Basis: `nop-git`；切片边界已由 §2.2 钉死。

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all`（Phase 1 回填实际 member 路径） |
| `moon-info` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon info` |
| `reconcile-model-families` | `node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-model-hashes` | `node nop-compat/tools/check-model-hashes.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-inventory` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-11800-wi14-model-resource-config-families-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat/2026-12-31-11800-wi14-model-resource-config-families-plan.md` |
| `check-log-order` | `node tools/check-log-order.mjs` |

环境前置：nopDir 共享 worktree 只读消费；无需 PostgreSQL；无端口/秘钥。

## Phase 1 — pin 重钉闭合 + dict + i18n 两族全量加载/校验证据

Targets: `nop-compat/runner/model_inventory_data.mbt`、`nop-compat/tools/`（生成器扩族）、`nop-compat/runner/`（corpus/wbtest 落位）、`modules/nop-datav`（只读消费向量）、本计划
Skill: `nop-git`

- [ ] Decision: 裁定 (7) 重钉载体与范围钉死（含评审 O-1：inventory 头 nopDir 字段与门禁实跑目录对齐；O-2：勘误锚正文同时覆盖 roadmap WI1 行「11008」叙述面偏差）——处置表 49 行计数全量按 inventory `8d1d72abfe` 现值再生（生成/校验逻辑零变更，additive 数据面）；dict/i18n 证据落位模块与 harness 形态钉死；回填 `moon-test-member`/`moon-info` 实际 member 路径。
- [ ] Add: 处置表重钉后三方恒等实证实跑：`reconcile-model-families`/`check-model-hashes`（v1.1.0 nopDir）exit 0、`model_inventory_check()` 绿；旧 pin 计数退役勘误锚落本计划正文。
- [ ] Add: dict 族可检出 src 项逐文件加载向量（真实加载器 + inventory sha256 钉定）+ `EXPECTED_DICT_COUNT/SRC/BUILD` fail-closed 守卫；i18n 族同形 corpus 向量 + 守卫（OQ5 执行期定案）。
- [ ] Proof: 两族全量测试绿 + 负例红路实测（计数漂移、缺文件、哈希不符、畸形/不可加载各至少一次）；门禁四键 exit 0。

Exit Criteria:

- [ ] pin 对账闭合：三工具/守卫对 v1.1.0 inventory exit 0，勘误锚在案。
- [ ] dict 311 / i18n 252 全量证据落地，计数三方恒等，fail-closed 负例红。
- [ ] `docs/logs/` 决策项记入。

## Phase 2 — json-config + yaml-config + yml-config 三族全量加载/校验与 IoC 边界对账

Targets: `nop-compat/runner/`、`modules/nop-serialization`（只读消费）、本计划
Skill: none

- [ ] Decision: 三 config 族加载口径钉死——外部可观察面与 OUT 边界（IoC 归 service-runtime WI1）文字钉死记入计划正文；语料形态与生成器扩族方式钉死。
- [ ] Add: json-config 108 / yaml-config 99 / yml-config 24 逐文件加载向量 + 各族 `EXPECTED_*` fail-closed 守卫（构建副本 count-only carrier）。
- [ ] Proof: 三族全量测试绿 + 四类负例实测；IoC 边界与处置表行附注逐行一致；门禁四键 exit 0。

Exit Criteria:

- [ ] 三 config 族全量证据落地，计数恒等，IoC 边界钉死未回吞。
- [ ] `docs/logs/` 按需记入。

## Phase 3 — beans 族全量证据 + 六族闭合

Targets: `nop-compat/runner/`、`nop-compat/tools/`、本计划
Skill: none

- [ ] Decision: beans 族 506 项全量加载口径钉死；六族不可加载/不支持项逐项裁定——唯一 carrier（Decision 正文 + WI16 forward-booking 升旗），0 未裁定项。
- [ ] Add: beans 逐文件加载向量 + `EXPECTED_BEANS_COUNT/SRC/BUILD` 守卫；未知 family fail-closed 负例覆盖六族通道。
- [ ] Proof: 六族 owner 标签与处置表逐行一致；六族聚合 1300 items 守卫 fail-closed 实测（篡改任一族计数即红）；两守卫 + `model_inventory_check()` exit 0。

Exit Criteria:

- [ ] 六族闭合：0 未裁定项、唯一 carrier 落位、负例红、owner 标签逐行对账通过。
- [ ] 套件侧六族零 case 事实登记缺口分类项落位。
- [ ] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: slug 日志、本计划
Skill: none

- [ ] Fix: 独立 closure audit dispatch 后逐条消费 findings 复跑验证直至 pass（findings 记 `## Closure Findings`，如有）。
- [ ] Proof: 全树四后端绿不回退（RAW）；`age-docs`/`plan-check`/`check-plan-receipt-format`/`check-log-order` exit 0；`node tools/check-test-counts.mjs <新基线>` exit 0（如计数变化）；nopDir HEAD 漂移条件性收口——若收口前重钉漂移，六族两守卫重跑并记录重对账。
- [ ] Proof: bug note/lesson 评估结论（含否定）记入收口日志条目。

Exit Criteria:

- [ ] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [ ] 全树门禁不回退；六族证据链完整可复跑。
- [ ] `docs/logs/` 收口条目落位。

## Execution

- Executor: （dispatch 时由 coordinator 填写；单条裸行 + 附注缩进 prose）

## Independence Record

- Plan author: mwi14-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（全互异；排除全集见裁定 5）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-11800-wi14-model-resource-config-families-plan-1-4068eb7c to mwi14-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-11800-wi14-model-resource-config-families-plan-1-4068eb7c
  （冷启动独立评审逐项重推全 pass：六族清单与 §2.2 逐字一致；13 verify 键全实核（reconcile 实跑 exit 1 漂移明细逐行吻合/check-model-hashes drift 行实出/check-inventory file-arg 形核符）；inventory 六族逐族自数 = 311/252/506/108/99/24 = 1300 与计划全量一致；§2.2 旧计数勘误锚（裁定 8）为正确处理；处置表六族行 owner/classes/carrier 实读核符、重钉前置义务与边界裁定成立；dict 真实加载器在树；WI13 需求单 19 条 GAP 行零行指向本六族——消费口径诚实。反 slack 面齐全（逐族 EXPECTED_* 守卫/四类负例/唯一 carrier/1300 聚合守卫篡改即红）。范围诚实三处文字钉死。两处非阻塞观察供 executor 吸收：(O-1) inventory 头 nopDir 字段须与门禁实跑目录对齐否则 exit 0 不可达；(O-2) roadmap WI1 行「11008 items」叙述面偏差——勘误锚正文同时覆盖此行。）

## Verification

（各 verify 键 pass 行 + payload converge-then-commit 不动点行。）

## Closure Findings

（findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

（dispatch audit + accepted 回执落此处；roadmap WI14 勾选 = coordinator 专属。）

## Deferred But Adjudicated

### 模型面 dsl case 缺口（六族在 dsl surface 无 feature 键、零 case）

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: suite 镜像只读；六族套件侧扩容需求未被 WI13 需求单 GAP 行覆盖（增补唯一通道 = WI8 深审 findings §5.3 + parity Nop 侧通道）；本计划以 runner/模块内全量 harness 兑现证据，不以 case 存在为通过口径。
- Successor Required: `yes`（WI13 需求单增补裁决 + nop-parity-acceptance 扩容；非本计划 successor plan）

### §2.2 旧计数勘误锚（beans 529/1323 → 506/1300）

- Classification: `watch-only residual`（勘误锚落本计划正文；切片 doc 现值引用面修正归后续轮 follow-up 候选）
- Why Not Blocking Closure: 历史叙述面不回改（lesson 18 口径：权威面 = inventory 镜像已现值，§2.2 为叙述面）。
- Successor Required: `no`
