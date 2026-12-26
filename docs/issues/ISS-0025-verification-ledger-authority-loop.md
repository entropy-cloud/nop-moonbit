---
id: ISS-0025
title: "验证台账的权威关系自相矛盾，测试计数有三套过期值"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "moonbit-guide-verification.md 同时写「不一致时以本文件为准」与「计数以 docs/input/project-scan.md 为准」；台账 32/31+1/34/31+2、07 index 115/114+1/117/114+2、closeout 46 三套计数都不反映当前树；06-minimal-http.md §1 写 5、§4 写「本包 6 测试全过」。"
expected: "计数只有一个 owner，且带口径与日期。"
evidence: "报告 §4.1 V-07、§4.4 L-07；发现编号 V-07 L-07。"
links: ["docs/references/moonbit-guide-verification.md", "docs/input/project-scan.md", "docs/moonbit-guide/08-web-frameworks/06-minimal-http.md"]
---
Next action: 台账改为「历史快照 + 指向现行口径」，或重跑后更新；修正 06-minimal-http.md §4。

## Disposition (exited 2026-12-26)

`fixed`——台账（`docs/references/moonbit-guide-verification.md`）定为唯一权威：保留「不一致时以本文件为准」，补「计数表为带日期的历史快照，现行口径以表头日期实跑为准，引用方随数字标注快照日期」；删除「计数以 `docs/input/project-scan.md` 为准」第二权威句（project-scan 改记为输入侧扫描记录，非计数 owner）。三套过期计数各自带日期口径：07-porting-difficulties/index.md M-2 条补 2026-12-24 基线快照标注 + porting_verify 20 包迁移增量指向台账；`06-minimal-http.md` §4「本包 6 测试全过」改为 5 并标 2026-12-24 快照（§1/§4 同文件矛盾消除）；`11-closeout.md` 的 46 tests 补交付时点快照口径。Carrier：docs/plans/standalone/2026-12-26-1550-guide-language-facts-plan.md Phase 6。
