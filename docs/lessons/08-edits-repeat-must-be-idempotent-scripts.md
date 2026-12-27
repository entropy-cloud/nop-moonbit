# Lesson 08 — 重复性批量编辑必须幂等脚本化（string-replace 误伤与漏改的根治）

> Date: 2026-12-28
> Severity: medium（WI16/WI22/WI24 三轮复发的编辑事故族）

## 场景 / Scenario

nop-compat-suite WI16（digest 链多点替换）、WI22（roadmap 现行化改写）、WI24（F-1..F-5 跨文件修复）连续出现同一族事故：一次手工/半自动编辑要么把替换串打在**内联提及**上（如一个恰好与节名同名的句子被当成节名改掉），要么在多点 digest 链上漏改一处，下一轮审计以 finding 形式返工。

## 根因 / Root Cause

- 文本字符串替换不做上下文/次数约束：`replace(old, new)` 全局替换会把行内提及（inline mention）也命中；锚点选得太短时替换点不唯一。
- 「我记得还有一处」式多点同步编辑：多点引用链靠记忆维护，必然漏改。
- 编辑完成后只凭过程叙述宣称完成，不做机器可核验的定点复查。

## 正确做法 / Correct Practice

1. **锚点唯一化**：替换锚点带足上下文（整行/整段），或在脚本里断言 `count(old) === expectedCount` 后再替换；命中数不符即中止，不静默继续。
2. **幂等可重放**：编辑写成脚本时以「终态描述」表达（存在性断言 + 写终态），重跑结果不变；不写「再做一次 X」式的增量操作。
3. **定点复查（fixed-point verification）**：编辑后用独立探针验证终态——目标串存在/不存在、digest/计数不变量成立（如本 WI：语料 digest 恒等 + moon test 计数不回退），而不是重读编辑过程。
4. **多点引用链变更交守卫脚本**：凡 ≥3 处必须同步的引用（digest 链、路径链），交 `check-digest-consistency.mjs` 一类常驻脚本比对（lesson 06 的 gate 步），不再人肉同步。

## 判定规则 / Decision Rule

**第 2 次做同类批量编辑时停手改脚本：锚点必须带唯一性断言、操作必须幂等、终态必须有独立探针验证。评审时问：重放一遍这个编辑，结果会变吗？哪条命令能证明漏改不存在？**

## 相关文件 / Related Files

`docs/logs/2026/12-27.md`（WI22/WI24 编辑事故条目）、`docs/audits/2026/2026-12-27-2600-wi23-final-open-audit.md`（F-2 漏改面证据）、`nop-compat/tools/check-digest-consistency.mjs`（WI24 F-7 常驻 gate）、lesson 06。
