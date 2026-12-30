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

- [x] Decision:（评审 O-2：src/gen 等路径写全路径）xpl/xlib 加载口径钉死（`parse_model_text`/`parse_xlib_text` additive wbtest 消费，零生产代码改动）；xgen 经 `render_gen_dir` 模板目录面向量形态钉死（OQ1 预裁：render 产物对账）；xpl 求值 OUT 边界文字钉死。
- [x] Add: xpl 190 / xlib 173 / xgen 282 逐文件加载向量（inventory sha256 钉定）+ 各族 `EXPECTED_*` fail-closed 守卫。
- [x] Proof: 三族全量测试绿 + 负例红路实测（四类各至少一次）；门禁四键 exit 0。

Exit Criteria:

- [x] xpl 190 / xlib 173 / xgen 282 全量证据落地，计数三方恒等，负例红。
- [x] `docs/logs/` 决策项记入。

## Phase 2 — xjs + xrun + xtask 三族全量证据 + eval 边界登记

Targets: `nop-compat/runner/`、`modules/nop-xpl`（只读消费 xrun 模板面）、本计划
Skill: none

- [x] Decision: xjs/xrun 边界钉死——模型侧 full-load 良构加载证据（xrun 经 `.xrun` 模板面、xjs 经外部可观察面 OQ2 抽检定案），`eval` 归 dsl WI8 文字钉死；xtask 6 项口径钉死。
- [x] Add: xjs 461 / xrun 63 / xtask 6 逐文件加载向量 + 各族 `EXPECTED_*` 守卫（构建副本 count-only carrier）。
- [x] Proof: 三族全量测试绿 + 四类负例实测；eval 边界与处置表行附注逐行一致；门禁四键 exit 0。

Exit Criteria:

- [x] 三族全量证据落地，计数恒等，eval 边界钉死未回吞。
- [x] `docs/logs/` 按需记入。

## Phase 3 — flux + prompt 两族全量证据 + 八族闭合

Targets: `nop-compat/runner/`、`nop-compat/tools/`、本计划
Skill: none

- [x] Decision: flux 28 / prompt 148 全量加载口径钉死（OQ3 方言负锚按 WI14 OQ5 先例唯一 carrier 子集）；八族不可加载/不支持项逐项裁定——唯一 carrier，0 未裁定项。
- [x] Add: flux/prompt 逐文件加载向量 + `EXPECTED_*` 守卫；未知 family fail-closed 负例覆盖八族通道。
- [x] Proof: 八族 owner 标签与处置表逐行一致；八族聚合 1351 items 守卫 fail-closed 实测（篡改任一族即红）；两守卫 + `model_inventory_check()` exit 0。

Exit Criteria:

- [x] 八族闭合：0 未裁定项、唯一 carrier 落位、负例红、owner 标签逐行对账通过。
- [x] 套件侧八族零 case 事实登记缺口分类项落位。
- [x] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: slug 日志、本计划
Skill: none

- [x] Fix: 独立 closure audit dispatch 后逐条消费 findings 复跑验证直至 pass（findings 记 `## Closure Findings`，如有）。
- [x] Proof: 全树四后端绿不回退（RAW）；`age-docs`/`plan-check`/`check-plan-receipt-format`/`check-log-order` exit 0；`node tools/check-test-counts.mjs <新基线>` exit 0（如计数变化）；nopDir HEAD 漂移条件性收口条款（OQ4）。
- [x] Proof: bug note/lesson 评估结论（含否定）记入收口日志条目。

Exit Criteria:

- [x] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [x] 全树门禁不回退；八族证据链完整可复跑。
- [x] `docs/logs/` 收口条目落位。

## Execution

- Executor: mwi15-executor
  （cold-start，与计划起草者/评审互异；执行期裁定：OQ1 定案 = xgen/xrun 经 `modules/nop-xpl/src/gen` `render_gen_dir` 单文件目录 + 根作用域最小真实面，模板 sha256 生成器钉定 + 产物 count/shape 守卫（xgen 绿 7 = out0/copied0 ×3 + out1/copied0 ×4）+ 错误归类分布锚（xgen 135 = eval 60 / unsupported-tag 43 / syntax 26 / include 6；xrun 31 = unsupported-tag 19 / gxrun-output 8（not-allow-output 显式拒绝 [V] 红路实测）/ syntax 4）。OQ2 定案 = xtask src 3 件抽检均为 `<c:unit>`/`<c:script>` 形 XPL 文档 → `modules/nop-xpl/src/parse` `parse_model_text` 同面消费（绿 1 + 2 c:script 面外负锚）；xjs src 231 件抽检端口内零 JS 解析底座 → 外部可观察文本面（`.lib.xjs` 非空 + @x:gen-extends 225 / plain 6 形状锚冻结）。OQ3 定案 = yaml 方言负锚按 WI14 OQ5 先例唯一 carrier 子集：prompt 74 件全族 block/folded 标量（`template: |`/`>`）子集外（0 绿 + 74 逐件负锚，子集 carrier prompt:yaml-block-scalar-dialect）；flux 4 件方言负锚逐件 carrier。全负锚逐件唯一 carrier（负锚表 path→class 冻结，carrier id = `<family>:<relPath>:<class>`，WI16 forward-booking 升旗），0 未裁定项；八族实测 = xpl 4+91、xlib 1+87（`<tags>` 包裹 + 标签实现体在声明子集外）、xgen 7+135、xjs 231 文本面、xrun 1+31、xtask 1+2、flux 10+4、prompt 0+74；聚合 1351 = src 679 + build 672。runner moon.pkg additive 增 `entropy-cloud/nop-xpl/ast` 依赖（wbtest 消费）。）

## Independence Record

- Plan author: mwi15-planner · Plan review: mwi15-plan-reviewer · Executor: mwi15-executor · 复审/收口审计: <待派>（全互异；排除全集见裁定 5）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-12500-wi15-model-template-gen-script-families-plan-1-4b9c02aa to mwi15-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-12500-wi15-model-template-gen-script-families-plan-1-4b9c02aa
  （冷启动独立评审逐项重推全 pass：12 verify 键全实核、check-inventory 排除与 WI14 交付态一致、§2.3 八族清单逐字一致、inventory 逐族自数 190/282/173/461/63/6/28/148=1351（src 679+build 672 逐行加总核符）、旧计数勘误锚按先例处理、处置表八行实读核符、真实加载面源码在案（.xrun not-allow-output 显式拒绝 [V]）、WI13 GAP 零行指向、两守卫审计者自跑 exit 0、镜像 pin 订正自证、反 slack 与范围诚实五处钉死。两处非阻塞观察供 executor 吸收：(O-1) Baseline main HEAD 为叙述面快照，Verification 复跑以收口期 main 实跑值为准；(O-2) src/gen 写全路径避免歧义。）

## Verification

- pass moon-check exec-mwi15-1-1 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass moon-check-all exec-mwi15-1-2 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass moon-fmt exec-mwi15-1-3 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass moon-test-all exec-mwi15-1-4 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass moon-test-member exec-mwi15-1-5 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass moon-info exec-mwi15-1-6 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass reconcile-model-families exec-mwi15-1-7 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass check-model-hashes exec-mwi15-1-8 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass age-docs exec-mwi15-1-9 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass plan-check exec-mwi15-1-10 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass check-plan-receipt-format exec-mwi15-1-11 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3
- pass check-log-order exec-mwi15-1-12 exit=0 payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3

RAW 尾行与证据明细: `moon-check`（`moon check --deny-warn`）exit 0；`moon-check-all`（`--target all`）exit 0；`moon-fmt`（`moon fmt --check`，全树）exit 0；`moon-test-all`（`moon test --target all`）四后端绿 RAW 尾行 = `Total tests: 2600, passed: 2600, failed: 0. [wasm]` / `Total tests: 2543, passed: 2539, failed: 0, unsupported: 4. [wasm-gc]` / `Total tests: 2545, passed: 2545, failed: 0. [js]` / `Total tests: 2605, passed: 2603, failed: 0, unsupported: 2. [native]`，exit 0——（O-1 收口期实跑口径）对计划叙述面基线（2579/2522/2524/2584）四后端恒 +21 = 本八族证据面新增测试块，零失败零回退、unsupported 面不变；`moon-test-member`（`cd nop-compat/runner && moon test --target all`）四后端同 RAW 绿 exit 0；`moon-info`（`cd nop-compat/runner && moon info`）exit 0 且 tracked mbti 零 diff（worktree git status 实证）；`reconcile-model-families`（`node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration`）exit 0（49 families three-way aligned，items 10925 = src 5515 + build 5410，pin 8d1d72abfe…）；`check-model-hashes`（同 --nop-dir）exit 0（5515 src items sha256 全验，5410 build copies skipped；报告 nopDir HEAD cc59fa9a 漂移、src 子集零漂移——WI14 Deferred parity 换钉 carrier 不触、镜像不重钉）；`check-inventory` verify 键集显式排除（裁定 9，不重试不伪造；八族证据面由两守卫独立承载）；`age-docs` 三查（`check-doc-references`/`check-doc-timeliness`/`check-docs-garbled --blocking`）exit 0；`plan-check`（`node tools/plan-status.mjs --check <plan>`）exit 0；`check-plan-receipt-format docs/plans/nop-model-compat` exit 0（10 plan 扫描 0 malformed）；`check-log-order` exit 0；`node tools/check-test-counts.mjs 2600,2543,2545,2605`（新基线，八族语料守卫 +21 实数）exit 0。负例红路实测：xpl/xlib/xrun/xtask/flux/prompt 逐族 fail-closed 负锚逐件红（含 `.xrun` not-allow-output 拒绝 [V] 8 件红路）；八族 tamper-red（任一族 total 篡改即红）+ 八族 ghost 通道 fail-closed（bidirectional 由 tools 侧既有 reconcile 负例承载）；未知 c: 标签/include 缺失探针红。payload 双跑复现逐位一致（fixed point）；64 字符逐 token 复核在案；被替换旧 hash inventory 扫描零残留（本计划首次写哈希，无被替换旧值；plan 内其余 64-hex token 均为 pin/base 实名哈希非回执 token）。

- payload ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3 base=1b0f4577b5d1a5fb3ce215981be63a696a560008 paths=["docs/logs/2026/12-30-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-31-12500-wi15-model-template-gen-script-families-plan.md","nop-compat/runner/model_flux_corpus.mbt","nop-compat/runner/model_prompt_corpus.mbt","nop-compat/runner/model_template_corpus.mbt","nop-compat/runner/model_template_corpus_wbtest.mbt","nop-compat/runner/model_xgen_corpus.mbt","nop-compat/runner/model_xjs_corpus.mbt","nop-compat/runner/model_xlib_corpus.mbt","nop-compat/runner/model_xpl_corpus.mbt","nop-compat/runner/model_xrun_corpus.mbt","nop-compat/runner/model_xtask_corpus.mbt","nop-compat/runner/moon.pkg","nop-compat/tools/gen-model-xml-corpus.mjs"]
## Closure Findings
- 复审非阻塞观察：dispatch 摘要 wbtest 计数 23 vs 实际 21（与 RAW +21 delta 一致）——仅简报面差异，零交付缺陷。

（findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-12500-wi15-model-template-gen-script-families-plan-1-a7c33b19 to mwi15-fix-auditor
- accepted #audit-20261231-2026-12-31-12500-wi15-model-template-gen-script-families-plan-1-a7c33b19: 复审 FIX AUDIT VERDICT pass（模板/生成/脚本八族全量兼容覆盖计划全项独立复验：门禁 RAW 全键实跑 exit 0 且四后端 2600/2543(2539+4)/2545/2605(2603+2) 与执行者逐位一致（基线精确 +21/backend = 21 新 wbtest 块算术核符）；payload 21dd577d 十四路径双跑定点复现、12 pass 行 + 恰 1 proof 行、唯一 64-hex token、零残留；零生产代码改动（modules/ diff 空、moon.pkg 单 additive 导入）；24 EXPECTED_* 常量 + 八族逐族 src/build 拆分与 inventory 复数全等 + 1351 聚合防篡改 + ghost 双向 + sha256 live 守卫全绿；loader-face 诚实性专项——modules/ grep 实证无 JS/xjs 解析器（xjs 文本面成立）、xrun 8 项 not-allow-output [V] 拒绝、prompt 0 绿 + 74 block-scalar 整族 carrier 子集、3 语料锚逐位抽验全中；WI16 forward-booking 在案、0 未裁定；语法/诚实全项通过（suite 镜像含 inventories 零 diff、Nop 只读、roadmap 零 diff、check-inventory 未运行未伪造、eval OUT 钉死、WI13 GAP 不伪称关闭））payload=ad719623b19c19753e240fbbbf64ba2e242c2fb73909aa4391f1b678d82f32c3 ownership=whole-files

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
