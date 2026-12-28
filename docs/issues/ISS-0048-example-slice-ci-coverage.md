# ISS-0048: examples/nop-kernel 零 CI 覆盖

## 状态
open · 2026-12-28 · 来源：WI29 最终开放式审核 F-5

## 问题
examples/nop-kernel（嵌套 moon.work 独立模块）不在根 workspace CI 覆盖内；当前门禁由交付 WI 手动成员级跑（224×4）。up-tree `../../modules/` 成员路径对 modules/ 目录改名/移动脆性（README 已声明）。

## 建议
CI/工作流增加 examples/nop-kernel 成员级 `moon test --target all` 步骤；或在根 moon.work 以条件形态纳入（须保持全树计数语义，评审后定）。

## 载体
本 issue 追踪至自动化覆盖落地。

## 追记（2026-12-28 WI9）
第二实例确认：examples/nop-ai-toolchain（嵌套 workspace 14 members）同样不在根 CI 覆盖内，示例 README 已披露。本 issue 载体覆盖两实例（nop-kernel 与 nop-ai-toolchain）。

## 追记（2026-12-29 WI12）
第三实例确认：examples/nop-service（嵌套 workspace，不入根 moon.work）同样不在根 CI 覆盖内，示例 README 已披露。本 issue 载体扩至三实例（nop-kernel、nop-ai-toolchain、nop-service）。

## 追记（2026-12-29，WI35 开放式审核 F-2）

第 4 个实例：`examples/nop-report/`（nop-engines-formats WI31 嵌套独立 module，143×4 手动门禁，不在根 moon.work）——README 已披露降级；与既有 3 例同形。

## 追记（2026-12-29，WI37 复盘 disposition）

WI35 F-3 的「嵌套 143×4 成员变更后无强制复跑面」并入本 issue 载体（与 CI 缺口同根因：嵌套 workspace 无自动化触发，复跑纯靠交付流程记忆）。本 WI 按授权仅登记不修；自动化覆盖（嵌套 workspace 纳入 CI 或 guard 脚本）仍归本 issue 载体。
