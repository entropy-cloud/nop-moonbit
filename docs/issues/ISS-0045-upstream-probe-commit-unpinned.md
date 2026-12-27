# ISS-0045: 上游保真探针未钉 commit——复验不可复现

## 状态
open · 2026-12-28 · 来源：WI11 阶段 1 开放式审核 F-4（ISS-0013 族复发）

## 问题
WI1-WI11 各 module README/INV 的上游保真探针与审核报告（含 WI9 深度审核）引用共享漂移 worktree `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`，均未记录 pinnedCommit。该 worktree HEAD 已实动（74cb4db6→5b0e96ca，WI25 曾因此触发 inventory-check）。WI11 审计者当场复验探针文件存在且匹配（PageRank.java damping=0.85 等），但对该移动目标的历史复验不可复现。

## 影响
保真声明的时间锚缺失：未来审计无法证明「探针时点」的源码形态；上游 rebase/force-push 会静默改变对账基准。

## 建议
1. 后续 WI 的探针引用补 `<worktree-path>@<commit>` 形（历史 module 在触及同文件时补钉）。
2. 长期：pin 固定只读快照路径或在 docs/registries/ 登记 probe→commit 映射。

## 载体
ISS-0013（漂移 worktree）族登记；不阻塞已交付面（WI11 已当场复验匹配）。
