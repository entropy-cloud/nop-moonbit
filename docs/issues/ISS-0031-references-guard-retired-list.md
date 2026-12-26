---
id: ISS-0031
title: "引用守卫把本仓三个现行文档列入「退役基线跳过」名单"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "check-doc-references.mjs 的 RETIRED_BASELINE_DOCS 含 project-context.md、codebase-map.md、module-boundaries.md，理由文字描述的是模板仓的退役引擎；名单里还有本仓不存在的 dsh-* 等条目。另外守卫的根相对前缀表不含 examples/：在 codebase-map.md 里写反引号路径 examples/audit_probes/run-all.sh（文件存在）会按文档目录解析失败，再因「退役」被静默计为 retired（计数 0 → 1、exit 仍为 0），同一行放进非退役文件则直接报 [local] 失败。"
expected: "守卫对现行文档做全严格检查。"
evidence: "报告 §4.6 G-08；tools/check-doc-references.mjs 的名单与注释；发现编号 G-08。"
links: ["tools/check-doc-references.mjs"]
---
Next action: 受保护区域（ask first）：删除本仓现行文档与不存在的条目。

已 `exited`（exited (fixed): RETIRED_BASELINE_DOCS emptied (live docs get full strict checking; nonexistent template leftovers removed); examples/, nop-compat/, cmd/ added to the root-relative prefix tables; empirically 0 unresolvable refs surfaced）。证据：`docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` `## Verification`（无 git commit；交付为工作树，本计划 Non-Goals 声明 no commit/push）。
