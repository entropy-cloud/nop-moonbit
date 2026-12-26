---
id: ISS-0042
title: "CI workflow 从未在任何 GitHub runner 真跑过，首个真实 CI run 无验证 carrier"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/audits/2026/2026-12-26-2230-wi12-stage1-open-audit.md
  captured_at: 2026-12-26T22:30:00+08:00
observed: "仓库无 git remote（`git remote -v` 为空），`.github/workflows/check.yml` 与 `publish.yml` 从未在真实 GitHub runner 执行；本机全绿（moon 0.1.20261207）不覆盖 fresh-runner 环境差异：toolchain 安装步骤（setup-moonbit@04293a8a pinned）、`moon test --target all` 在 macos-latest 的 native/js/wasm runtimes、时长与缓存缺失。ISS-0024 已把「CI 激活（建 remote）」裁决为人工决策（exited, deferred），但首个真实 CI run 的冒烟验证没有任何 WI/issue 承接——WI3 已勾选收口（口径=workflow 落盘 + YAML 解析 + 步骤本机实跑），WI19 只管 publish dry-run。"
expected: "remote 建立后的首个 push/PR 上，check.yml 双 job 全绿的实测记录落盘（含 macos matrix），作为 CI 基线的首run证据。"
evidence: "WI12 开放式审核 G-3；`git remote -v` 空；WI3 plan 验证口径、WI19 行文本（不含 CI 首run项）。"
links: [".github/workflows/check.yml", ".github/workflows/publish.yml", "docs/issues/ISS-0024-ci-never-runs.md"]
---
Next action: remote 落地（人工决策）后的首个 push 上跑通 check.yml 并把双 OS 结果记入当日 log 或 WI19 复核记录；在此之前本 issue 保持 open，不阻塞交付。

注记（O-4，WI22 开放式审核 → WI23 落盘）：fresh CI runner 需在运行时从 mooncakes.io 在线拉取全部外部 registry pin（根 module 的 6 个外部依赖，`.mooncakes/` 不入库、workflow 无 cache 步）；reopen 核对面据此扩入「registry 可达性 / pin 未被 yank / mooncakes 故障」这一网络前提。

Disposition: (open)
