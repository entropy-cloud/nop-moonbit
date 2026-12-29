# Lesson 16：phase 数量不是工作分解——每个 phase 必须交付可独立核验的成果

> Date: 2026-12-29
> Severity: medium（方法盲点；同一形状曾进入切片设计与独立审计，全树 161/203 份旧 plan 只有 Phase 1–2）

## 场景 / Scenario

2026-12-29 的 compatibility 切片设计给 10 个计划骨架各写了 4 个 phase，独立 plan-readiness 审计也因“10/10 都是 4 phases，落在 2–6”给 pass。用户指出：此前不少 plan 把开发都集中在一个 phase（“Phase 1 开发、Phase 2 复审 + 收口”），没有用 phase 实现工作分解。复核发现全树 203 份含 Phase 1 的 plan 里 161 份没有 Phase 3；本次 10 个骨架也都是把所有实现放进 Phase 2，其余是 baseline、审核和收口。

## 根因 / Root Cause

- 把阶段数量（2–6）当成了阶段分解的证明，却没有检查每个 phase 是否有独立的、可核验的交付物。
- “基线确认”“审核 + 收口”是流程动作，不是可交付工作片；把它们列成 phase 只增加了数量，没有产生可分段验证的成果。
- 前次独立审计只问“几 phase / 能否起草”，没有问“某个 phase 拿掉后，前一个 phase 是否已经交付了几乎全部结果”。

## 正确做法 / Correct Practice

1. 写 plan 前先把工作切成多个（至少两个）各自有独立输出与 exit evidence 的实质工作 phase，再按需要加 review/finding 修复与收口 phase。常见切法：family/format 组、验收层、可独立观察的外部能力。不要以 count 为目标倒推阶段。
2. 每个 phase 都要写得出“做完这一 phase 后，什么是真的、前一个 phase 还不为真”；写不出就不是工作 phase。仅“读完基线、列清单、确认口径”的 phase 必须把裁定或产物写实，或并入真正的交付 phase。
3. 如果整块工作只能落成“实现 → 复审 → 收口”，说明还没找到中间可验证成果：重新找交付切分，或把 WI/任务拆小；不要给程序性工作贴 phase 标签凑 2–6。
4. 评审必须逐 phase 查实质交付与 exit evidence，再检查数量；发现“唯一实施 phase + 包装 phase”或“纯基线 phase”按 P1 打回。数量合规不是 pass 证据。

## 判定规则 / Decision Rule

**“有 2–6 个 phase”不等于“实现了工作分解”。一个 phase 只有拥有独立的可核验交付物并能单独退出，才计入实质工作 phase；若全部实质工作仍集中在一个 phase，或其余只是 baseline/review/closure 包装，该 plan 不合格（重新切分或拆 WI）。**

## 相关文件 / Related Files

- `docs/age-guides/plan-authoring-and-execution.md` §Plan Size 与 §Template 后的 minimum-shape 段（规则）
- `docs/skills/common/plan-audit-prompt.md` review dimension `phase decomposition`
- `docs/architecture/nop-compatibility-work-slicing.md` §1 / §6 与 10 个切片计划骨架
- `docs/audits/2026/2026-12-29-1549-phase-decomposition-reaudit.md`、`docs/audits/2026/2026-12-29-1554-phase-decomposition-reaudit-round2.md`（首轮 P1 → 二轮 pass）
