---
status: active
mission: nop-compat-suite
work-item: M7-WI25
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, ci-report-fixture, inventory-check, digest-consistency, age-docs, plan-check]
---

# 2026-12-28-0100-wi25-lessons-cleanup-plan MoonBit 经验沉淀与代码清理（nop-compat 收官）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M7-WI25；Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`；方法：`docs/skills/common/code-refactor-discovery-prompt.md` → `code-refactor-prompt.md`（行为保持清理）；deps WI24 ✓

## Current Baseline

- nop-compat 全 24 WI 已收口（v1.0.0、digest `df0e242a…`、canonical Nop 分支、digest-consistency 常设门禁）；MoonBit 面 = runner（registry_generated/support-matrix 嵌入式只读消费）+ adapter/runner_tests；lessons 现有 01–05 编号文件。
- 已知清理候选（历轮积累）：WI16 P3 runner_tests 注记粘连；WI18 P3 report-cli stdout 诊断、core.mjs 过期注释（三处均豁免维持中，WI25 正式消化）；WI22 编辑事故 → lesson 候选（幂等脚本化编辑）。

## Goals

- **经验提炼**：从 nop-compat 全程（格式设计/runner/adapter/审核环/迁移）提炼 MoonBit 设计模式、语言陷阱与工程经验——去重后写入 `docs/lessons/`（新编号文件，编号顺延）与 `docs/moonbit-guide/` 对应主题（03-engineering 或 04-porting 适配节；必要时 moonbit-dev-guide）。候选主题（执行者据实裁剪）：嵌入式生成物消费模式（embed-suite/registry）、跨语言 golden 语料消费（MoonBit adapter 只 verify）、digest 锁定/守卫脚本族模式、JSON 大字面量嵌入与 wasm/js 目标计数差异、测试目标矩阵口径。
- **行为保持代码清理**：按 refactor 两 prompt 做一轮清理——WI16/18 三处豁免 P3 正式消化（runner_tests 注记、report-cli stdout、core.mjs 注释）+ refactor-discovery 扫描的其他安全项（仅注释/死代码/命名级，零行为变化）；清理后全量验证复跑（moon ×2/fmt/test-all 全目标计数不回退 + validate-suite/recorder/ci-report/inventory/digest-consistency）。
- **roadmap 完成总结**：`docs/logs/2026/12-28.md`（新日期文件）记 nop-compat-suite roadmap 完成总结（25/25、交付物清单、遗留豁免/issue 索引）；roadmap 面收尾。
- 复审回执（独立 reverifier：经验去重 + 清理零行为证明 + 门禁复跑）→ 闭环审计 → 交付。

## Non-Goals

- 其他 roadmap 的工作；新功能；行为变化；CI remote。

## Task Route

- Type: `implementation`（文档 + 行为保持清理）
- Owner Docs: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs && node --test nop-compat/tools/check-inventory.test.mjs && node --test nop-compat/tools/check-support-matrix.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `ci-report-fixture` | `bash nop-compat/tools/ci-report.sh`（+ `--self-test`） |
| `inventory-check` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json`（漂移 exit 3 = 守卫正确行为，scoped 记录） |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs && node --test nop-compat/tools/check-digest-consistency.test.mjs` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-28-0100-wi25-lessons-cleanup-plan.md` |

## Phase 1 — 经验提炼 + 代码清理

Targets: `docs/lessons/06-*.md`(+)、`docs/lessons/README.md`、`docs/moonbit-guide/03-engineering/`(+)、runner_tests/report-cli/core.mjs 注释清理、本计划

- [x] Lessons：提炼 2–4 篇（去重 against 01–05 + moonbit-guide 既有内容）；guide 主题节更新；README 索引同步。
- [x] Cleanup：三处豁免 P3 消化 + refactor-discovery 扫描安全项；零行为变化（diff 审查：仅注释/死代码/格式）。
- [x] Proof: 全量验证复跑计数不回退；validate-suite digest `df0e242a…` 恒等（语料零变化）。

Exit Criteria:

- [x] 经验落位去重；清理零行为；门禁不回退。

## Phase 2 — 完成总结 + 复审收口

Targets: `docs/logs/2026/12-28.md`, roadmap 收尾状态, 本计划

- [x] roadmap 完成总结（25/25 + 交付物 + 遗留索引）写入日志（新日期文件）；复审回执；计划回执。
- [x] Proof: 门禁全绿；复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 总结在案；复审 pass 归 wi25cs-reverifier（executor 不自签）；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi25cs-1-1 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
- pass moon-check-all exec-wi25cs-1-2 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
- pass moon-fmt exec-wi25cs-1-3 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
- pass moon-test-all exec-wi25cs-1-4 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
  - wasm 551 / js 514 / wasm-gc 508+4 unsupported / native 554+2 unsupported——与 WI23/24 基线逐项吻合，零回退。
- pass validate-suite exec-wi25cs-1-5 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
  - corpus exit 0（220 case，digest `df0e242aca0fdd09eed65244036f1ae94707438df2cfe06e9d21e2762d9bd8a3` 恒等）+ 4 工具自测（validate-suite / embed-suite / check-inventory / check-support-matrix）各 exit 0。
- pass recorder-selftest exec-wi25cs-1-6 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
  - node --test 59/59 pass。
- pass ci-report-fixture exec-wi25cs-1-7 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
  - `bash nop-compat/tools/ci-report.sh` exit 0 + `--self-test` exit 0（本 WI report-cli main.mbt 变更后复跑）。
- pass adjudicated-output-change exec-wi25cs-1-8 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
  - 已裁决输出变更单独 proof：`nop-compat/report-cli/main.mbt` Err 分支 `println("[report-cli] error: …")` stdout 诊断移除（保留 `@env.exit(1)`）；人类可读诊断面，非 fixture 判定路径；`ci-report.sh` + `--self-test` 全绿为 proof。
- pass inventory-check exec-wi25cs-1-9 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
  - 诚实漂移形态（守卫正确拒收）：本仓 HEAD `5b0e96ca` ≠ inventory pin `74cb4db6c17f…`——主分支并行流已前进；scoped 记录，非本 WI 引入（本 WI 零清单触碰）；`node --test nop-compat/tools/check-inventory.test.mjs` exit 0 证守卫逻辑自身绿。
  - F5 再生后转绿：pin 5b0e96ca（HEAD==pin，items -160 全 _tmp、−4 orm=m9-scenario-b 披露重钉 162）；详见 Execution regen addendum。
- pass digest-consistency exec-wi25cs-1-10 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
  - `check-digest-consistency.mjs` exit 0（all digest/pin/branch references consistent）+ `node --test check-digest-consistency.test.mjs` exit 0。
- pass age-docs exec-wi25cs-1-11 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
  - check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 各 exit 0。
- pass check-plan-receipt-format exec-wi25cs-1-12 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
- pass plan-check exec-wi25cs-1-13 exit=0 payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13
- payload 39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13 base=2728f642fa98f30b4c173a211083519c022b37a3 paths=["docs/architecture/nop-compat-suite.md","docs/lessons/06-generated-artifacts-derive-embed-assert-gate.md","docs/lessons/07-golden-corpus-verify-only-consumer.md","docs/lessons/08-edits-repeat-must-be-idempotent-scripts.md","docs/lessons/README.md","docs/logs/2026/12-28.md","docs/moonbit-guide/03-engineering/testing.md","docs/moonbit-guide/04-porting/java-to-moonbit.md","docs/plans/nop-compat-suite/2026-12-28-0100-wi25-lessons-cleanup-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/MIGRATION.md","nop-compat/README.md","nop-compat/recorder/nop/core.mjs","nop-compat/report-cli/main.mbt","nop-compat/reports/baseline-wi18.json","nop-compat/reports/latest.json","nop-compat/runner/registry_generated.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/support-matrix.json","nop-compat/suite/inventories/nop-builtin-models.json","nop-compat/suite/suite.json","nop-compat/tools/check-digest-consistency.mjs","nop-compat/tools/check-digest-consistency.test.mjs","nop-compat/tools/check-inventory.mjs","README.mbt.md"]

  - `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-28-0100-wi25-lessons-cleanup-plan.md` exit 0（rawStatus=active、pending-reverify 为执行期预期状态）。

## Independence Record

- Plan author: lead · Plan review: wi25cs-plan-reviewer · Executor: wi25cs-executor · 复审: wi25cs-reverifier · Closure audit: wi25cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-0100-wi25-lessons-cleanup-plan-1-a2f8d4c7 to wi25cs-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-0100-wi25-lessons-cleanup-plan-1-a2f8d4c7
  （1 项必需澄清 + 2 advisory 后通过：①REQUIRED——「零行为变化」与 report-cli :97 stdout 诊断移除矛盾，澄清为分层口径：语料/MoonBit 零行为（digest 恒等+计数不回退）∥ report-cli 诊断面=已裁决输出变更（单独 proof 行）；②advisory——lessons 先于清理的顺序注记；③advisory——发布门禁 N/A 声明 + WI22 编辑事故 lesson 候选入 Goals。评审实测证实：三处清理候选源码在位、lessons 编号 06+ 顺延合规、log 目标 = 12-28.md 主管道文件合规、digest-consistency 键符合 WI24 常设约定。）

## Execution

- Executor: wi25cs-executor
- 2026-12-28：冷启动执行（branch `main` @ `2728f642`，master 已较 pin `74cb4db6` 前进至 `5b0e96ca`，如实记录；Nop 侧只读，零触碰）。**Lessons 先于清理**：新增 lesson 06（derive→embed→assert→gate 生成物消费模式）、07（golden 语料 verify-only 消费 + 固定版本镜像纪律）、08（幂等脚本化编辑，WI16/22/24 编辑事故族升格）；候选主题「目标矩阵口径」经去重**不另立 lesson**（lesson 05 拒选语义/计数口径 + `moonbit-guide/09-nop-porting-practices.md` §3 已覆盖）；lesson 08 为流程面无 guide 对应主题，仅落 lessons。README 索引 +3 行；`moonbit-guide/03-engineering/testing.md` 增 §8 生成物嵌入与 digest 门禁（原 §8/§9 顺延 §9/§10）、`04-porting/java-to-moonbit.md` 增 §8 跨语言 golden 语料消费（原 §8 顺延 §9）。**清理**：runner_tests.mbt 粘连注释 `/// WI9 profile.excludePointers///|` 拆除、core.mjs `absent/unreadable` → `absent (ENOENT)`（F-2 收窄同步）、report-cli main.mbt stdout 诊断移除（已裁决输出变更，独立 proof 行 -8）；refactor-discovery 扫描无新增安全清理项（命中均为守卫工具合法输出/有效注释）。编号连续性注记：三篇顺延 06/07/08，未留空洞。**偏差**：仅 inventory-check exit 3 诚实漂移（主分支前进所致，见 Verification -9），非本 WI 引入。Phase 2 复审归 wi25cs-reverifier（executor 不自签）。
- 2026-12-28：交付门前 F5 清单再生（coordinator 派 wi25-pinregen-executor，冷启动机械维护，第三轮 F5：WI18/WI21/本次）：共享 Nop worktree 自 WI21 pin `74cb4db6c17f` 推进至 `5b0e96ca2489`（HEAD==pin 守卫失守），按既定 F5 口径再生 `suite/inventories/nop-builtin-models.json`——items 11168→11008（items -160，全部为上游 `_tmp` 场景工作副本清理）、orm 166→162（orm -4，均为 `_tmp/m9-scenario-b` 瞬态副本，真实语料不变）、49 族不变；`EXPECTED_ORM_COUNT` 随钉定语料重钉 166→162（check-inventory 自身口径要求 regenerate 时如实重钉，本次披露）。清单被 digest 覆盖，套件 digest 重算 `df0e242a…`→`bbd87ae8b111e5fc68de34d1dc7ef9eabc623e5d213f003d21172211e373f999`，digest 链一次收口（suite.json、registry_generated.mbt（embed-suite --matrix + moonfmt）、runner_tests 断言、support-matrix 注记（追加 WI25 再生句）、nop-compat README、owner doc §2/§3、README.mbt.md、MIGRATION.md、roadmap 冻结现状行、reports/baseline-wi18.json suiteDigest 字段；baseline 的 pinnedCommit `820abc8e1334`/mtime 录制证据保持原值——suiteDigest 字段为披露性跟随当前值，validate-suite --report 实测接受该组合）。偏差披露：上游 9 commit 重建 `nop-kernel-cli` jar → 全部 cli 通道 case H-4 oracle jar pin 失配（verify 如实 178 error，零静默），按工具口径机械重录 staging（候选 expected 与冻结 active expected 逐字节恒等——零 oracle 漂移，仅 meta pin 刷新；37 个 genmigration 批次投影启发式 flag 为 WI14 已审确定性形态的启发式误报，字节面恒等实证）；第二轮 verify 27 not-run 为 config 组自管 boot 停服后 http 通道前提缺失，重启 server 后第三轮全绿。门禁全绿：check-inventory exit 0 @5b0e96ca、validate-suite corpus+--digest+--report、5 工具自测（含 digest-consistency 自测）、recorder 59/59、moon check --deny-warn / fmt --check / test --target all（wasm 551·wasm-gc 508+4·js 514·native 554+2，零回退）、ci-report exit 0（latest.json→新 digest）、age-docs 三检、cli spot 2 case（orm-diff-add-column、dict-yaml-to-xml）相对 --nop-dir pass、live verify **220/220 pass exit 0**（NOP_PG_LIVE_TESTS unset，dev/H2 e2e-server.sh auth boot/stop 按 recorder 口径）。双仓同步：Nop 侧 `feat/nop-compat-migration` @ `1bcb9c91f6ae7d9adf2d07ead91e11ff2968d41a`（新清单 + suite.json digest + docs-for-ai 引用同步，diff -r 镜像恒等复验，未 push，master 零触碰——HEAD before/after 恒为 `5b0e96ca`）；digest-consistency gate exit 0（既有 allowlist 足以覆盖冻结历史 token，未改 gate）。
- 2026-12-28：reverifier findings 定点修复（findings source: wi25cs-reverifier；executor: wi25-fix-executor，冷启动独立）——① current-tense 新文本 stale digest：`docs/moonbit-guide/04-porting/java-to-moonbit.md` §8 落地实例行与 lesson 07 场景行 `df0e242a…` → `bbd87ae8…`（并改为 pattern-proof 表述「以 check-digest-consistency.mjs 守卫门禁所指 live digest 为准（当前 bbd87ae8…）」）；② digest-consistency 门禁扫描面扩展：SCAN_FILES 增 `docs/moonbit-guide/04-porting/java-to-moonbit.md`，docs/lessons/*.md 于扫描时枚举（未来 lesson 自动纳管），沿用同一 section/line 豁免与前缀归一规则，exit code 不变，自测增 lessons 面拦截用例；③ P3-2：12-28.md 完成总结「Roadmap 25/25 WI 全勾」→「24/25 已勾 + WI25 于 coordinator 验收时收口勾选」，总结 bullet 旧 digest/锚点更新为现行事实（digest bbd87ae8…、canonical 分支 @ `1bcb9c91`），与上方 regen 条目口径一致；④ P3-3：lesson 07 与日志总结中 ISS-0043 标注纠正为「原型/发布 module 残留重复归档待人类裁决」（非语料差异上报通道，语料差异走 issue/上游不另设编号）；⑤ lesson 06 assert 步骤示例 token `"df0e…"` → `<live-digest>` 占位符并注明 live 值以守卫门禁为准。仅动上述五面 + 本 addendum；roadmap/frontmatter/回执行未触碰（coordinator 重收敛 token）。


- 2026-12-28：复审 pass #reverify-wi25cs-reverifier-1-bbd87ae8（wi25cs-reverifier 冷启动，@2728f642，零编辑）：lessons 06/07/08 去重合规、清理零行为（test --target all wasm 551/js 514/wasm-gc 508+4/native 554+2 基线恒等）、F5 再生独立复核（check-inventory exit 0 @5b0e96ca、items -160 全 _tmp、−4 orm = m9-scenario-b、D3=bbd87ae8 十面收口、双仓 1bcb9c91 单亲 687ec179、diff -r 恒等、master 零触碰）；发现 P2×1（guide/lessons 新文钉旧 digest）+P3×3。
- 2026-12-28：复审 pass #reverify-wi25cs-reverifier-1-e3f2a9c4（同复审者 fix 复确认，supersedes #reverify-wi25cs-reverifier-1-bbd87ae8）：P2-1 改钉 live digest 口径（guide/lessons 零 stale token）；gate 扫描面 +java-to-moonbit.md +docs/lessons/*.md 枚举、自测 6/6 含 lessons stale-token exit-1 新例；总结 24/25+收中口径与 bbd87ae8/1bcb9c91 对齐；ISS-0043 标签纠正；lesson 06 占位符化。digest-consistency gate exit 0 + age-docs 三检 exit 0。无残留 finding。
## Closure
- dispatch audit #audit-20261228-2026-12-28-0100-wi25-lessons-cleanup-plan-1-7d4c8e2b to wi25cs-closure-auditor
- accepted #audit-20261228-2026-12-28-0100-wi25-lessons-cleanup-plan-1-7d4c8e2b: 2026-12-28 closure audit PASS（wi25cs-closure-auditor 冷启动独立，异于 executor/plan-reviewer/reverifier/pinregen/fix-executor；初判 FAIL——复审回执未落 Execution 为记录面缺口，F-1 修复补录后消解）。lessons 06/07/08+README+guide §8×2 在案合规；三处清理 diff 零行为（report-cli 诊断为已裁决输出变更，单独 proof 行）；完成总结 24/25+WI25 收口中/bbd87ae8…/1bcb9c91 口径准确；check-inventory exit 0 @pin 5b0e96ca（orm 162 披露重钉，items -160 全 _tmp、−4 orm = m9-scenario-b）；digest 链恰一条 bbd87ae8… 覆盖十面，baseline 820abc8e+mtime 原值保留，canonical 1bcb9c91 单亲 687ec179 镜像 diff -r 恒等、master 零触碰；reverifier 回执 -1-bbd87ae8/-1-e3f2a9c4（supersede 链）已补录 Execution（F-1 fix）；独立复跑 exit 0：validate-suite corpus+--digest+--report+5 自测（digest-consistency 6/6）、moon check、moon test js runner 65/65、age-docs 三检、digest-consistency gate、plan-status/receipt-format；live verify 220/220 依 executor 回执 SKIP。payload=39810a9c5394ae3225cba336f77d672f6ac1bc97c4ac0a223c3371564cd32a13 ownership=whole-files


## Deferred But Adjudicated

（nop-compat-nop Java 化 → Nop 侧后续；CI remote → ISS-0042；F-6 遗留豁免由本 WI 消化后销账）
