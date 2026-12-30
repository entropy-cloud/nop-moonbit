---
status: active
mission: nop-model-compat
work-item: WI11
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-15300-wi11-open-audit-findings-fix-plan WI11 开放式审核 findings 自动修复（OA-1..OA-7 消费 + OA-2 四族语料 harness；OA-8 watch 登记、OA-9 随 OA-2）

> Source: `docs/audits/2026/2026-12-31-model-compat-wi10-open-audit.md`（冻结开放式审核报告，verdict needs revision，恰 9 findings：P1×2 OA-1/OA-2、P2×4 OA-3..OA-6、P3×3 OA-7..OA-9；dispositions：OA-1..OA-7 → WI11，OA-8 watch-only parity 换钉既有 carrier，OA-9 随 OA-2 carrier）。
> Related: WI9 修复计划先例（叙述面修正授权、receipt 语法全套、勘误锚 lesson 18 口径）；WI14/WI15 语料 harness 先例（外部可观察面口径 + verbatim 嵌入 + sha256 + 诚实披露头注）；WI16 裁定正文（P1 四族「非加载兼容声明」原文、P3 旗标裁决表）；WI13「登记≠覆盖」判定口径。
> Coordinator rulings（2026-12-31，lead）：(1) bare WI11；plan-id `15300`（实核空位：最高 14600，+700）。(2) worktree `/Volumes/data2/app/worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`；主 checkout 不触碰；日志写 `docs/logs/2026/12-31-nop-model-compat.md`。(3) receipt 语法全套承继 WI17 教训：dispatch 精确文法 `- dispatch review #id to actor`、proof line 落 `## Verification` 节内、恰一尾换行、payload converge-then-commit 不动点；commit CLI 不重复 plan 实参——用 `-- $FILES` 形（FILES 含计划文件本身，去重）。(4) check-inventory 第五度不入 verify 键集（parity 换钉批次 carrier 承继，不重试不伪造）。(5) suite 镜像只读；Nop 只读——kernel-cli live 探针属只读消费（探针文件写 `_tmp/`，Nop 侧零字节改动）。(6) ISS-0054 零 channel-gap 新行。(7) **登记≠覆盖裁定落 roadmap 权威面**（audit 报告残余 watchfulness ② 明文要求：不得只进冻结计划）。(8) **数据面裁定：`model_inventory_data.mbt` 零字节改动**——OA-1/OA-2 诚实化走「权威面裁定 + 证据工件补建」，不走处置表重写（避免 49 行守卫级联）；class 词汇扩展登 Deferred conditional。(9) 审计者排除 = 全部前序四 actor 套（nmod1–nmod5、model-wi6-*、mwi7/mwi13/mwi14/mwi15/mwi16/mwi17 各四）+ mwi8-deep-auditor + mwi9 全套 + mwi10-open-auditor + 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(10) roadmap WI11 勾选 = coordinator 交付时专属。(11) 门禁基线 = WI9 后 2618/2561/2563/2623；Phase 3 新增语料测试后 executor 实测新基线（**本计划不承诺零漂移——新增测试为有意增量**；OQ5 验收口径 = 新基线逐位一致）。(12) OA-8 verify-and-record 零动作；OA-9 随 OA-2 载体披露。(13) OQ1 裁定：OA-1 采 audit 三路之②（roadmap 权威面显式裁定 + issue booking；零数据面；不建 1300 逐文件 harness）。(14) OQ2 裁定：OA-2 采 WI15 先例语料 harness（使四族 full-load 获同强度证据）；class 词汇扩展 Deferred conditional。(15) OQ3 裁定：OA-4 探针范围 = prompt/xlib 两族（audit finding 主张范围）；json-config .json5×5 并入 issue① booking 分节登记（不另设探针义务）。(16) OQ4 裁定：新 issue 编号 = ISS-0056（逐文件证据 booking）/ ISS-0057（xjs eval 无主缺口）——已核无冲突（现最高 ISS-0055）。
> 规划探针（2026-12-31，实探在案，只读）：
> (1) **OA-4 Nop oracle 探针（kernel-cli jar @ nopDir，实跑）**：`.prompt.yaml` validate → `unknown-model-file-type`（通道缺口非语法 oracle）；**convert 通道**（record-mappings loader 可达）探针文件含 `description: |` 块标量 → **exit 0，XML 产物逐字含多行文本**——Nop YAML 语法面（SnakeYAML）**接受**块标量；xlib validate 一件 → `All 1 file(s) passed`。OA-4 怀疑成立：prompt 74「Nop 同样子集化」前提无据，实态 = Nop 接受 / port 拒绝 = 兼容偏差（scope §3 显式拒绝并报告不支持合规，但分类名词必须诚实化）。executor 复跑并以 [V] 锚记录。
> (2) **OA-1 mandate 探针**：scope §4.5 bullet 明文「逐族语义深验由各能力 roadmap 的对应 work item 承载（见处置表 owner 列）」——owner-roadmap 承载证据类是**既定授权架构**；缺口仅在权威面无显式「登记≠覆盖」裁定。engine WI1 交付面 = 契约 25 test 块（零 rule 语料加载向量）。
> (3) **OA-5 探针**：全 roadmaps grep——无任何 JS 解析/求值 work item；xjs eval 面 = 无主缺口。
> (4) 新 issue 编号实核：现最高 ISS-0055 → ISS-0056/ISS-0057 空位成立。

## Current Baseline

- WI1–WI8 + WI13–WI17 + WI9 全 [x]；WI10 开放式审核报告冻结（needs revision，9 findings）；工作树 clean。
- inventory 镜像 pin `8d1d72abfe…`：10925 items / 49 families / 162 ORM；31/31 EXPECTED 常量恒等（audit §3.1 实证）；nopDir HEAD `cc59fa9a` 漂移 = parity 换钉 carrier（不触）。
- **OA-1 现态**：处置表 10 行「WI16 登记」（action-auth 134 / data-auth 82 / dialect 42 / migration 254 / rule 500 / stream 102 / task 319 / xwf 170 / sql-lib 37 / record-mappings 9）owner-roadmap 引用全 [x]，但被引 WI 交付面 = 契约/投影/语义级，非逐文件加载证据；全仓无这约 1300 items 的逐文件兼容证据；权威面无显式裁定文字。
- **OA-2 现态**：处置表 WI16 四族 mapper 6 / register-model 105 / xdoc 2 / xpt 24（137 items）class=`full-load`、owner 自指已闭 WI16、carrier 空；全仓零语料/零 wbtest/零负例；WI16 正文明言「不是加载兼容声明」——机器面声明了裁定拒绝做出的声明。
- **OA-3 现态**：roadmap L53 Current Baseline 六个族计数残留 pre-re-pin 值（xmeta 1028→1033、beans 529→506、xdef 358→368、xpl 191→190、xwf 168→170、xml-model 582→581）。
- **OA-4 现态**：prompt 74 整族 0 绿负锚裁为「adopted 子集边界」、xlib 87 裁为「boundary-attribution → dsl WI7」——均无 Nop oracle 对照锚；探针 (1) 已实证 Nop 接受块标量。
- **OA-5 现态**：WI16 + 处置表 xjs 行「eval → dsl WI8（已 [x]）」——WI8 交付面无 JS 求值；「归 parity 通道」无具名 WI = 不可达 carrier。
- **OA-6 现态**：`docs/architecture/nop-compatibility-work-slicing.md` L10/L18/L27 现时态 11008、§2.0 族表时代值（asset-other 648、asset-txt 28、stream 126、xlib 171、xwf 168、beans 529、xdef 358、xmeta 1028、xpl 191、xml-model 582、mapper 36 等）、五切片义务计数（2915/1323/1350/1221/1450）、§6 汇总——全文件勘误锚零命中。
- **OA-7 现态**：roadmap L17 WI1 行「11008 items」——WI14 O-2 勘误锚只存冻结计划，权威面无指针。
- **OA-8 现态**：`model_xml_corpus_wbtest.mbt` 四处注释署「pin 5b0e96ca live 亲测」而语料本体已 @ `8d1d72abfe`——watch-only。
- 门禁基线：2618/2561/2563/2623。

## Goals

- **OA-1（裁定落权威面，裁定 13）**：roadmap Cross-Cutting 增显式裁定行：「登记≠覆盖」——10 行「WI16 登记」族证据类 = owner-roadmap-delivered（逐行指针锚），处置表 owner 标签承载归属不承载逐文件加载声明；逐文件级证据扩容 booking 登记 issue①（ISS-0056，唯一 carrier = parity 通道扩容需求）；Current Baseline 同步证据类分层披露行。
- **OA-2（补证据工件， WI15 先例形，裁定 14）**：mapper 6 / register-model 105 / xdoc 2 / xpt 24 四族最小外部可观察面语料 harness（新增 runner 两文件；verbatim + sha256 + XML 良构/`x:schema` 挂载/顶层结构形状锚 + build 副本逐 path 配对背书），头注诚实披露强度 = 声明子集良构解析面（引 WI16 措辞）——使 class=`full-load` 与 WI15 语义强度一致；零处置表字节改动（裁定 8）。OA-9 随本 goal 头注强度分层披露句。
- **OA-3**：roadmap L53 六个族计数刷新为 live 现值；其余零改动。
- **OA-4**：executor 复跑 convert/validate 通道 Nop oracle 探针（prompt ≥1 件块标量 [V] + xlib ≥1 件 [V]，产物落 `_tmp/`）；改判勘误锚落 roadmap：prompt 74 = port-gap 显式拒绝（Nop 可接受 [V]）、xlib 87 = port-gap 通道不可达（[V]）；冻结面分类名词不回改（勘误锚代替）；fail-closed 行为合规保留；booking 并入 issue① 逐族分节（.json5×5 一并登记，裁定 15）。
- **OA-5**：xjs eval re-route——issue②（ISS-0057：JS 解析底座无主缺口）+ roadmap 勘误注记（successor=nop-dsl-compat WI8 注销，现值 = 无主缺口，issue 在案）。
- **OA-6**：slicing owner doc 计数现值化 + 文件内勘误锚注记（executor 以 reconcile 输出逐族重算，禁手工转写）。
- **OA-7**：roadmap L17 `11008` → `10925` + 行内短注记。
- **OA-8（verify-and-record）**：复核四处旧署名锚现态零改动，Deferred 登记（随 parity 换钉批次同步刷新）。
- 修后门禁复跑（新基线实数）；`docs/audits/`、处置表、suite 镜像、modules/ 零字节改动。

## Non-Goals

- `model_inventory_data.mbt` 任何字节改动；处置表 class 词汇扩展（Deferred conditional）。
- 约 1300 items 逐文件 harness 建设（裁定 13：owner-roadmap 语义面即授权架构）。
- 四族 suite case / driver 扩容（parity 既有通道）。
- roadmap 勾选面；`docs/audits/` 编辑；冻结计划正文编辑（勘误锚代替）。
- OA-8 修复动作；JS 解析底座实现。
- modules/、nop-compat/suite/、tools/ 既有文件任何改动（新增 runner 语料文件除外）。

## Task Route

- Type: `implementation-only change`（audit findings 修复：权威面裁定 + owner doc 计数现值化 + runner 语料 harness 增量 + issue 登记）
- Owner Docs: `docs/architecture/nop-compatibility-scope.md` §3/§4.2/§4.5（只读消费）；`docs/architecture/nop-compatibility-work-slicing.md`（OA-6 修复对象）；`docs/age-guides/audit-execution.md`；`docs/age-guides/issue-writing.md`（新 issue 形制）
- Skill Selection Basis: `nop-git` + audit-execution + plan-authoring 先例。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`/Volumes/data2/app/worktrees/nop-moonbit-nop-model-compat`（branch `nop-model-compat`）；主 checkout 不触碰；日志写 `docs/logs/2026/12-31-nop-model-compat.md`。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `cd modules/nop-xdefs && export PATH="$HOME/.moon/bin:$PATH" && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `reconcile-model-families` | `node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-model-hashes` | `node nop-compat/tools/check-model-hashes.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-15300-wi11-open-audit-findings-fix-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

oracle 只读 checkout：`/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` @ `cc59fa9a`；kernel-cli jar 路径见探针 (1)。OA-4 探针产物全部落 `_tmp/`。`check-inventory` 显式不在 verify 键集（裁定 4）。无端口/数据库/密钥前置。

## Phase 1 — 叙述面/owner doc 计数现值化（OA-3 / OA-6 / OA-7）

Targets: `docs/roadmaps/nop-model-compat-roadmap.md`（仅 L17 / L53 两行）、`docs/architecture/nop-compatibility-work-slicing.md`、slug 日志

- [x] Fix: OA-3 roadmap L53——六个族计数逐值刷新，其余零改动。
- [x] Fix: OA-7 roadmap L17——`11008 items` → `10925 items` + 行内短注记。
- [x] Fix: OA-6 slicing doc——L10/L18/L27 现值化；§2.0 族表逐族计数以 reconcile 输出刷新；五切片义务计数与 §6 汇总重算刷新；doc 头部勘误锚注记一行。
- [x] Proof: `git diff` 涉及面恰如 Targets；audits/、冻结计划零改动；slicing doc 活残留 grep 零命中（历史引述以勘误锚覆盖）。
- [x] Proof: 刷新后逐族计数与 reconcile 输出逐族恒等（贴 RAW 对账表）。

Exit Criteria:

- [x] roadmap L53 现值形；`grep -n "11008"` 于 roadmap 仅剩冻结回执历史引述行（WI9 先例口径）。
- [x] slicing doc 勘误锚注记在位；族表/义务/汇总计数恒等。
- [x] slug 日志条目落位。

## Phase 2 — 权威面裁定 + issue 登记（OA-1 / OA-4 / OA-5）

Targets: `docs/roadmaps/nop-model-compat-roadmap.md`（Cross-Cutting + Current Baseline）、`docs/issues/ISS-0056`、`docs/issues/ISS-0057`、`_tmp/` 探针产物、slug 日志

- [x] Decision: OA-1 裁定行落 roadmap Cross-Cutting：登记≠覆盖显式化——10 行证据类 = owner-roadmap-delivered（逐行锚），owner 标签承载归属不承载逐文件加载声明；逐文件证据未建 = 已登记缺口 issue① 唯一 carrier。Current Baseline 增证据类分层披露行。
- [x] Decision: OA-4 改判勘误锚落 roadmap 同节（prompt 74 = port-gap 显式拒绝 [V]；xlib 87 = port-gap 通道不可达 [V]）；冻结面分类名词以本锚勘误不回改；fail-closed 行为合规保留。
- [x] Fix: OA-4 探针复跑（`_tmp/`）+ RAW 贴 Execution 附注 + 探针文件 sha256 记录。
- [x] Fix: issue① ISS-0056（逐文件兼容证据缺口 booking，含 prompt/xlib/json5 分节）；issue② ISS-0057（xjs eval JS 底座无主缺口 + WI16 successor 指针注销 + 重开条件）；两 issue 零 channel-gap 新行。
- [x] Proof: roadmap OA-5 勘误注记在位；两 issue `status: open` + links 完整；`docs/issues/` 仅 +2 文件。

Exit Criteria:

- [x] roadmap Cross-Cutting 裁定文字 + 证据类分层 + OA-4/OA-5 勘误锚在位（裁定落 roadmap 非冻结计划——残余 watchfulness ② 兑现）。
- [x] 两 issue 落位且 doc 门禁不破。
- [x] 探针 [V] RAW 在案；`_tmp/` 外零探针残留。

## Phase 3 — OA-2 四族语料 harness（+OA-9 披露对齐）

Targets: `nop-compat/runner/model_registry_corpus.mbt`、`nop-compat/runner/model_registry_corpus_wbtest.mbt`（新增两文件）、slug 日志

- [x] Implement: 四族 137 items 逐 path 语料（verbatim + sha256 + XML 良构/`x:schema` 挂载/顶层结构形状锚；沿用既有 runner XML 解析面）；build 副本逐 path 在盘配对同 sha 背书；WI16 P1/P2 裁定表为 path 清单权威。头注诚实披露：声明子集良构解析面非加载兼容声明（引 WI16 措辞）+ OA-9 强度分层披露句。
- [x] Proof: 137/137 三方式计数恒等；fail-closed 负例 ≥1。
- [x] Proof: 新测试基线实测（四后端逐位记录），`check-test-counts.mjs <新基线>` exit 0；门禁十二键复跑全绿。
- [x] Proof: `git status` 脏集 = Phase 1/2 面 + 恰两新增 runner 文件 + 日志 + 本计划；处置表/suite/modules 零 diff。

Exit Criteria:

- [x] 四族语料 harness 全绿；137 items 三方式恒等；负例红路在案。
- [x] 新基线四后端逐位记录；除新增量外零漂移。
- [x] 语料头注强度披露与 OA-9 对齐句在案。

## Phase 4 — 门禁复跑 + 收口

Targets: 本计划（Verification/Closure 回执）、slug 日志

- [x] Proof: 十二键门禁全跑（RAW 原样粘贴；moon-test 四行对新基线逐位一致；`check-test-counts.mjs` 新基线 exit 0；moon-info mbti 零 diff；两守卫 exit 0；age-docs 三检、plan-check、check-plan-receipt-format、check-log-order 全 exit 0）。
- [x] Proof: payload 卫生收敛——内容先写完 → 快照重算 hash → 写入 proof/pass 行（**proof line 落 `## Verification` 节内**）→ 再快照复核不动点；文件恰一尾换行。
- [x] Proof: bug note / lesson 评估结论（含负面）入收口日志条目；OA-8 复核注记 + Deferred 登记落位。
- [x] Follow-up: coordinator 派发冷启动独立复审——executor 不勾 roadmap、不翻 plan status；复审 accepted 后 coordinator 勾选 roadmap WI11 checkbox；复审 findings 回本修复循环直至 pass。

Exit Criteria:

- [x] 十二键全绿（新基线逐位一致）。
- [x] payload 不动点达成；plan-check + check-plan-receipt-format + check-log-order exit 0。
- [x] 收口日志条目落位；复审 dispatch 留 coordinator。

## Execution

- Executor: mwi11-executor
  （2026-12-31 冷启动独立执行者，worktree @83d02ac branch nop-model-compat。OA-4 探针 RAW：convert 块标量件 `in/probe-block-scalar.record-mappings.yaml` sha256 cbfab78f13c4c009aebfc57ff3f0abdfa53f257c7be9510853cc15d9526374be → `-o out/probe-block-scalar.record-mappings.xml` 全后缀 exit 0，产物 sha256 c48b1038826856ef9ec6947ed189bc80eb0750ff8d64f4604ae4eddf6259e087 多行文本逐字入 XML [V]；首探 `description` 顶层属性被 xdef unknown-prop 拒 exit 1（SnakeYAML 解析层接受块标量值逐字透传，作 supporting 记录）；xlib 通过件 `ai-coder.xlib` sha256 5296564825a3a26fad1e9c9dfb123aebf94419c02dabb855c006d7abf9373ff2 validate exit 0 `All 1 file(s) passed.` [V]（未用 `_delta/meta-gen.xlib`）。OQ 结论：裁定 13/14/15/16 如期兑现，无新增 OQ；四族语料实测恰 1 件 doctype 负锚（`mapper:_gen/_SysUser.mapper.xml`，port XML 面 DOCTYPE 显式拒绝，诚实负锚）。）

## Independence Record

- 计划作者：mwi11-planner · 计划评审：<待派> · 执行者：<待派> · 复审/收口审计：<待派>（排除全集见裁定 9）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-15300-wi11-open-audit-findings-fix-plan-1-f6a4aba4 to mwi11-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-15300-wi11-open-audit-findings-fix-plan-1-f6a4aba4
  （冷启动复审逐项重推：12 键 verify 集 + check-inventory 第五度排除 + 目录参 receipt 守卫 + worktree 路径全合；9 findings 按 audit disposition 全数消费；OA-1 route ② 经 scope §4.5 L109 bullet 与 audit 自带降级条款双重验证为诚实裁定且落 roadmap 权威面；**OA-4 探针由复审者独立复跑**——convert 块标量 exit 0 且多行文本逐字入 XML 产物、ai-coder.xlib validate All 1 file(s) passed，planner 主张成立；137 四族 harness + 新基线验收 + 零数据面/冻结面纪律/两 Deferred 在位。无 needs-changes 项。executor 执行注意：(a) convert 输出名须带 `.record-mappings.xml` 全后缀（KernelCliConvertCommand 按 fileType 匹配）；(b) [V] xlib 样本须取通过件（如 ai-coder.xlib，非 _delta/meta-gen.xlib）。）

## Verification

- pass moon-check exec-mwi11-4-1 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass moon-check-all exec-mwi11-4-2 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass moon-fmt exec-mwi11-4-3 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass moon-test-all exec-mwi11-4-4 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass moon-test-member exec-mwi11-4-5 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass moon-info exec-mwi11-4-6 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass reconcile-model-families exec-mwi11-4-7 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass check-model-hashes exec-mwi11-4-8 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass age-docs exec-mwi11-4-9 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass plan-check exec-mwi11-4-10 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass check-plan-receipt-format exec-mwi11-4-11 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- pass check-log-order exec-mwi11-4-12 exit=0 payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b
- payload fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b base=83d02acd3b6f7c95f9c8b50fed5e886cc0e71426 paths=["docs/architecture/nop-compatibility-work-slicing.md","docs/issues/ISS-0056-per-file-compat-evidence-booking-10-registered-families.md","docs/issues/ISS-0057-xjs-eval-js-parser-foundation-unowned-gap.md","docs/logs/2026/12-31-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-31-15300-wi11-open-audit-findings-fix-plan.md","docs/roadmaps/nop-model-compat-roadmap.md","nop-compat/runner/model_registry_corpus.mbt","nop-compat/runner/model_registry_corpus_wbtest.mbt"]

## Closure Findings
- 复审 F-1（P3，已按 remediation 修复收口）：slug log Phase 4 条目引字面 hash 16ab92b7 自指矛盾（写入即变）——已改先例措辞（不动点值以本计划 proof line 为权威）+ payload 重收敛；其余九项独立复验全绿（零触碰 8 文件恰等/计数复推/裁定锚 spot-verify/探针独立复跑位相同/门禁 RAW 全绿新基线/语法诚实全过）。

（占位：复审 findings 记录；无 findings 则记零。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-15300-wi11-open-audit-findings-fix-plan-1-d28e41c6 to mwi11-fix-auditor
- accepted #audit-20261231-2026-12-31-15300-wi11-open-audit-findings-fix-plan-1-d28e41c6: 复审 FIX AUDIT VERDICT needs-fixes（单项 F-1 P3 log 自指 hash 残留）后按 remediation 修复收口（开放式审核 findings 修复计划全项独立复验：零触碰实证（脏集恰 8 payload 路径、modules/suite/tools/audits 零 diff、moon.pkg 零改动、处置表零字节）；Phase 1 计数刷新由审计者自有 inventory 复推逐值核符（L53 六值/L17/slicing 头锚+族表+五切片 2929/1300/1351/1191/1427+§6 8198，live-residue 仅锚行）；Phase 2 权威面裁定落 roadmap 非 frozen plan（watchfulness ② 兑现）——登记≠覆盖行 + OA-4 改判锚 + xjs 注销注记 + 分层披露行 + ISS-0056/ISS-0057 双 issue 形制合规零 channel-gap；OA-4 探针审计者独立复跑位相同（convert 块标量 exit 0 + ai-coder.xlib validate [OK]）；Phase 3 四族 137 items 语料 harness（EXPECTED 常量审计者复推恰等、头注强度披露 + OA-9 句、doctype 负锚诚实 port-face 定性）；门禁 RAW 新基线 2622/2565/2567/2627（旧基线精确 +4）全绿；payload 8d40aab2 八路径双跑定点；语法诚实全过）payload=fa158ba54ba6995d9bf1ffa6384b880587f49549d87b60aea7dd2f13c1e8814b ownership=whole-files

## Deferred But Adjudicated

### OA-8 — xml 语料 wbtest 旧署名锚（watch-only）

- 分类：`watch-only residual`（本 WI 仅复核四处锚现态零改动）。
- 需要后续计划：`no`（既有 parity 换钉批次 carrier 承继；换钉时同步刷新锚署名 + 31 EXPECTED 常量级联复测）。

### 处置表 class 词汇扩展（机器面强度分型）

- 分类：`watch-only residual`（OA-2 系统性根因的机器面半边；本 WI 以裁定面 + 头注披露消费诚实性）。
- Successor Required: `conditional`（reopening event：复审/后续审核裁定机器面必须携带强度分型 class，则另立数据面 carrier 扩词汇 + 49 行守卫级联）。
