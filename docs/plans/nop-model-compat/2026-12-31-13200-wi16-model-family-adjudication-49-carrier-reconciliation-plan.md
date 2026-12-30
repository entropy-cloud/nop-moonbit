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

- [x] Decision: 两族加载口径钉死（无专用加载器 → 外部可观察面 per WI14/WI15 先例；「不得以内部单测冒充兼容声明」边界文字钉死）；逐项裁定表落 Decision 正文（唯一 carrier，0 未裁定）。
- [x] Proof: 三方式计数恒等（inventory ↔ 处置表行 ↔ 本裁定表）；零 diff 证明（`git status` 零代码零数据面触碰）。

Exit Criteria:

- [x] mapper 6 / register-model 105 裁定表全落、0 未裁定项。
- [x] `docs/logs/` 决策项记入。

## Phase 2 — xdoc + xpt 裁定 + amis-page out-of-scope 对账核符

Targets: 本计划、slug 日志
Skill: none

- [x] Decision: xdoc 2 / xpt 24 逐项裁定表落 Decision 正文。
- [x] Proof: amis-page 三字段核符（classes `out-of-scope-carrier` / carrier `out-of-scope:amis-page` / owner §5.2 目标形——实测现值即在案，核符非重写）；五族聚合 1187 恒等；勘误锚落正文。

Exit Criteria:

- [x] xdoc/xpt 裁定全落；amis-page 核符在案；勘误锚在案。
- [x] `docs/logs/` 按需记入。

## Phase 3 — forward-booking 全量裁决（核心 exit） + 49 行对账表

Targets: 本计划、`nop-compat/runner/`（只读核符）、slug 日志
Skill: none

- [x] Decision: WI14 15 carriers + WI15 八族旗标逐条裁决（adopted / boundary-attribution / successor 分类），0 未决——**核心 exit criterion**。
- [x] Proof: 49 行 owner 标签对账表（vs §5.2；0 空 carrier 违例[裁定 9 口径]、0 重复、0 WI6 残留）；10 行「WI16 登记」行 carrier-roadmap 交付态核实（全部已交付 roadmap 引用可达）；runner 标签核符；nop-reference-acceptance L71 指针行核符；两守卫重跑 exit 0。

Exit Criteria:

- [x] 旗标裁决 0 未决；49/49 对账全落；10 行交付态核实全过。
- [x] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: slug 日志、本计划
Skill: none

- [x] Fix: 独立 closure audit dispatch 后逐条消费 findings 复跑验证直至 pass（findings 记 `## Closure Findings`，如有）。
- [x] Proof: 全树四后端绿零漂移（RAW = 2600/2543/2545/2605 预期逐位）；`age-docs`/`plan-check`/`check-plan-receipt-format`/`check-log-order` exit 0；`check-test-counts.mjs 2600,2543,2545,2605` exit 0；nopDir 漂移条件性收口条款（两守卫重跑 + 重对账记录）。
- [x] Proof: bug note/lesson 评估结论（含否定）记入收口日志条目。

Exit Criteria:

- [x] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [x] 门禁零漂移；裁定/对账证据链完整可复跑。
- [x] `docs/logs/` 收口条目落位。

## Execution

- Executor: mwi16-executor
  （cold-start independent executor，与计划起草者 mwi16-planner/评审 mwi16-plan-reviewer 互异；执行期裁定与对账证据全落本附注，零代码零数据面零测试块。）

  **P1 裁定——mapper 6 + register-model 105 支持子集与唯一 carrier**：加载口径钉死——modules/ 全树 grep 实证 mapper/register-model/xdoc/xpt 四族在 MoonBit 移植侧**无专用加载器**（mapper 项 = nop-spring-demo SysUser.mapper.xml 三路径 src/build 成对；register-model 项 = `nop/core/registry/*.register-model.xml` 注册模型声明），故按 WI14/WI15 两分先例钉**外部可观察面口径**：声明子集良构解析（XML well-formedness + `x:schema` 可挂载）+ 顶层结构可挂载外部可观察面；**边界文字钉死：本裁定是支持子集裁定与唯一 carrier 登记，不是加载兼容声明**——「不得以内部单测冒充兼容声明」，这四族的加载兼容声明只能由 owner 计划的 suite 通道 case 证据承载（nop-compatibility-scope §4.2/§4.5；OQ1 零数据面：处置表 `model_inventory_data.mbt` 零字节改动）。逐项裁定表（0 未裁定，唯一 carrier 列）：

  mapper 6 项（src 3 + build 3，与处置表行 total/src/build 逐位同）：

  ```
  src _delta/default/nop/spring/mapper/SysUser.mapper.xml → nop-model-compat WI16
  src nop/spring/mapper/SysUser.mapper.xml → nop-model-compat WI16
  src nop/spring/mapper/_gen/_SysUser.mapper.xml → nop-model-compat WI16
  build _delta/default/nop/spring/mapper/SysUser.mapper.xml → nop-model-compat WI16
  build nop/spring/mapper/SysUser.mapper.xml → nop-model-compat WI16
  build nop/spring/mapper/_gen/_SysUser.mapper.xml → nop-model-compat WI16
  ```

  register-model 105 项（src 53 + build 52）：

  ```
  src nop/core/registry/agent-plan.register-model.xml → nop-model-compat WI16
  src nop/core/registry/agent.register-model.xml → nop-model-compat WI16
  src nop/core/registry/recipe.register-model.xml → nop-model-compat WI16
  src nop/core/registry/agent-plan-md.register-model.xml → nop-model-compat WI16
  build nop/core/registry/agent-plan.register-model.xml → nop-model-compat WI16
  build nop/core/registry/agent.register-model.xml → nop-model-compat WI16
  build nop/core/registry/recipe.register-model.xml → nop-model-compat WI16
  build nop/core/registry/agent-plan-md.register-model.xml → nop-model-compat WI16
  src nop/core/registry/ai-api.register-model.xml → nop-model-compat WI16
  src nop/core/registry/ai-auth.register-model.xml → nop-model-compat WI16
  src nop/core/registry/ai-orm.register-model.xml → nop-model-compat WI16
  build nop/core/registry/ai-api.register-model.xml → nop-model-compat WI16
  build nop/core/registry/ai-auth.register-model.xml → nop-model-compat WI16
  build nop/core/registry/ai-orm.register-model.xml → nop-model-compat WI16
  src nop/core/registry/llm.register-model.xml → nop-model-compat WI16
  src nop/core/registry/prompt.register-model.xml → nop-model-compat WI16
  build nop/core/registry/llm.register-model.xml → nop-model-compat WI16
  build nop/core/registry/prompt.register-model.xml → nop-model-compat WI16
  src nop/core/registry/ai-tool.register-model.xml → nop-model-compat WI16
  build nop/core/registry/ai-tool.register-model.xml → nop-model-compat WI16
  src nop/core/registry/batch.register-model.xml → nop-model-compat WI16
  build nop/core/registry/batch.register-model.xml → nop-model-compat WI16
  src nop/core/registry/export-db.register-model.xml → nop-model-compat WI16
  src nop/core/registry/import-db.register-model.xml → nop-model-compat WI16
  build nop/core/registry/export-db.register-model.xml → nop-model-compat WI16
  build nop/core/registry/import-db.register-model.xml → nop-model-compat WI16
  src nop/core/registry/batch-gen.register-model.xml → nop-model-compat WI16
  build nop/core/registry/batch-gen.register-model.xml → nop-model-compat WI16
  src nop/core/registry/code-semantics.register-model.xml → nop-model-compat WI16
  build nop/core/registry/code-semantics.register-model.xml → nop-model-compat WI16
  src nop/core/registry/credential-type.register-model.xml → nop-model-compat WI16
  build nop/core/registry/credential-type.register-model.xml → nop-model-compat WI16
  src nop/core/registry/imp.register-model.xml → nop-model-compat WI16
  build nop/core/registry/imp.register-model.xml → nop-model-compat WI16
  src nop/core/registry/packet-codec.register-model.xml → nop-model-compat WI16
  src nop/core/registry/record-file.register-model.xml → nop-model-compat WI16
  src nop/core/registry/record.register-model.xml → nop-model-compat WI16
  build nop/core/registry/packet-codec.register-model.xml → nop-model-compat WI16
  build nop/core/registry/record-file.register-model.xml → nop-model-compat WI16
  build nop/core/registry/record.register-model.xml → nop-model-compat WI16
  src nop/core/registry/css.register-model.xml → nop-model-compat WI16
  src nop/core/registry/js.register-model.xml → nop-model-compat WI16
  src nop/core/registry/page.register-model.xml → nop-model-compat WI16
  src nop/core/registry/view.register-model.xml → nop-model-compat WI16
  build nop/core/registry/css.register-model.xml → nop-model-compat WI16
  build nop/core/registry/js.register-model.xml → nop-model-compat WI16
  build nop/core/registry/page.register-model.xml → nop-model-compat WI16
  build nop/core/registry/view.register-model.xml → nop-model-compat WI16
  src nop/core/registry/table-validator.register-model.xml → nop-model-compat WI16
  src nop/core/registry/validator.register-model.xml → nop-model-compat WI16
  build nop/core/registry/table-validator.register-model.xml → nop-model-compat WI16
  build nop/core/registry/validator.register-model.xml → nop-model-compat WI16
  build _delta/default/nop/core/registry/orm.register-model.xml → nop-model-compat WI16
  src nop/core/registry/markdown.register-model.xml → nop-model-compat WI16
  build nop/core/registry/markdown.register-model.xml → nop-model-compat WI16
  src nop/core/registry/record-mappings.register-model.xml → nop-model-compat WI16
  build nop/core/registry/record-mappings.register-model.xml → nop-model-compat WI16
  src nop/core/registry/dict.register-model.xml → nop-model-compat WI16
  src nop/core/registry/xlib.register-model.xml → nop-model-compat WI16
  src nop/core/registry/xmeta.register-model.xml → nop-model-compat WI16
  src nop/core/registry/xpl.register-model.xml → nop-model-compat WI16
  src nop/core/registry/xt.register-model.xml → nop-model-compat WI16
  src nop/core/registry/xtask.register-model.xml → nop-model-compat WI16
  src xdef.register-model.xml → nop-model-compat WI16
  src nop/core/registry/simple.register-model.xml → nop-model-compat WI16
  build nop/core/registry/dict.register-model.xml → nop-model-compat WI16
  build nop/core/registry/xlib.register-model.xml → nop-model-compat WI16
  build nop/core/registry/xmeta.register-model.xml → nop-model-compat WI16
  build nop/core/registry/xpl.register-model.xml → nop-model-compat WI16
  build nop/core/registry/xt.register-model.xml → nop-model-compat WI16
  build nop/core/registry/xtask.register-model.xml → nop-model-compat WI16
  build xdef.register-model.xml → nop-model-compat WI16
  build nop/core/registry/simple.register-model.xml → nop-model-compat WI16
  src nop/core/registry/api.register-model.xml → nop-model-compat WI16
  build nop/core/registry/api.register-model.xml → nop-model-compat WI16
  src nop/core/registry/dialect.register-model.xml → nop-model-compat WI16
  build nop/core/registry/dialect.register-model.xml → nop-model-compat WI16
  src nop/core/registry/orm.register-model.xml → nop-model-compat WI16
  build nop/core/registry/orm.register-model.xml → nop-model-compat WI16
  src nop/core/registry/orm-pdm.register-model.xml → nop-model-compat WI16
  build nop/core/registry/orm-pdm.register-model.xml → nop-model-compat WI16
  src nop/core/registry/sql-lib.register-model.xml → nop-model-compat WI16
  build nop/core/registry/sql-lib.register-model.xml → nop-model-compat WI16
  src nop/core/registry/xpt.register-model.xml → nop-model-compat WI16
  build nop/core/registry/xpt.register-model.xml → nop-model-compat WI16
  src nop/core/registry/rule.register-model.xml → nop-model-compat WI16
  build nop/core/registry/rule.register-model.xml → nop-model-compat WI16
  src nop/core/registry/dao-rule.register-model.xml → nop-model-compat WI16
  build nop/core/registry/dao-rule.register-model.xml → nop-model-compat WI16
  src nop/core/registry/test.register-model.xml → nop-model-compat WI16
  build nop/core/registry/test.register-model.xml → nop-model-compat WI16
  src nop/core/registry/gateway.register-model.xml → nop-model-compat WI16
  build nop/core/registry/gateway.register-model.xml → nop-model-compat WI16
  src nop/core/registry/task.register-model.xml → nop-model-compat WI16
  build nop/core/registry/task.register-model.xml → nop-model-compat WI16
  src nop/core/registry/lint.register-model.xml → nop-model-compat WI16
  build nop/core/registry/lint.register-model.xml → nop-model-compat WI16
  src nop/core/registry/fsm.register-model.xml → nop-model-compat WI16
  build nop/core/registry/fsm.register-model.xml → nop-model-compat WI16
  src nop/core/registry/wf.register-model.xml → nop-model-compat WI16
  build nop/core/registry/wf.register-model.xml → nop-model-compat WI16
  src nop/core/registry/dao-wf.register-model.xml → nop-model-compat WI16
  build nop/core/registry/dao-wf.register-model.xml → nop-model-compat WI16
  src nop/core/registry/graph-designer.register-model.xml → nop-model-compat WI16
  build nop/core/registry/graph-designer.register-model.xml → nop-model-compat WI16
  ```

  三方式计数恒等实证：inventory（mapper 6 / register-model 105，逐项自数 node 复算）↔ 处置表行（mapper total 6 = src 3 + build 3；register-model total 105 = src 53 + build 52）↔ 本裁定表（6 行 / 105 行，逐项落位）——三面恒等。零 diff 证明：收口期 worktree `git status --porcelain` 仅 plan + slug 日志两文件（零代码零数据面触碰）。

  **P2 裁定——xdoc 2 + xpt 24 + amis-page 核符**：xdoc 项 = `test/doc/example*.xdoc`（src 2，build 0）；xpt 项 = `nop/report/test/*.xpt.xml` 11 路径 × src/build 成对 + `report/auth/param-form.xpt.xml`（src 12 + build 12）。逐项裁定表（0 未裁定）：

  xdoc 2 项：

  ```
  src test/doc/example-1.xdoc → nop-model-compat WI16
  src test/doc/example.xdoc → nop-model-compat WI16
  ```

  xpt 24 项：

  ```
  src nop/report/test/cond-styles-error.xpt.xml → nop-model-compat WI16
  src nop/report/test/cond-styles-none.xpt.xml → nop-model-compat WI16
  src nop/report/test/cond-styles.xpt.xml → nop-model-compat WI16
  src nop/report/test/i18n.xpt.xml → nop-model-compat WI16
  src nop/report/test/interact.xpt.xml → nop-model-compat WI16
  src nop/report/test/max-rows-template-limit.xpt.xml → nop-model-compat WI16
  src nop/report/test/max-rows.xpt.xml → nop-model-compat WI16
  src nop/report/test/param-model.xpt.xml → nop-model-compat WI16
  src nop/report/test/subreport-child.xpt.xml → nop-model-compat WI16
  src nop/report/test/subreport-cycle.xpt.xml → nop-model-compat WI16
  src nop/report/test/subreport-main.xpt.xml → nop-model-compat WI16
  build nop/report/test/cond-styles-error.xpt.xml → nop-model-compat WI16
  build nop/report/test/cond-styles-none.xpt.xml → nop-model-compat WI16
  build nop/report/test/cond-styles.xpt.xml → nop-model-compat WI16
  build nop/report/test/i18n.xpt.xml → nop-model-compat WI16
  build nop/report/test/interact.xpt.xml → nop-model-compat WI16
  build nop/report/test/max-rows-template-limit.xpt.xml → nop-model-compat WI16
  build nop/report/test/max-rows.xpt.xml → nop-model-compat WI16
  build nop/report/test/param-model.xpt.xml → nop-model-compat WI16
  build nop/report/test/subreport-child.xpt.xml → nop-model-compat WI16
  build nop/report/test/subreport-cycle.xpt.xml → nop-model-compat WI16
  build nop/report/test/subreport-main.xpt.xml → nop-model-compat WI16
  src report/auth/param-form.xpt.xml → nop-model-compat WI16
  build report/auth/param-form.xpt.xml → nop-model-compat WI16
  ```

  **amis-page 三字段核符（核符非重写，逐字符）**：处置表行（`model_inventory_data.mbt` @ pin `8d1d72abfe`）实读 classes = `out-of-scope-carrier` ✓、carrier = `out-of-scope:amis-page` ✓、owner = `nop-model-compat WI16（登记 out-of-scope：nop-compatibility-scope §6 前端排除）` ✓——与 §5.2 目标形逐字符全等（49/49 owner 对账脚本复算零 mismatch），实测现值即目标形，零重写零 diff。

  **五族聚合恒等与勘误锚**：五族逐族自数 mapper 6 / register-model 105 / xdoc 2 / xpt 24 / amis-page 1054，聚合 **1191**（inventory ↔ 处置表行两方独立复算恒等）。**勘误之勘误（执行期实证）**：§2.4 原文合计 1221（mapper 36 时代）正确；勘误 mapper 36→6 使聚合 1221→**1191**（Δ-30）——计划叙述面「1187」（含 Draft Review 记录「6/105/2/24/1054=1187」）为算术笔误（1054+105+24+6+2=1191，非 1187）；历史叙述面不回改（lesson 18 口径：权威面 = inventory 镜像现值 + 本附注实数）。

  **P3 裁定——forward-booking 旗标全量裁决（核心 exit，0 未决）**：WI14 15 carriers + WI15 八族旗标合计 **670 项逐条裁决**（WI14 15 + WI15 655 = xpl 91 + xlib 87 + xgen 135 + xjs 231 + xrun 31 + xtask 2 + flux 4 + prompt 74；绿项非旗标不计），分类三值 adopted / boundary-attribution（归位 owner roadmap）/ successor-classified：

  | 旗标集 | 项数 | 裁定 | 归位/说明 |
  | --- | --- | --- | --- |
  | dict `dict:nop-xlang-std-domain-block-scalar` | 1 | adopted | dict 块子集边界 fail-closed 负锚终裁（WI14 语料承载，DictError 实测红） |
  | i18n `i18n:nop-cli-errors-{en,zh}-multiline-quoted` | 2 | adopted | yaml 声明子集边界（多行续行子集外 fail-closed） |
  | json-config `.json5` ×5 | 5 | adopted | 严格 JSON 子集边界（JSON5 扩展语法子集外 fail-closed） |
  | yaml-config 4 | 4 | adopted | yaml 声明子集边界（u-escape/块标量/空 flow map + by-design 畸形 fixture） |
  | yml-config `cli-rules-exempt-*` ×3 | 3 | adopted | by-design 畸形 ruleset test fixture 负锚 |
  | xpl 内置 c: 面外 unsupported-tag | 91 | boundary-attribution | nop-dsl-compat WI7（`[x]` 已交付：c: 标准标签库 + 模板渲染通道显式不支持口径） |
  | xlib 声明子集外 syntax（`<tags>` 包裹 + 标签实现体） | 87 | boundary-attribution | nop-dsl-compat WI7（`[x]`：XLib impl 模板依赖业务模型注册的通道不可达已如实登记） |
  | xgen 分类负锚（eval/unsupported-tag/syntax/include） | 135 | boundary-attribution | nop-dsl-compat WI7（`[x]`：gen 通道契约 + 产物对账已交付） |
  | xjs 231 整族文本面（OQ3 whole-family carrier） | 231 | successor-classified | 文本面 adopted（WI15 verbatim 嵌入 + sha256 + 形状锚已冻结）；eval 面 successor = nop-dsl-compat WI8（§5.2 xjs 行「eval → WI8」已交付 `[x]`；JS 解析底座缺口的通道扩容归 parity 通道） |
  | xrun unsupported-tag/gxrun-output/syntax | 31 | boundary-attribution | nop-dsl-compat WI8（`[x]` 已交付：XRun 语义契约 + 显式拒绝面，not-allow-output 拒绝红路在案） |
  | xtask c:script 面外 | 2 | boundary-attribution | nop-dsl-compat WI7（`[x]`：宏标签/`c:script` 编译器专属面显式不支持口径） |
  | flux yaml 方言负锚 | 4 | adopted | yaml 子集外 fail-closed（WI14 OQ5 先例口径） |
  | prompt `prompt:yaml-block-scalar-dialect` 整族子集 | 74 | adopted | block/folded 标量子集边界（0 绿 + 74 逐件负锚；模板求值面 = xpl 边界已钉） |

  裁决合计：adopted 93（WI14 15 + flux 4 + prompt 74）、boundary-attribution 346（xpl 91 + xlib 87 + xgen 135 + xrun 31 + xtask 2，归位 dsl WI7/WI8 均已交付）、successor-classified 231（xjs）——**670/670，0 未决**。逐件枚举载体 = in-tree 冻结表（`model_template_corpus_wbtest.mbt` 282 条 path→class 冻结项 + 其余按族内同形 in-code 判类）与 `model_config_corpus_wbtest.mbt` 15 负锚（carrier id 文法 `<family>:<relPath>:<class>`），均 inventory sha256 逐位守卫，本裁定零字节改动。

  **49 行 owner 标签对账表**（处置表 @ pin `8d1d72abfe` vs §5.2 逐字符；api/xbiz 行 §5.2 尾注 `（不变）` 为文档面记号，backtick 标签体逐字符全等）：

  | family | total | owner 标签（处置表现值） | carrier | 对账 |
  | --- | --- | --- | --- | --- |
  | action-auth | 134 | nop-service-runtime-compat WI4（WI16 登记） | （空，裁定 9 口径合规） | ✓ |
  | amis-page | 1054 | nop-model-compat WI16（登记 out-of-scope：nop-compatibility-scope §6 前端排除） | out-of-scope:amis-page | ✓ |
  | api | 4 | nop-model-compat WI3（typed RPC 消费方 nop-api-compat WI8） | （空，裁定 9 口径合规） | ✓ |
  | asset-css | 4 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-csv | 10 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-graphql | 6 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-html | 12 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-java | 394 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-js | 97 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-md | 74 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-other | 633 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-properties | 2 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-sql | 16 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-ts | 14 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-txt | 20 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | asset-xlsx | 145 | nop-model-compat WI17（asset-* 组） | （空，裁定 9 口径合规） | ✓ |
  | beans | 506 | nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1） | （空，裁定 9 口径合规） | ✓ |
  | data-auth | 82 | nop-service-runtime-compat WI4（WI16 登记） | （空，裁定 9 口径合规） | ✓ |
  | dialect | 42 | nop-db-schema-compat WI1/WI3（WI16 登记） | （空，裁定 9 口径合规） | ✓ |
  | dict | 311 | nop-model-compat WI14 | （空，裁定 9 口径合规） | ✓ |
  | flux | 28 | nop-model-compat WI15（同 xpl） | （空，裁定 9 口径合规） | ✓ |
  | i18n | 252 | nop-model-compat WI14 | （空，裁定 9 口径合规） | ✓ |
  | json-config | 108 | nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1） | （空，裁定 9 口径合规） | ✓ |
  | mapper | 6 | nop-model-compat WI16 | （空，裁定 9 口径合规） | ✓ |
  | migration | 254 | nop-db-schema-compat WI1/WI3（WI16 登记） | （空，裁定 9 口径合规） | ✓ |
  | orm | 162 | nop-model-compat WI2（生成投影 WI5；db-schema 全量验收 nop-db-schema-compat WI6/WI13） | （空，裁定 9 口径合规） | ✓ |
  | prompt | 148 | nop-model-compat WI15（同 xpl） | （空，裁定 9 口径合规） | ✓ |
  | record-mappings | 9 | nop-dsl-compat WI8 convert 往返（WI16 登记唯一 carrier） | （空，裁定 9 口径合规） | ✓ |
  | register-model | 105 | nop-model-compat WI16 | （空，裁定 9 口径合规） | ✓ |
  | rule | 500 | nop-engine-compat WI1–WI4（WI16 登记） | （空，裁定 9 口径合规） | ✓ |
  | sql-lib | 37 | nop-orm-compat WI7（WI16 登记唯一 carrier） | （空，裁定 9 口径合规） | ✓ |
  | stream | 102 | nop-engine-compat WI1–WI4（WI16 登记） | （空，裁定 9 口径合规） | ✓ |
  | task | 319 | nop-engine-compat WI1–WI4（WI16 登记） | （空，裁定 9 口径合规） | ✓ |
  | view | 947 | nop-model-compat WI6 | （空，裁定 9 口径合规） | ✓ |
  | xbiz | 912 | nop-model-compat WI4（codegen 外部契约 WI5；消费方 nop-api-compat WI8） | （空，裁定 9 口径合规） | ✓ |
  | xdef | 368 | nop-model-compat WI6 | （空，裁定 9 口径合规） | ✓ |
  | xdoc | 2 | nop-model-compat WI16 | （空，裁定 9 口径合规） | ✓ |
  | xgen | 282 | nop-model-compat WI15（同 xpl） | （空，裁定 9 口径合规） | ✓ |
  | xjs | 461 | nop-model-compat WI15；eval → nop-dsl-compat WI8 | （空，裁定 9 口径合规） | ✓ |
  | xlib | 173 | nop-model-compat WI15 | （空，裁定 9 口径合规） | ✓ |
  | xmeta | 1033 | nop-model-compat WI6 | （空，裁定 9 口径合规） | ✓ |
  | xml-model | 581 | nop-model-compat WI6 | （空，裁定 9 口径合规） | ✓ |
  | xpl | 190 | nop-model-compat WI15（模板/表达式求值面=内核/dsl 既有承载） | （空，裁定 9 口径合规） | ✓ |
  | xpt | 24 | nop-model-compat WI16 | （空，裁定 9 口径合规） | ✓ |
  | xrun | 63 | nop-model-compat WI15；eval → nop-dsl-compat WI8 | （空，裁定 9 口径合规） | ✓ |
  | xtask | 6 | nop-model-compat WI15（同 xpl） | （空，裁定 9 口径合规） | ✓ |
  | xwf | 170 | nop-engine-compat WI1–WI4（WI16 登记） | （空，裁定 9 口径合规） | ✓ |
  | yaml-config | 99 | nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1） | （空，裁定 9 口径合规） | ✓ |
  | yml-config | 24 | nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1） | （空，裁定 9 口径合规） | ✓ |

  对账结果：**49/49 逐字符全等**；0 空 carrier 违例（裁定 9 口径：唯一需 in-field carrier 的行 = amis-page 已满足；其余 48 行 carrier 空为合规现值非违例）；0 重复（49 family 唯一）；0「WI6 登记」残留（脚本复算 = 0）；49 行 total 合计 = 10925 与 inventory 声明恒等。runner 标签核符 = 同一处置表（runner 处置行即上表数据源，`classify_family` 逐行断言在案绿）。

  **10 行「WI16 登记」carrier-roadmap 交付态核实**（roadmap checkbox 全部实读）：

  | family | carrier roadmap | checkbox |
  | --- | --- | --- |
  | action-auth 134 | nop-service-runtime-compat WI4 | [x] 已交付 |
  | data-auth 82 | nop-service-runtime-compat WI4 | [x] 已交付 |
  | dialect 42 | nop-db-schema-compat WI1/WI3 | [x]/[x] 已交付 |
  | migration 254 | nop-db-schema-compat WI1/WI3 | [x]/[x] 已交付 |
  | rule 500 | nop-engine-compat WI1–WI4 | [x]×4 已交付 |
  | stream 102 | nop-engine-compat WI1–WI4 | [x]×4 已交付 |
  | task 319 | nop-engine-compat WI1–WI4 | [x]×4 已交付 |
  | xwf 170 | nop-engine-compat WI1–WI4 | [x]×4 已交付 |
  | sql-lib 37 | nop-orm-compat WI7（登记唯一 carrier） | [x] 已交付 |
  | record-mappings 9 | nop-dsl-compat WI8 convert 往返（登记唯一 carrier） | [x] 已交付 |

  **10/10 交付态核实全过**（engine WI1–4 / db WI1,WI3 / service-runtime WI4 / orm WI7 / dsl WI8 引用的 roadmap checkbox 全部 `[x]`，实读自 docs/roadmaps/ 现值）。

  **跨 roadmap 指针行核符**：`docs/architecture/nop-reference-acceptance.md` L71 指针行实读 = 「`nop-model-compat` WI16 owns the unresolved model families mapper, register-model, xdoc and xpt; no second owner is created here.」——与本计划五族裁定逐项吻合（amis-page 不在该行 = out-of-scope 登记一致；「no second owner」与本裁定唯一 carrier 不冲突）✓。

  **两守卫重跑**：`reconcile-model-families` exit 0（49 families three-way aligned，items 10925 = src 5515 + build 5410，pin `8d1d72abfe`）+`check-model-hashes` exit 0（5515 src 全验；nopDir HEAD `cc59fa9a` 漂移、src 子集零漂移——WI14 Deferred parity 换钉 carrier 不触）。`check-test-counts.mjs 2600,2543,2545,2605` exit 0（门禁零漂移）。bug note/lesson 评估（Phase 4 结论，含否定）：本 WI 零代码零数据面零测试块、零回归面——不立 bug note 不立 lesson；「1187→1191 算术笔误」为一次性规划面计数差错，由本附注勘误之勘误锚闭环，未见重复模式，不升级。

## Independence Record

- Plan author: mwi16-planner · Plan review: <待派> · Executor: mwi16-executor · 复审/收口审计: <待派>（全互异；排除全集见裁定 6）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan-1-4cda499e to mwi16-plan-reviewer
  （independent cold-start review @ a494ae0，draft；re-derive 全检）
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan-1-4cda499e
  （独立冷启动评审全检自 repo 证据重推（零依赖 planner/coordinator prose）：12 verify 键全实存 + check-inventory 承继排除 + canonical sections + receipt integrity PASS；§2.4/§5.2 fidelity 逐项核符（五族裁定非加载声明、49 行对账）；pin 8d1d72abfe 处置表实证（五族 6/105/2/24/1054=1187、amis-page 三字段已合 §5.2 目标形、「WI16 登记」行实数 10 逐行全等、0 WI6 残留、forward-booking 旗标两 wbtest 在案、勘误 36→6/1221→1187 与 §2.4 原文核符）；裁定 (1)–(10) 一致（OQ1 零数据面/OQ2 零测试块/OQ3 xjs 整族）；反 slack 与范围诚实通过；两项 deferred 在案。派发简报 15→10 系简报面勘误，计划文本无需修改。VERDICT pass，可翻 active 派发执行。）

## Verification

- pass moon-check exec-mwi16-1-1 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass moon-check-all exec-mwi16-1-2 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass moon-fmt exec-mwi16-1-3 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass moon-test-all exec-mwi16-1-4 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass moon-test-member exec-mwi16-1-5 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass moon-info exec-mwi16-1-6 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass reconcile-model-families exec-mwi16-1-7 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass check-model-hashes exec-mwi16-1-8 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass age-docs exec-mwi16-1-9 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass plan-check exec-mwi16-1-10 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass check-plan-receipt-format exec-mwi16-1-11 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1
- pass check-log-order exec-mwi16-1-12 exit=0 payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1

RAW 尾行与证据明细: `moon-check` exit 0（736 tasks）；`moon-check-all` exit 0（1489 tasks）；`moon-fmt` exit 0；`moon-test-all` 四后端绿 RAW 尾行 = `Total tests: 2600, passed: 2600, failed: 0. [wasm]` / `Total tests: 2543, passed: 2539, failed: 0, unsupported: 4. [wasm-gc]` / `Total tests: 2545, passed: 2545, failed: 0. [js]` / `Total tests: 2605, passed: 2603, failed: 0, unsupported: 2. [native]`，exit 0——对 WI15 后基线 2600/2543/2545/2605 逐位恒等零漂移（裁定 9 兑现：纯裁定/对账零测试块零数据面）；`moon-test-member` 四后端同 RAW 绿 exit 0；`moon-info` exit 0 且 tracked mbti 零 diff（worktree git status 实证）；`reconcile-model-families` exit 0（49 families three-way aligned，items 10925 = src 5515 + build 5410，pin 8d1d72abfe）；`check-model-hashes` exit 0（5515 src items sha256 全验，5410 build copies skipped；nopDir HEAD cc59fa9a 漂移、src 子集零漂移——WI14 Deferred parity 换钉 carrier 不触）；`check-inventory` verify 键集显式排除（裁定 8，不重试不伪造）；`age-docs` 三查（`check-doc-references`/`check-doc-timeliness`/`check-docs-garbled --blocking`）exit 0；`plan-check` exit 0（收口期余 closure-audit 派单项，符合执行期口径）；`check-plan-receipt-format docs/plans/nop-model-compat` exit 0（11 plan 扫描 0 malformed）；`check-log-order` exit 0；`node tools/check-test-counts.mjs 2600,2543,2545,2605` exit 0。payload 双跑复现逐位一致（fixed point）；64 字符逐 token 复核在案；被替换旧 hash inventory 扫描零残留（本计划首次写哈希，无被替换旧值；plan 内其余 64-hex token 均为 pin/base 实名哈希非回执 token）。

- payload 3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1 base=f446a5abd1642f27a26465fa60515d6186686276 paths=["docs/logs/2026/12-30-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan.md"]


## Closure Findings
- 五族聚合勘误之勘误已由复审独立裁决：1191（6+105+2+24+1054）为正确值，计划 prose 1187 系笔误；勘误链（§2.4 1221[mapper 36]→mapper 36→6→1191）在 Execution 附注 + 日志在案，历史 prose 未回改（lesson 18）。
- 复审者自报 regex 首过误报 i18n 行（自修复核干净）——评审过程透明记录，非交付缺陷。

（findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan-1-e5b20f47 to mwi16-fix-auditor
- accepted #audit-20261231-2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan-1-e5b20f47: 复审 FIX AUDIT VERDICT pass 零 findings（裁定/对账型计划全项独立复验：零触碰实证（脏集恰 2 文件、modules/ diff 空、测试计数与 WI15 基线逐位零漂移 2600/2543/2545/2605）；五族裁定表三方计数恒等独立复推（6/105/2/24/1054=1191，勘误之勘误 1191≠1187 经 primary sources 裁定成立且链路在案）；**核心 exit 独立复算 forward-booking 670/670 零未决**（adopted 93+boundary 346+successor 231，xjs 231 与 inventory src 交叉核符）；49 行对账审计者脚本化逐字比对 0 失配、10 行交付态 roadmap checkbox 直读 10/10、0 WI6 残留、合计 10925 核符；amis-page 三字段核符零重写；门禁 RAW 实跑全绿（两守卫/check/fmt/info 零 mbti diff/age-docs 三检/log-order/receipt-format）；payload 8a6a377b 双路径双跑定点、13 token、零残留；语法/诚实全项通过（Closure 未触碰、禁 token 合规、prose 零完整 hash））payload=3ffe0903779707ebb2e8e03bf1cc5bc24a2b782c0f73ee402f437f2d0248cfa1 ownership=whole-files

## Deferred But Adjudicated

### 处置表 carrier 字段数据面登记（如后续需 in-field 机器可读 carrier id）

- Classification: `watch-only residual`（现权威口径：§5.2 owner 标签形 + 本计划 Decision 正文 carrier 注册表；in-field 写入 = 数据面变更守卫级联，非本 WI scope）
- Why Not Blocking Closure: §5.2 目标形已满足（实测 49 行）；唯一 in-field carrier 行（amis-page）已核符。
- Successor Required: `no`（reopening event: 若深审/对账要求 in-field 机器可读 carrier id，另立数据面 carrier）

### check-inventory gate-defect 承继声明

- Classification: `watch-only residual`（WI14 Deferred 立案；镜像 pin `8d1d72abfe` vs nopDir HEAD `cc59fa9a` 换钉 = parity 通道批次 carrier）
- Why Not Blocking Closure: verify 键集显式排除；对账面由两守卫承载。
- Successor Required: `yes`（reopening event: parity 换钉批次）
