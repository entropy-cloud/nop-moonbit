---
status: active
mission: nop-model-compat
work-item: WI15
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-12500-wi15-model-template-gen-script-families-plan 模板/生成/脚本模型族全量兼容覆盖

> 来源: `docs/roadmaps/nop-model-compat-roadmap.md` WI15（全行实读）；Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.3；Deliverable: 模板/生成/脚本模型族兼容证据链；deps: WI1 ✓。
> 切片义务（§2.3 实读）：族清单 xgen / xpl / xlib / xjs / xrun / xtask / flux / prompt，共 8 families；逐族全量加载/校验并保留处置类别：xjs/xrun 的 `eval` 语义归 `nop-dsl-compat` WI8，xpl 的模板/表达式求值面归既有内核/dsl 承载；其余族按 `full-load` 验收；不支持项登记唯一 carrier；未知 family fail-closed；4-phase 骨架。
> 相关: deps WI1 ✓；最近结构模板 WI14（资源/配置六族，刚交付 @ 54fd029）✓——沿袭 corpus harness、唯一 carrier、WI16 forward-booking、scoped 键诚实口径；先例 WI6 ✓、WI13 ✓（判定口径消费）。
> 协调者裁定（2026-12-31，lead）：(1) bare WI15；plan-id `12500`（实核空位：最高 11800，+700）。(2) worktree `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`；日志 slug 后缀形。(3) receipt 语法全套：canonical sections；receipt 区 bare prose；Closure accepted 行禁 `findings=` 字面记号（含反引号形）；单条裸 `- Executor:` 行 + 附注缩进 prose；payload converge-then-commit 不动点、64 字符逐 token 复核、被替换旧 hash inventory 扫描；base 哈希全长度；折叠声明以 grep 实证。(4) suite 只读、Nop 只读、登记≠覆盖、roadmap WI15 勾选 = coordinator 专属。(5) 审计者排除 = nmod1–nmod5 + model-wi6-* + mwi7/mwi13/mwi14 各四 actor + 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(6) 零行为变更：仅消费既有加载面，不得为证据面新造生产语义。(7) ISS-0054：零 channel-gap 新行。(8) 门禁基线 = WI14 后现值 2579/2522/2524/2584；additive 测试块按实际计数对账。(9) **verify 键外部易变面排除（WI14 gate-defect 勘误 dogfood）**：`check-inventory` 不入 verify 键集（gate defect 立案 WI14 Deferred；parity 通道换钉批次 carrier；本计划不重试、不伪造 exit 0）。(10) **OQ1 预裁：处置表无需再重钉**（WI14 已重钉 @ `8d1d72abfe`，八族行现值在案）——纯 additive 证据交付，零处置表数据面变更；**镜像 pin 事实订正**：镜像仍钉 `8d1d72abfe`，`cc59fa9a` 为 nopDir（Nop 侧）HEAD——镜像换钉 = parity 通道 carrier（WI14 Deferred 立案），本计划不触。(11) OQ2–OQ4 执行期定案（xgen/xrun render 产物对账形态预裁倾向真实面；xjs/xtask 形态抽检后钉口径；yaml 方言负锚按 WI14 OQ5 先例唯一 carrier 子集；parity 换钉竞态按条件性收口条款）。

## Current Baseline

- 固定 pin `8d1d72abfe…` inventory（v1.1.0 镜像，10925 items / 49 families）八族实测：xpl 190、xgen 282、xlib 173、xjs 461、xrun 63、xtask 6、flux 28、prompt 148 = **1351 items（src 679 + build 672）**。镜像仍钉 `8d1d72abfe`；nopDir HEAD `cc59fa9a`（漂移，换钉归 parity carrier——裁定 10）。
- 处置表 49 行 @ pin `8d1d72abfe`（WI14 重钉现值）：八族 WI15 行 owner/classes 如裁定表、carrier 全空；`reconcile-model-families.mjs`/`check-model-hashes.mjs` exit 0 基线在案。
- 证据承载先例：WI14 corpus harness 形态（生成器 verbatim 嵌入 + sha256 本地面 + `EXPECTED_*_COUNT/_SRC/_BUILD` 三方恒等守卫 + 四类负例 + 构建副本 count-only carrier parity-wi4 + 未知 family ghost 行 bidirectional）。
- MoonBit 加载面：xpl/xlib 真实加载器（`modules/nop-xpl/src/parse` `parse_model_text`/`parse_xlib_text` XplError fail-closed）+ xgen/xrun 模板目录渲染面（`src/gen` `render_gen_dir`/`is_gen_template_file`，`.xrun` not-allow-output 显式拒绝 [V]）在树；xjs/xtask/flux/prompt 无专用加载器 → 外部可观察良构解析面（WI14 两分先例）；yaml/json 底座 `nop-serialization`；xjs/xrun eval OUT → dsl WI8。
- 套件镜像：v1.1.0 只读；dsl surface 零本八族 feature；WI13 需求单 GAP 行零行指向本八族（诚实消费）。
- 门禁基线：main HEAD cf3ed49；测试计数 2579/2522/2524/2584。
- ISS-0054：零 channel-gap 新行。

## Goals

- **八族 1351 items 全量逐文件加载/校验证据链**：xpl/xlib = 真实加载器逐文件向量 + corpus 守卫双层；xgen/xrun = 既有模板目录渲染面向量 + 守卫（OQ1 执行期定案：预裁 render 产物对账形态——模板 sha256 钉定 + 产物 count/形态守卫，更贴真实面）；xjs/xtask/flux/prompt = WI14 先例外部可观察面 + `EXPECTED_*` fail-closed 守卫 + 四类负例；**不落求值/执行语义**（OUT 边界文字钉死）。
- **不支持子集唯一 carrier**：逐项裁定，每个记唯一 carrier（Decision 正文 + WI16 forward-booking 升旗），0 未裁定项；未知 family fail-closed 负例覆盖八族通道。
- **登记边界 fail-loud**：suite 零字节；套件侧八族零 case 事实如实登记；WI13 GAP 行不覆盖本八族——不伪称关闭 GAP 行。
- **§2.3 旧计数勘误锚**（xpl 191→190、xlib 171→173、1350→1351）落本计划正文（lesson 18 口径）。
- 发布要件：四后端全绿不回退、全树门禁不回退、涉及 README/mbti 更新、Nop 侧与 suite 零触碰。

## Non-Goals

- xjs/xrun 脚本执行求值语义（归 nop-dsl-compat WI8）；xpl 求值兼容声明（内核/dsl 既有承载）。
- suite 镜像任何新增/修改（增补走 WI8 深审 §5.3 + parity 扩容通道）。
- Nop 参考实现任何代码变更；Nop 侧全程只读。
- 镜像 inventory 重钉/换钉批次（parity 通道 carrier；本计划不重试 check-inventory——裁定 9）。
- 其余 41 族。
- roadmap 任何勾选变更（coordinator 专属）。

## Task Route

- Type: `implementation`（模型族全量加载/校验证据 harness 与向量化，纯 additive）
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` §2.3、`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5、`docs/architecture/nop-compat-suite.md`、`docs/requirements/nop-model-dsl-surface-gap-requirements.md` §1/§3（消费）
- Skill Selection Basis: `nop-git`。

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon info` |
| `reconcile-model-families` | `node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-model-hashes` | `node nop-compat/tools/check-model-hashes.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-12500-wi15-model-template-gen-script-families-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

（verify 键集有意排除 `check-inventory`：gate defect 已知——裁定 9；补救归 parity 换钉 carrier。）

环境前置：nopDir 共享 worktree 只读消费；无需 PostgreSQL；无端口/秘钥。

## Phase 1 — xpl + xlib + xgen 三族全量加载/校验证据（真实加载面）

Targets: `nop-compat/runner/`、`nop-compat/tools/`（生成器扩族）、`modules/nop-xpl`（只读消费）、本计划
Skill: `nop-git`

- [ ] Decision:（评审 O-2：src/gen 等路径写全路径）xpl/xlib 加载口径钉死（`parse_model_text`/`parse_xlib_text` additive wbtest 消费，零生产代码改动）；xgen 经 `render_gen_dir` 模板目录面向量形态钉死（OQ1 预裁：render 产物对账）；xpl 求值 OUT 边界文字钉死。
- [ ] Add: xpl 190 / xlib 173 / xgen 282 逐文件加载向量（inventory sha256 钉定）+ 各族 `EXPECTED_*` fail-closed 守卫。
- [ ] Proof: 三族全量测试绿 + 负例红路实测（四类各至少一次）；门禁四键 exit 0。

Exit Criteria:

- [ ] xpl 190 / xlib 173 / xgen 282 全量证据落地，计数三方恒等，负例红。
- [ ] `docs/logs/` 决策项记入。

## Phase 2 — xjs + xrun + xtask 三族全量证据 + eval 边界登记

Targets: `nop-compat/runner/`、`modules/nop-xpl`（只读消费 xrun 模板面）、本计划
Skill: none

- [ ] Decision: xjs/xrun 边界钉死——模型侧 full-load 良构加载证据（xrun 经 `.xrun` 模板面、xjs 经外部可观察面 OQ2 抽检定案），`eval` 归 dsl WI8 文字钉死；xtask 6 项口径钉死。
- [ ] Add: xjs 461 / xrun 63 / xtask 6 逐文件加载向量 + 各族 `EXPECTED_*` 守卫（构建副本 count-only carrier）。
- [ ] Proof: 三族全量测试绿 + 四类负例实测；eval 边界与处置表行附注逐行一致；门禁四键 exit 0。

Exit Criteria:

- [ ] 三族全量证据落地，计数恒等，eval 边界钉死未回吞。
- [ ] `docs/logs/` 按需记入。

## Phase 3 — flux + prompt 两族全量证据 + 八族闭合

Targets: `nop-compat/runner/`、`nop-compat/tools/`、本计划
Skill: none

- [ ] Decision: flux 28 / prompt 148 全量加载口径钉死（OQ3 方言负锚按 WI14 OQ5 先例唯一 carrier 子集）；八族不可加载/不支持项逐项裁定——唯一 carrier，0 未裁定项。
- [ ] Add: flux/prompt 逐文件加载向量 + `EXPECTED_*` 守卫；未知 family fail-closed 负例覆盖八族通道。
- [ ] Proof: 八族 owner 标签与处置表逐行一致；八族聚合 1351 items 守卫 fail-closed 实测（篡改任一族即红）；两守卫 + `model_inventory_check()` exit 0。

Exit Criteria:

- [ ] 八族闭合：0 未裁定项、唯一 carrier 落位、负例红、owner 标签逐行对账通过。
- [ ] 套件侧八族零 case 事实登记缺口分类项落位。
- [ ] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: slug 日志、本计划
Skill: none

- [ ] Fix: 独立 closure audit dispatch 后逐条消费 findings 复跑验证直至 pass（findings 记 `## Closure Findings`，如有）。
- [ ] Proof: 全树四后端绿不回退（RAW）；`age-docs`/`plan-check`/`check-plan-receipt-format`/`check-log-order` exit 0；`node tools/check-test-counts.mjs <新基线>` exit 0（如计数变化）；nopDir HEAD 漂移条件性收口条款（OQ4）。
- [ ] Proof: bug note/lesson 评估结论（含否定）记入收口日志条目。

Exit Criteria:

- [ ] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [ ] 全树门禁不回退；八族证据链完整可复跑。
- [ ] `docs/logs/` 收口条目落位。

## Execution

- Executor: <待派>（cold-start，与计划起草者/评审互异；执行期裁定落 Execution 附注。）

## Independence Record

- Plan author: mwi15-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（全互异；排除全集见裁定 5）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-12500-wi15-model-template-gen-script-families-plan-1-4b9c02aa to mwi15-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-12500-wi15-model-template-gen-script-families-plan-1-4b9c02aa
  （冷启动独立评审逐项重推全 pass：12 verify 键全实核、check-inventory 排除与 WI14 交付态一致、§2.3 八族清单逐字一致、inventory 逐族自数 190/282/173/461/63/6/28/148=1351（src 679+build 672 逐行加总核符）、旧计数勘误锚按先例处理、处置表八行实读核符、真实加载面源码在案（.xrun not-allow-output 显式拒绝 [V]）、WI13 GAP 零行指向、两守卫审计者自跑 exit 0、镜像 pin 订正自证、反 slack 与范围诚实五处钉死。两处非阻塞观察供 executor 吸收：(O-1) Baseline main HEAD 为叙述面快照，Verification 复跑以收口期 main 实跑值为准；(O-2) src/gen 写全路径避免歧义。）

## Verification

（各 verify 键 pass 行 + payload converge-then-commit 不动点行。）

## Closure Findings

（findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

（dispatch audit + accepted 回执落此处；roadmap WI15 勾选 = coordinator 专属。）

## Deferred But Adjudicated

### 模型面 dsl case 缺口（八族在 dsl surface 无 feature 键、零 case）

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: suite 镜像只读；八族扩容需求未被 WI13 GAP 行覆盖（实读零行指向本八族；增补唯一通道 = WI8 深审 findings §5.3 + parity Nop 侧通道）；以 runner/模块内全量 harness 兑现证据。
- Successor Required: `yes`（WI13 需求单增补裁决 + parity 扩容；非本计划 successor plan）

### §2.3 旧计数勘误锚（xpl 191→190、xlib 171→173、1350→1351）

- Classification: `watch-only residual`（勘误锚落本计划正文；叙述面不回改——lesson 18 口径）
- Why Not Blocking Closure: 权威面 = inventory 镜像现值；处置表/守卫按现值已闭合。
- Successor Required: `no`

### check-inventory gate-defect 承继声明（不重入、不重钉）

- Classification: `watch-only residual`（WI14 Deferred 立案：镜像 pin `8d1d72abfe` vs nopDir HEAD `cc59fa9a` 全套派生件换钉 = parity 通道批次 carrier）
- Why Not Blocking Closure: verify 键集显式排除该键（裁定 9）；八族证据面由两守卫独立承载。
- Successor Required: `yes`（reopening event: parity 通道 cc59fa9a 换钉批次）
