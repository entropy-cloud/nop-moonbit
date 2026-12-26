---
id: ISS-0021
title: "现有 MoonBit YAML 库不处理合并键、按 YAML 1.2 解析布尔，nop-config 的配置兼容路径未评估"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "PB8：moonbit-community/yaml@0.0.10 四后端无损解析反射规范样例，但 <<: *defaults 被当成普通键 \"<<\"，yes / on 解析为字符串；Java 侧 snakeyaml 按 YAML 1.1 处理两者。nop-compatibility-scope §4.4 要求配置格式（含 YAML 嵌套键展开）一致。"
expected: "nop-config 开工前有用 nop-entropy 语料统计的证据，并明确合并键与 1.1 布尔的处理方案。"
evidence: "报告 §2 PB8；examples/audit_probes/scripts/pb8_yaml_library.sh；发现编号 A-07。"
links: ["docs/roadmaps/nop-kernel-runtime-roadmap.md", "docs/architecture/nop-compatibility-scope.md"]
---
Next action: kernel roadmap nop-config（WI22）开工前先做语料统计与语义对齐探针。

Exited（fixed，2026-12-26）：PB8 事实与语料统计结论（合并键/1.1 布尔零使用，watch-only）登记于 `docs/architecture/nop-compatibility-scope.md` §4.4；原始统计记录 `docs/analysis/2026-12-26-1600-yaml-merge-key-boolean-corpus-stats.md`；kernel roadmap WI22 行按零使用结论更新。载体与证据：`docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md` Phase 3。
