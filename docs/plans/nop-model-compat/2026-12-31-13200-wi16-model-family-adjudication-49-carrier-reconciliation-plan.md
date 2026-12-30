---
status: active
mission: nop-model-compat
work-item: WI16
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan 待裁决模型族支持子集裁定与 49 族 carrier 对账

> 来源: `docs/roadmaps/nop-model-compat-roadmap.md` WI16（全行实读）；Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.4；Deliverable: 支持子集裁定与 49 族 carrier 对账证据；deps: WI1 ✓。
> 切片义务（§2.4 实读）：mapper / register-model / xdoc / xpt / amis-page 五族支持子集裁定 + 唯一 carrier（不得以内部单测冒充兼容声明）；amis-page scope §6 out-of-scope；49 行 owner 标签对账（§5.2）；**结果是裁定与对账，非加载兼容声明**；不把待裁决留作兼容声明。
> 相关: deps WI1 ✓；先例 WI14（11800）/WI15（12500）——**WI16 为二者 forward-booking 旗标的唯一裁决出口**（WI14 15 carriers + WI15 八族负锚/子集 carriers）。
> 协调者裁定（2026-12-31，lead）：(1) bare WI16；plan-id `13200`（实核空位：最高 12500，+700）。(2) worktree `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`；日志 slug 后缀形。(3) receipt 语法全套（canonical sections；receipt 区 bare prose；Closure accepted 行禁 `findings=` 字面记号含反引号形；单条裸 `- Executor:` 行 + 附注缩进 prose；payload converge-then-commit 不动点、64 字符逐 token 复核、被替换旧 hash inventory 扫描；base 哈希全长度；折叠声明以 grep 实证）。(4) suite 只读、Nop 只读、登记≠覆盖、roadmap WI16 勾选 = coordinator 专属。(5) ISS-0054 零 channel-gap 新行。(6) 审计者排除 = nmod1–nmod5 + model-wi6-* + mwi7/mwi13/mwi14/mwi15 各四 actor + 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(7) **核心 exit criterion：forward-booking 旗标全量裁决 0 未决**（WI14 15 carriers + WI15 八族负锚/子集 carriers——逐条 adopted/boundary-attribution/successor 分类）。(8) check-inventory 不入 verify 键集（WI14 gate-defect 承继声明；parity 换钉 carrier）。(9) **OQ1 裁定：零数据面变更，carrier 裁定记录落本计划 Decision 正文**——§5.2 权威标签形即现值（实测 49 行 owner 标签已合目标形；15 行 WI16 相关行中唯一 in-field carrier = amis-page `out-of-scope:amis-page` 已核符），其余「WI16 登记唯一 carrier」行的 carrier 实体由其 owner roadmap 已交付计划承载（对账核其可达性），本计划不写 `model_inventory_data.mbt` carrier 字段（写字段 = 数据面变更守卫级联，如裁定需要另立 carrier）；**OQ2 裁定：零新增测试块**（守卫/ghost 已承载负例面，裁定面非测试面）；**OQ3 裁定：xjs 整族文本面按 1 条 whole-family carrier + 冻结形态锚消费**（不逐项 231 条展开）。(10) 门禁基线 = WI15 后 2600/2543/2545/2605，预期零漂移。
> 规划探针（2026-12-31，实探在案，只读）：
> (1) **处置表 49 行实读（`model_inventory_data.mbt` @ pin `8d1d72abfe`）**：WI16 直接五族 = mapper 6（3+3）、register-model 105（53+52）、xdoc 2（2+0）、xpt 24（12+12）、amis-page 1054（527+527，classes 已 `out-of-scope-carrier`、carrier 已 `out-of-scope:amis-page`、owner 已 §5.2 目标形）；**「WI16 登记」后缀行 10 行** = action-auth 134（service-runtime WI4）、data-auth 82（同）、dialect 42 / migration 254（db-schema WI1/WI3）、rule 500 / stream 102 / task 319 / xwf 170（engine WI1–WI4）、sql-lib 37（orm WI7，登记唯一 carrier）、record-mappings 9（dsl WI8 convert 往返，登记唯一 carrier）；0「WI6 登记」残留；合计 49 行全量。
> (2) **forward-booking 旗标清单实读**：WI14 15 carriers（dict×1 std-domain-block-scalar、i18n×2 nop-cli-errors multiline-quoted、json-config×5 .json5、yaml-config×4、yml-config×3 cli-rules-exempt 夹具）在 `model_config_corpus_wbtest.mbt` + WI14 计划 Execution 附注；WI15 八族全量旗标（xpl 4+91、xlib 1+87、xgen 7+135 分类、xjs 231 整族文本面、xrun 1+31、xtask 1+2、flux 10+4、prompt 74 整族子集），carrier 文法 `<family>:<relPath>:<class>`，在 `model_template_corpus_wbtest.mbt` + WI15 计划附注。
> (3) **登记面实态**：`docs/registries/` 目录不存在 → 裁定记录面 = 本计划 Decision/Execution 正文（WI14/WI15 先例）；需求单无 §5.3 子节（§5.3 通道 = nop-compat-suite 深审 findings 通道，消费不扩单）。

## Current Baseline

- pin `8d1d72abfe…` inventory（10925 items / 49 families）；处置表 49 行现值（探针 (1) 明细）；两守卫 exit 0 基线；nopDir HEAD `cc59fa9a` 漂移（WI14 Deferred carrier，本计划零接触）。
- 门禁基线：main HEAD（WI15 勾选后）现值 2600/2543/2545/2605；本计划预期零测试计数漂移（裁定 9）。
- 套件镜像 v1.1.0 只读；ISS-0054 边界；登记≠覆盖纪律。

## Goals

- **五族支持子集裁定 + 唯一 carrier 表**（mapper 6 / register-model 105 / xdoc 2 / xpt 24 / amis-page 1054）：逐族外部可观察面口径（WI14/WI15 两分先例）+ 不得冒充兼容声明边界；裁定表落本计划 Decision 正文（OQ1：零数据面）；三方式计数恒等实证；零 diff 证明。
- **amis-page out-of-scope 对账核符**（class/carrier/owner 三字段 vs §5.2；不重写——已登记态核符）；五族聚合 1187 items 恒等；勘误锚（mapper 36→6、合计 1221→1187，lesson 18 口径）。
- **forward-booking 旗标全量裁决 0 未决**（核心 exit）：WI14 15 carriers + WI15 八族旗标逐条 adopted / boundary-attribution（归位 owner roadmap）/ successor 分类。
- **49 行 owner 标签对账表**：49/49 vs §5.2；0 空 carrier 违例（按裁定 9 口径核：唯一需 in-field carrier 的行 = amis-page 已满足）、0 重复、0「WI6 登记」残留；10 行「WI16 登记」行的 carrier-roadmap 交付态逐一核实（engine WI1–4 / db WI1,WI3 / service-runtime WI4 / orm WI7 / dsl WI8 均已交付 ✓）；runner 标签核符；跨 roadmap 指针行（nop-reference-acceptance L71）核符。
- 发布要件：门禁十二键全绿零漂移、零代码零数据面、suite/Nop/roadmap 零触碰。

## Non-Goals

- 五族加载兼容声明与 full-load 证据链（§2.4 明文——本 WI 是裁定与对账）。
- 处置表数据面任何写入（失配 → finding 通道另立 carrier）。
- suite 镜像写入；Nop 任何变更；镜像重钉（parity carrier，不重试 check-inventory）。
- 其余 44 族；roadmap 勾选（coordinator 专属）。

## Task Route

- Type: `adjudication`（纯裁定/对账，零代码零数据面）
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` §2.4/§5.2、`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5/§6、`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-reference-acceptance.md`（L71 指针行核符）、需求单 §1/§3（消费）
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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

（verify 键集有意排除 `check-inventory`——裁定 8，WI14 承继声明。）环境前置：nopDir 只读；无 PostgreSQL/端口/秘钥。

## Phase 1 — mapper + register-model 支持子集裁定 + 唯一 carrier

Targets: 本计划（Decision 裁定表）、slug 日志
Skill: `nop-git`

- [ ] Decision: 两族加载口径钉死（无专用加载器 → 外部可观察面 per WI14/WI15 先例；「不得以内部单测冒充兼容声明」边界文字钉死）；逐项裁定表落 Decision 正文（唯一 carrier，0 未裁定）。
- [ ] Proof: 三方式计数恒等（inventory ↔ 处置表行 ↔ 本裁定表）；零 diff 证明（`git status` 零代码零数据面触碰）。

Exit Criteria:

- [ ] mapper 6 / register-model 105 裁定表全落、0 未裁定项。
- [ ] `docs/logs/` 决策项记入。

## Phase 2 — xdoc + xpt 裁定 + amis-page out-of-scope 对账核符

Targets: 本计划、slug 日志
Skill: none

- [ ] Decision: xdoc 2 / xpt 24 逐项裁定表落 Decision 正文。
- [ ] Proof: amis-page 三字段核符（classes `out-of-scope-carrier` / carrier `out-of-scope:amis-page` / owner §5.2 目标形——实测现值即在案，核符非重写）；五族聚合 1187 恒等；勘误锚落正文。

Exit Criteria:

- [ ] xdoc/xpt 裁定全落；amis-page 核符在案；勘误锚在案。
- [ ] `docs/logs/` 按需记入。

## Phase 3 — forward-booking 全量裁决（核心 exit） + 49 行对账表

Targets: 本计划、`nop-compat/runner/`（只读核符）、slug 日志
Skill: none

- [ ] Decision: WI14 15 carriers + WI15 八族旗标逐条裁决（adopted / boundary-attribution / successor 分类），0 未决——**核心 exit criterion**。
- [ ] Proof: 49 行 owner 标签对账表（vs §5.2；0 空 carrier 违例[裁定 9 口径]、0 重复、0 WI6 残留）；10 行「WI16 登记」行 carrier-roadmap 交付态核实（全部已交付 roadmap 引用可达）；runner 标签核符；nop-reference-acceptance L71 指针行核符；两守卫重跑 exit 0。

Exit Criteria:

- [ ] 旗标裁决 0 未决；49/49 对账全落；10 行交付态核实全过。
- [ ] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: slug 日志、本计划
Skill: none

- [ ] Fix: 独立 closure audit dispatch 后逐条消费 findings 复跑验证直至 pass（findings 记 `## Closure Findings`，如有）。
- [ ] Proof: 全树四后端绿零漂移（RAW = 2600/2543/2545/2605 预期逐位）；`age-docs`/`plan-check`/`check-plan-receipt-format`/`check-log-order` exit 0；`check-test-counts.mjs 2600,2543,2545,2605` exit 0；nopDir 漂移条件性收口条款（两守卫重跑 + 重对账记录）。
- [ ] Proof: bug note/lesson 评估结论（含否定）记入收口日志条目。

Exit Criteria:

- [ ] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [ ] 门禁零漂移；裁定/对账证据链完整可复跑。
- [ ] `docs/logs/` 收口条目落位。

## Execution

- Executor: <待派>（cold-start，与计划起草者/评审互异；执行期裁定落 Execution 附注。）

## Independence Record

- Plan author: mwi16-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（全互异；排除全集见裁定 6）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan-1-4cda499e to mwi16-plan-reviewer
  （independent cold-start review @ a494ae0，draft；re-derive 全检）
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan-1-4cda499e
  （独立冷启动评审全检自 repo 证据重推（零依赖 planner/coordinator prose）：12 verify 键全实存 + check-inventory 承继排除 + canonical sections + receipt integrity PASS；§2.4/§5.2 fidelity 逐项核符（五族裁定非加载声明、49 行对账）；pin 8d1d72abfe 处置表实证（五族 6/105/2/24/1054=1187、amis-page 三字段已合 §5.2 目标形、「WI16 登记」行实数 10 逐行全等、0 WI6 残留、forward-booking 旗标两 wbtest 在案、勘误 36→6/1221→1187 与 §2.4 原文核符）；裁定 (1)–(10) 一致（OQ1 零数据面/OQ2 零测试块/OQ3 xjs 整族）；反 slack 与范围诚实通过；两项 deferred 在案。派发简报 15→10 系简报面勘误，计划文本无需修改。VERDICT pass，可翻 active 派发执行。）

## Verification

（各 verify 键 pass 行 + payload converge-then-commit 不动点行。）

## Closure Findings

（findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

（dispatch audit + accepted 回执落此处；roadmap WI16 勾选 = coordinator 专属。）

## Deferred But Adjudicated

### 处置表 carrier 字段数据面登记（如后续需 in-field 机器可读 carrier id）

- Classification: `watch-only residual`（现权威口径：§5.2 owner 标签形 + 本计划 Decision 正文 carrier 注册表；in-field 写入 = 数据面变更守卫级联，非本 WI scope）
- Why Not Blocking Closure: §5.2 目标形已满足（实测 49 行）；唯一 in-field carrier 行（amis-page）已核符。
- Successor Required: `no`（reopening event: 若深审/对账要求 in-field 机器可读 carrier id，另立数据面 carrier）

### check-inventory gate-defect 承继声明

- Classification: `watch-only residual`（WI14 Deferred 立案；镜像 pin `8d1d72abfe` vs nopDir HEAD `cc59fa9a` 换钉 = parity 通道批次 carrier）
- Why Not Blocking Closure: verify 键集显式排除；对账面由两守卫承载。
- Successor Required: `yes`（reopening event: parity 换钉批次）
