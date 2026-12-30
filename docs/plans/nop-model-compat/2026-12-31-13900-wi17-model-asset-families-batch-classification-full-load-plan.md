---
status: active
mission: nop-model-compat
work-item: WI17
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan asset-* 资源族批量归类与全量加载/校验

> 来源: `docs/roadmaps/nop-model-compat-roadmap.md` WI17（全行实读）；Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.5；Deliverable: `asset-*` 资源族兼容证据链；deps: WI1 ✓。
> 切片义务（§2.5 实读）：**单结果面** = asset-* 资源族批量归类与全量加载/校验证据链。13 families：asset-css / asset-csv / asset-graphql / asset-html / asset-java / asset-js / asset-md / asset-other / asset-properties / asset-sql / asset-ts / asset-txt / asset-xlsx；批量归类、保留 `full-load`、逐族全量加载/校验；不支持子集唯一 carrier；未知 family fail-closed；4-phase 骨架（文本/标记六族 → 源码/脚本四族 → html/xlsx/other 三族并闭合 → 独立审核收口）。
> 相关: deps WI1 ✓；结构模板 WI15（12500）；先例 WI14（11800）✓、WI16（13200）✓（对账 + 承继口径）。
> 协调者裁定（2026-12-31，lead）：(1) bare WI17；plan-id `13900`（实核空位：最高 13200，+700）。(2) worktree `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`；日志 slug 后缀形。(3) receipt 语法全套：canonical sections；receipt 区 bare prose；Closure accepted 行禁 `findings=` 字面记号（含反引号形）；单条裸 `- Executor:` 行 + 附注缩进 prose；payload converge-then-commit 不动点、64 字符逐 token 复核、被替换旧 hash inventory 扫描、proof line 必须位于 `## Verification` 节内（WI15 教训）、文件恰一尾换行；base 哈希全长度；折叠声明以 grep 实证；dispatch 行精确文法 `- dispatch review #id to actor`（WI16 教训）。(4) suite 只读、Nop 只读、登记≠覆盖、roadmap WI17 勾选 = coordinator 专属。(5) ISS-0054 零 channel-gap 新行。(6) 审计者排除 = nmod1–nmod5 + model-wi6-* + mwi7/mwi13/mwi14/mwi15/mwi16 各四 actor + 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(7) 零行为变更：仅消费既有加载面，modules/ 只读消费 + additive wbtest。(8) 门禁基线 = 2600/2543/2545/2605；本计划预期 additive 漂移（十三族语料守卫），按实数对账。(9) check-inventory 不入 verify 键集（WI14 gate-defect 第三次承继；parity 换钉 carrier）。(10) pin `8d1d72abfe` 权威；nopDir HEAD `cc59fa9a` 漂移 = WI14 Deferred parity carrier（条件性收口条款）。(11) **WI16 已收口（670/670 零未决）→ 本计划不支持项 = WI17 自有 NEW adjudications**：唯一 carrier 落 Decision 正文，零数据面（OQ1 同 WI16 口径），**不使用 forward-booking 形**（无出口可预订）。(12) OQ1–OQ5 执行期定案（OQ2 csv 面归属；OQ3 asset-other 633 逐件 vs 批裁形态——倾向逐件表守唯一 carrier 审计面；OQ4 xlsx 145 workbook 面形态 vs 抽样+sha256 全量守卫；OQ5 parity 换钉竞态条件性收口；OQ6 runner moon.pkg additive 依赖定案）。
> 规划探针（2026-12-31，实探在案，只读）：
> (1) **§2.5 旧计数勘误锚（lesson 18 口径）**：§2.5 原文 1450 items（asset-other 648、asset-txt 28）为旧值；**pin `8d1d72abfe` 现值 = 13 families / 1427 items = src 726 + build 701**（asset-other 633、asset-txt 20 权威现值）。逐族现值：css 4（2+2）、csv 10（5+5）、graphql 6（3+3）、html 12（6+6）、java 394（200+194）、js 97（50+47）、md 74（37+37）、other 633（322+311）、properties 2（1+1）、sql 16（8+8）、ts 14（7+7）、txt 20（10+10）、xlsx 145（75+70）。勘误锚落本计划正文，叙述面不回改。
> (2) **处置表 asset-* 行现值**：13 行 classes 全 `full-load`、owner 全 `nop-model-compat WI17（asset-* 组）`、carrier 全空（裁定 11/WI16 口径合规现值）；本计划零数据面。
> (3) **MoonBit 加载面两分实探**：真实加载器 = asset-graphql → `modules/nop-graphql-schema`（lexer/parser/printer/ast + roundtrip 面）；asset-md → `modules/nop-markdown-ext/src/markdown`；asset-xlsx → `modules/nop-excel/src/excel`（workbook 读取面）。暂判观察面（OQ2 逐族复探钉死）= css/java/js/ts/sql/txt/properties/csv（modules/ 全树无 sql lexer/properties parser 实证；csv 候选面 nop-serialization/record 与 nop-duckdb/tabular 执行期定案）。
> (4) **WI16 对账承继**：WI16 已收口（accepted e5b20f47，pass 零 findings）；asset-* 十三行在其 49/49 对账表逐字符全等；WI13 需求单 grep `asset` = 0 行（诚实消费）。

## Current Baseline

- pin `8d1d72abfe…` inventory（10925 items / 49 families）十三族实测 1427 items（src 726 + build 701）如探针 (1)；镜像仍钉 `8d1d72abfe`，nopDir HEAD `cc59fa9a`（parity carrier，裁定 10）。
- 处置表 49 行 @ pin（asset-* 13 行如探针 (2)）；两守卫 exit 0 基线。
- 证据承载先例：WI15 corpus harness（生成器 verbatim/sha256 嵌入 + `EXPECTED_*` 三方恒等守卫 + 四类负例 + ghost bidirectional）。
- MoonBit 加载面：graphql/md/xlsx 真实加载器在树；其余观察面暂判（OQ2）；WI16 closed 无 forward-booking 出口（裁定 11）。
- 套件镜像 v1.1.0 只读；WI13 GAP 零行指向。
- 门禁基线：2600/2543/2545/2605；additive 漂移按实数对账。
- ISS-0054 零 channel-gap 新行。

## Goals

- **十三族 1427 items 全量逐文件加载/校验证据链**：graphql/md/xlsx 真实加载器逐文件向量 + `EXPECTED_*` fail-closed 守卫；观察面族 WI15 先例 + 守卫 + 四类负例；构建副本 count-only carrier；**不落求值/执行语义**（编译/执行/查询执行 OUT 文字钉死；xlsx 只读）。
- **asset-other 633 catch-all 批量归类**：逐件归类裁定（OQ3 形态），唯一 carrier 或子集 carrier，0 未裁定项；未知 family fail-closed 负例覆盖十三族通道。
- **不支持子集唯一 carrier（WI17 自有 NEW adjudications，裁定 11）**：0 未裁定项，carrier 落 Decision 正文。
- **§2.5 旧计数勘误锚**（1450→1427、other 648→633、txt 28→20）落正文。
- **登记边界 fail-loud**：suite 零字节；零 case 事实如实登记；WI13 GAP 不伪称关闭。
- 发布要件：四后端全绿不回退、全树门禁不回退、README/mbti 更新、Nop 侧与 suite 零触碰。

## Non-Goals

- css/js/ts/java 编译/执行语义；sql 执行语义；graphql 查询执行语义（exec 面归既有承载）；xlsx 写入/生成语义。
- suite 镜像任何写入。
- Nop 参考实现任何代码变更；Nop 侧全程只读。
- 处置表数据面任何写入（零字节改动裁定 11）。
- 镜像重钉/换钉（parity carrier；不重试 check-inventory）。
- 其余 36 族；roadmap 勾选（coordinator 专属）。

## Task Route

- Type: `implementation`（十三族批量归类 + 全量加载/校验证据 harness，纯 additive）
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` §2.5、`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5、`docs/architecture/nop-compat-suite.md`、需求单 §1/§3（消费）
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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

（verify 键集有意排除 `check-inventory`——裁定 9。）环境前置：nopDir 只读；无 PostgreSQL/端口/秘钥。

## Phase 1 — 文本/标记六族（css + csv + graphql + properties + txt + md）

Targets: `nop-compat/runner/`、`nop-compat/tools/`、`modules/nop-graphql-schema`、`modules/nop-markdown-ext`（只读消费）、本计划
Skill: `nop-git`

- [ ] Decision: 六族口径钉死（graphql/md 真实加载器 additive wbtest 消费；css/csv/properties/txt OQ2 定案；求值/渲染 OUT 钉死）；src/build 常量钉定。
- [ ] Add: 六族逐文件向量（sha256 钉定）+ `EXPECTED_*` fail-closed 守卫。
- [ ] Proof: 六族全量绿 + 负例红路（四类各 ≥1）；门禁四键 exit 0。

Exit Criteria:

- [ ] 六族全量证据落地，三方计数恒等，负例红。
- [ ] `docs/logs/` 决策项记入。

## Phase 2 — 源码/脚本四族（java + js + ts + sql）

Targets: `nop-compat/runner/`、本计划
Skill: none

- [ ] Decision: 四族观察面口径钉死（无专用加载器复探 + 良构文本面 + 形状锚冻结；编译/执行 OUT 钉死）。
- [ ] Add: java 394 / js 97 / ts 14 / sql 16 逐文件向量 + `EXPECTED_*` 守卫（构建副本 count-only）。
- [ ] Proof: 四族全量绿 + 四类负例；OUT 边界与处置表行附注逐行一致；门禁四键 exit 0。

Exit Criteria:

- [ ] 四族全量证据落地，计数恒等，边界钉死未回吞。
- [ ] `docs/logs/` 按需记入。

## Phase 3 — html + xlsx + other 三族 + 十三族闭合

Targets: `nop-compat/runner/`、`nop-compat/tools/`、`modules/nop-excel`（只读消费）、本计划
Skill: none

- [ ] Decision: html 12 观察面 + xlsx 145 workbook 真实加载面（OQ4 定案）+ asset-other 633 批量归类表（OQ3）钉死；十三族不可加载/不支持项逐项裁定——唯一 carrier 落 Decision 正文（裁定 11），0 未裁定项。
- [ ] Add: html/xlsx/other 向量 + `EXPECTED_*` 守卫；未知 family fail-closed 负例覆盖十三族通道。
- [ ] Proof: 十三族 owner 标签与处置表逐行一致；聚合 1427 = 726+701 守卫 fail-closed 实测（篡改任一族即红）；两守卫 + `model_inventory_check()` exit 0。

Exit Criteria:

- [ ] 十三族闭合：0 未裁定项、唯一 carrier 落位、负例红、owner 标签逐行对账通过。
- [ ] 零 case 事实登记缺口分类项落位。
- [ ] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: slug 日志、本计划
Skill: none

- [ ] Fix: 独立 closure audit dispatch 后逐条消费 findings 复跑验证直至 pass（findings 记 `## Closure Findings`，如有）。
- [ ] Proof: 全树四后端绿不回退（RAW；additive 新基线实数）；`age-docs`/`plan-check`/`check-plan-receipt-format`/`check-log-order` exit 0；`check-test-counts.mjs <新基线>` exit 0；nopDir 漂移条件性收口（OQ5）。
- [ ] Proof: bug note/lesson 评估结论（含否定）记入收口日志条目。

Exit Criteria:

- [ ] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [ ] 全树门禁不回退；十三族证据链完整可复跑。
- [ ] `docs/logs/` 收口条目落位。

## Execution

- Executor: <待派>
  （cold-start，与计划起草者/评审互异；执行期裁定与证据附注落此。）

## Independence Record

- Plan author: mwi17-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（全互异；排除全集见裁定 6）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan-1-a8f31d62 to mwi17-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan-1-a8f31d62
  （独立冷启动评审全检自 repo 证据重推：12 verify 键全实存、check-inventory 第三次承继口径一致、目录实参/尾换行/proof 节归属/dispatch 文法四教训核符；§2.5 四相骨架逐族逐相全等、旧值 1450/648/28 在案勘误锚正当；inventory 自数十三族逐格全等 1427=726+701（reconcile 权威 isBuildCopy 规则重算）；处置表 13 行全等；两守卫本机实跑 exit 0（nopDir HEAD cc59fa9a 漂移、src 零漂移）；真实加载器三处在树；sql lexer/properties parser 全树无实证；WI13 GAP 零行；WI16 Closure 670/670 在案。裁定 (1)–(12) 一致（裁定 11 与 WI16 deferred reopening 不触发自洽）。反 slack 与范围诚实全过。两处非阻塞观察供 executor：(O-1) 裁定 12 标签 OQ1–OQ5 vs 清单含 OQ6——按 OQ6 实项执行；(O-2) 「第三次承继」计数依 WI14 立案原点口径。计划文本零修改。pass。）

## Verification

（执行期回执落此；十二键全跑；proof line 位于本节内；check-inventory 显式排除不跑不伪造。）

## Closure Findings

（如有，逐条 bare prose；禁 `findings=` 记号。）

## Closure

（audit dispatch + accepted 回执落此。）

## Deferred But Adjudicated

### 模型面 dsl case 缺口（十三族 dsl surface 零 case；WI13 GAP 零行指向）

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: suite 镜像只读；增补唯一通道 = WI8 深审 findings §5.3 + parity Nop 侧通道；runner 内全量 harness 兑现证据。
- Successor Required: `yes`（非本计划 successor plan）

### §2.5 旧计数勘误锚（1450→1427、asset-other 648→633、asset-txt 28→20）

- Classification: `watch-only residual`（勘误锚落本计划正文；权威面 = inventory 镜像 pin 现值；叙述面不回改——lesson 18）
- Why Not Blocking Closure: 处置表/守卫按 pin 现值已闭合。
- Successor Required: `no`

### check-inventory gate-defect 承继声明（第三次承继；不重入、不重钉）

- Classification: `watch-only residual`（WI14 Deferred 立案；镜像 pin `8d1d72abfe` vs nopDir HEAD `cc59fa9a` 换钉 = parity 通道批次 carrier）
- Why Not Blocking Closure: verify 键集显式排除（裁定 9）；十三族证据面由两守卫独立承载。
- Successor Required: `yes`（reopening event: parity 通道 cc59fa9a 换钉批次）
