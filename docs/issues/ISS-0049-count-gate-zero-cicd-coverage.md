# ISS-0049: tools/check-test-counts.mjs 零 gate 覆盖 + 默认基线过时

## 状态
open · 2026-12-28 · 来源：WI11 最终开放式审核 F-4

## 问题
ISS-0044 晋级产物 tools/check-test-counts.mjs（WI30 落地）本身无任何 gate 覆盖——不在 .github/workflows/check.yml、无 pre-commit；无参默认基线 (1031,992,994,1036) 已过时（现真值 1200,1161,1163,1205）。计数门仍是纯手动——ISS-0044 根因半解。

## 建议
CI 步骤接入（基线取 roadmap 声明值）；或至少将默认基线参数化/更新为当前真值并在交付流程强制调用。与 ISS-0048（示例 CI 缺口）同族——CI 覆盖面整体缺口。

## 载体
本 issue 追踪至 gate 化落地。
