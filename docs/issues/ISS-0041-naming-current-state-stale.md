---
id: ISS-0041
title: "naming-and-packaging §8「本仓库现状」滞后于已提升的 6 个 workspace 成员（ISS-0005 同型复发）"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/audits/2026/2026-12-26-2230-wi12-stage1-open-audit.md
  captured_at: 2026-12-26T22:30:00+08:00
observed: "owner doc `docs/architecture/nop-moonbit-naming-and-packaging.md` §8 现状行仍写 members `[\".\", \"modules/nop-core\"]`、`modules/nop-core/` 为空脚手架（`src/value`、`src/error` 空包，待 WI4 提升）；live tree 为 7 成员 workspace（根 + nop-core/eql/delta/state-machine/mqtt-codec/graphql-schema，全部已提升），nop-core 两子包各 10/7 测试。WI2 曾同步过该行（docs/logs/2026/12-26.md WI2 条目），WI4–WI9 的六次提升均未回写。"
expected: "owner doc 现状行描述当前已提交的 workspace 与成员状态（§8 行 + §4.5/§5 相关现状句逐句核对）。"
evidence: "WI12 开放式审核 G-1；naming §8 末行原文 vs `cat moon.work`、`ls modules/`、WI4–WI9 receipts。"
links: ["docs/architecture/nop-moonbit-naming-and-packaging.md", "docs/issues/ISS-0005-owner-docs-stale-vs-code.md"]
---
Next action: 一个文档同步切片内更新 §8 现状行；同一编辑内核对 §4.5/§5/§7 其余现状句（guard 现状、repository="" 裁决、moon.work members）。复发模式（交付后 owner-doc 现状句回写无 hook）按 lesson promotion ladder 记入 watch-list，暂不新立 lesson。

Disposition: exited（WI13 修复切片：§8 现状行已同步 7 成员 workspace 与已提升口径；同编辑核对 §4.5/§5/§7 其余现状句无残留——`无 moon.work`/`待提升`/`未运行该脚本` 类声明 grep 全零；WI3 已修 §4.5 两句、WI1 已修 §7 许可证行）
