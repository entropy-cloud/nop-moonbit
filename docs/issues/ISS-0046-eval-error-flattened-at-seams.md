# ISS-0046: eval 接缝 EvalError 字符串化——下游丧失判别力

## 状态
open · 2026-12-28 · 来源：WI19 阶段 2 开放式审核 F-4（docs/audits/2026/2026-12-28-1500-wi19-stage2-open-audit.md）

## 问题
nop-xpl 与 nop-xpath 的求值接缝均将 nop-xlang 类型化 `EvalError`（EUndefinedVar/EBadOperand 等变体）经文本 helper 展平为字符串承载（xpl PEval、xpath PEval），下游调用方无法按变体判别（如区分「变量未定义」与「操作数不良」做不同恢复策略）。

## 影响
错误恢复/诊断精度降级；非正确性问题（错误仍 fail-loud 不丢失）。

## 建议
后续触及两接缝时改承载类型化变体（suberror 嵌套或变体映射），与 nop-core error 谱系对齐；不专项返工。
