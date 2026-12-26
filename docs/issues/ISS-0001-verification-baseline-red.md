---
id: ISS-0001
title: "文档规定的三条验证门禁当前为红，而 owner 文档仍声明全绿"
status: exited
severity: critical
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "moon fmt --check exit 255（3 个原型包未格式化，Int 被规范化为 Int32）；moon test --target all exit 1（moonback / core-async-http 在 wasm-gc、js 上编译失败）；moon check --deny-warn 只检查默认后端。project-context.md 仍标 freshness fresh，dev guide §7 仍写「本仓库 moon test --target all exit 0」，验证台账仍记四行 exit 0。"
expected: "验证命令表描述的命令在当前工作区真实可用；owner 文档与受保护证据（验证台账）与实测一致；环境前置条件（PostgreSQL）写入 project-context.md。"
evidence: "报告 §2 R1–R3、PA4；examples/audit_probes/run-all.sh 的 R1/R2/R3 探针；PA4 证明：给 examples/web/minimal_http 与 examples/web/http_router_wasm_probe 各加一行 supported_targets 后四后端 check 全部 exit 0，只剩 12 个真库测试失败（pg_crud 9 + graphql_exec 3）；这 12 个测试无门控、无连接超时，端口后面没有数据库时无限挂起；发现编号 V-01 V-02 V-03 V-04 V-05。"
links: ["docs/roadmaps/moonbit-web-framework-roadmap.md", "docs/logs/2026/12-24-web-frameworks.md"]
---
Exited 2026-12-26 via `docs/plans/standalone/2026-12-26-1500-verification-baseline-restore-plan.md`（V-01–V-05 全部修复：两处 `supported_targets`、真库测试 `NOP_PG_LIVE_TESTS=1` 门控、9 个原型包 fmt、验证表/owner 文档同步；全树门禁复跑 `moon check --deny-warn` / `--target all` / `moon fmt --check` / `moon test --target all` 均 exit 0）。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
