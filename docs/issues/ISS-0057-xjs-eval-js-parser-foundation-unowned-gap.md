---
id: ISS-0057
title: xjs 族 eval 半边（JS 解析底座）无主缺口——WI16 successor 指针（nop-dsl-compat WI8）已注销，461 items 的 eval 面无任何已登记 work item 承载
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/audits/2026/2026-12-31-model-compat-wi10-open-audit.md
  captured_at: 2026-12-31T06:15:00+08:00
observed: 开放式审核 OA-5（P2）实证：WI16 冻结裁定表 booking「xjs eval 面 successor = nop-dsl-compat WI8（[x] 已交付）」，但 dsl WI8 已闭交付面 = record convert 往返 + CLI 信封（无任何 JS/xjs 求值能力）；全 roadmaps grep 无任何 JS 解析/求值 work item。xjs 461 items 的 full-load 文本面已由 WI15 语料 harness 承载，eval 半边实际不可达（booking 已勾选 WI = 静默降级风险的死账形态）。WI11 已在 roadmap Cross-Cutting 落勘误注记：successor 指针注销，eval 半边现值 = 无主缺口。
expected: 无主缺口必须有唯一已登记 carrier（issue record），不得以指向已闭 WI 的 successor 短语维持表面可达性。
evidence: |
  WI11 executor 独立复核（worktree @83d02ac，pin 8d1d72abfe）：
  - 处置表 xjs 行（`nop-compat/runner/model_inventory_data.mbt`）：owner = `nop-model-compat WI15；eval → nop-dsl-compat WI8`（WI11 勘误注记覆盖该指针语义，数据面零字节改动——裁定 8）。
  - dsl WI8 roadmap 行已 [x]；其交付面（record convert 往返 4 case + CLI 信封）不含 JS 求值；全仓 grep 无 JS engine/parse 立项。
  - WI15 语料 harness：xjs src 231 = 文本可观察面全过（诚实披露非求值）；eval 断言零。
links:
  - docs/audits/2026/2026-12-31-model-compat-wi10-open-audit.md
  - docs/roadmaps/nop-model-compat-roadmap.md
  - docs/plans/nop-model-compat/2026-12-31-15300-wi11-open-audit-findings-fix-plan.md
---

## 处置与重开条件

- 唯一 carrier = 本 issue（无主缺口登记）；WI16 xjs successor 指针已由 roadmap 勘误注记注销（冻结计划正文不回改）。
- 零 channel-gap 新行（裁定 6）。
- 重开条件（任一）：
  1. JS 解析/求值引擎立项（MoonBit 侧 JS parser/eval 底座项目，另立 roadmap/WI）；
  2. parity 通道收养（nop-parity-acceptance 后续 WI 显式登记 xjs eval 面通道扩容）。
  重开时该 carrier 承接 xjs 461 items eval 半边的求值兼容义务；处置表 xjs 行 owner 标签届时随数据面 carrier 批次同步刷新（勿在本 issue 内回改数据面）。
