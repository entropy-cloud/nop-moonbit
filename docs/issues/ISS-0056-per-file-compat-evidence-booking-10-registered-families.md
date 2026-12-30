---
id: ISS-0056
title: 10 个「WI16 登记」族（约 1300 items）证据类为 owner-roadmap-delivered，逐文件兼容证据 harness 未建——登记≠覆盖已显式裁定，逐文件证据扩容无既建 carrier
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/audits/2026/2026-12-31-model-compat-wi10-open-audit.md
  captured_at: 2026-12-31T06:10:00+08:00
observed: 开放式审核 OA-1（P1）实证：处置表 10 行「WI16 登记」族（rule 500 / stream 102 / task 319 / xwf 170 / action-auth 134 / data-auth 82 / dialect 42 / migration 254 / sql-lib 37 / record-mappings 9，合计约 1300 items）的被引 owner WI 交付面均为契约/投影/语义级（engine WI1 契约 25 test 块零 rule 语料加载向量；sr WI4 四资源闭集 vs 216 items；db WI3 21 方言 + 173 gen-migration case vs migration 254 逐文件），全仓无这批 items 的逐文件加载/校验兼容证据；且权威面此前无显式「登记≠覆盖」裁定文字（WI11 已补裁定，见 roadmap Cross-Cutting「登记≠覆盖裁定」行）。
expected: 逐文件级兼容证据未建必须作为已登记缺口存在唯一 carrier，不得以勾选/owner 标签顶替逐文件证据主张；本 issue 即该缺口的唯一 carrier（WI11 裁定面：issue① 唯一 carrier = parity 通道逐文件扩容需求）。
evidence: |
  WI11 executor 独立复核（worktree @83d02ac，pin 8d1d72abfe）：
  - `node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` exit 0：49 families three-way aligned（items 10925 = src 5515 + build 5410）；10 族计数 live 恒等（rule 500 / stream 102 / task 319 / xwf 170 / action-auth 134 / data-auth 82 / dialect 42 / migration 254 / sql-lib 37 / record-mappings 9）。
  - OA-4 探针 [V]（_tmp/mwi11-probe/，只读）：`.record-mappings.yaml` 块标量 convert → exit 0（Nop 接受；port 拒绝 = port-gap）；`ai-coder.xlib` validate → exit 0 `All 1 file(s) passed.`——xlib 87 件负锚实态 = port-gap 通道不可达，非 Nop 边界。
  - json-config `.json5` ×5（严格 JSON 子集边界，WI16 冻结裁定表）一并 booking 于本 issue：port JSON5 扩展面 0 绿，Nop oracle 对照锚未建（裁定 15：不另设探针义务，随逐文件扩容批次补 oracle）。
links:
  - docs/audits/2026/2026-12-31-model-compat-wi10-open-audit.md
  - docs/roadmaps/nop-model-compat-roadmap.md
  - docs/plans/nop-model-compat/2026-12-31-15300-wi11-open-audit-findings-fix-plan.md
---

## 处置与重开条件

- 唯一 carrier = **parity 通道逐文件兼容证据扩容**（后续 parity 扩容批次；WI11 已裁定不建约 1300 逐文件 harness，owner-roadmap 语义面即既定授权架构）。
- booking 内容：10 行「WI16 登记」族 ≈1300 items，证据类 = owner-roadmap-delivered（per-row 指针锚 = 处置表 owner 标签）；逐文件 harness 未建。分节 booking：
  - **prompt 族 booking**（OA-4 附带）：74 件 block/folded 标量子集外负锚实态 = port-gap 显式拒绝（Nop 接受 [V]，_tmp/mwi11-probe convert exit 0）；重开 = port YAML 解析器支持块标量或 parity 扩容批次补 oracle 重验。
  - **xlib 族 booking**（OA-4 附带）：87 件 `<tags>` 包裹 + 标签实现体负锚实态 = port-gap 通道不可达（Nop validate 通过 [V]，ai-coder.xlib）；重开 = port xlib 实现体交付或 parity 扩容批次收养。
  - **json-config `.json5` ×5 booking**（裁定 15）：严格 JSON 子集边界维持，Nop oracle 对照未建；重开 = parity 扩容批次补 `.json5` oracle 对照。
- 零 channel-gap 新行（裁定 6）：本 issue 不新增任何 ISS-0054 channel-gap 登记。
- 重开条件：任一 parity 扩容批次承接逐文件证据扩容（按族分批：engine 四族 / sr 两族 / db 两族 / orm / dsl）。
