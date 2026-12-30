# Lesson 18: 勘误必须回写权威面——只登记在回执里的勘误不是订正

> Date: 2026-12-30
> Severity: medium（stale 计数/结论在 normative 权威面存活多轮，被后续会话当事实复用）

## Problem Context

nop-engine-compat 链条中「勘误」两度复发为**只登记不回写**：WI15 closure 回执已登记「PDFBox 计数 22→21」勘误（WI15 计划 `## Closure` accepted 行，`docs/plans/nop-engine-compat/2026-12-30-10700-wi15-pdf-svg-markdown-missing-module-boundary-compat-plan.md:179`），但 owner doc §7 探针段与四态表 channel-gap 行保留 22 直至 WI13 F-2 才回写（`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md:163/:186` 现态 21 + 行尾勘误指针；回写指令 WI13 计划 :74-76）；同批 commonmark 5→6 勘误同形（owner doc :165/:188 现态 6）。WI12 开放式审核报告 F-2 的 stale 面清单又误列 `nop-compat/runner/support-matrix.json`「22 main java」（grep=0 实证矩阵无此串；冻结审计不回改，勘误行落 WI13 收口日志）。

## Initial Judgment

勘误登记在 closure 回执/日志里就算完成——「已登记」即「已订正」；owner doc 的修正可以留待下次触碰该文件时顺手做。

## Why It Looked Plausible

- 回执/日志确实是勘误的**发现源**（erratum 通道），写在那里看似已尽记录义务。
- owner doc 是 normative 面，随手改有敬畏感；「下次改到那段时再修」符合最小 diff 直觉。
- lesson 17 规则 6 确实规定 delivered 计划体不改写、真相走 erratum——容易被误读成「erratum 登记到回执即终结」。

## Why It Was Wrong

- one-fact-one-surface 点名的**权威面**只有一个：勘误的事实落点在 owner doc/note，不在回执。回执里的勘误行只证明「发现过」，不改变权威面仍在传播 stale 值的事实。
- lesson 17 规则 6 承载的是 erratum **通道**（冻结面不可直改、真相登记在哪），不承载「权威面必须被同批回写或显式 deferred + 指针」这一**义务**——通道与义务是两个事实面。
- stale 权威面有真实代价：WI12 报告 F-2 正是读到未回写的 22 才展开审计，且其 stale 清单自身又误列矩阵面（grep=0）——不回写导致后续会话在 stale 值上继续消耗审计成本。

## Decisive Evidence

- WI15 closure accepted 行勘误登记（WI15 计划 :179「PDFBox 计数 22→21 …随交付以勘误注记承载」）与 owner doc §7 残留 22 并存，直至 WI13 F-2 回写（WI13 计划 :74-76 三条 Fix 行 + owner doc :163/:165/:186/:188 现态）。
- WI12 报告 F-2 清单误列 support-matrix.json：`grep -c "22 main java" nop-compat/runner/support-matrix.json` = 0（WI13 计划 :18 边界裁决修正记录 verbatim 在案）。
- WI13 回写后矩阵**零编辑**仍过 `check-support-matrix` 3 参门禁——证明「勘误回写」与「冻结面零触碰」不冲突。

## Correct Decision Rule

**写勘误时，同批决定并执行它的权威面落点：要么当批回写 one-fact-one-surface 点名的权威面（normative owner doc/note 未冻结时），要么显式记「deferred + 实名 carrier 指针」（冻结面/无载体时，指向下一个能改它的计划或变更轮）。只落在回执/日志里的勘误行不构成订正；「下次顺手改」不是 carrier。**

## Preventive Checklist

- 勘误落笔前先答两问：权威面是哪个文件哪几行？本批改得到吗（未冻结 → 直接回写；冻结 → deferred + carrier 指针）。
- 回执里的勘误行必须携带权威面落点指针（「勘误已回写 owner doc :N」或「deferred：carrier=<计划/变更轮>」），二者必居其一。
- 声称「已回写」后 grep 权威面验证 stale 值清零（lesson 09 规则 2 写后必验同批适用）。
- 本族已两度复发（WI15、WI12）；再复发时按 AGENTS 规则 9 晋级——方向是 erratum 落点检查进 change-handoff-checklist 或 guard，不是第四条 lesson。

## 正面先例（nop-model-compat WI11 2026-12-31，WI12 复盘增补）

本规则在本 roadmap 的三次 roadmap-surface 权威面裁定均当批回写落位，为「通道与义务同批兑现」的正面形：OA-1 登记≠覆盖裁定落 roadmap Cross-Cutting 行（权威面 = roadmap，非回执）；OA-4 prompt 74/xlib 87 改判勘误锚落 roadmap Cross-Cutting（冻结裁定表本体不回改，锚行承载勘误）；OA-5 xjs eval successor 注销注记落 roadmap Cross-Cutting + issue 落 `docs/issues/`。三例均「勘误发现面（审核回执）→ 权威面落点当批同批决定并执行」。

## Related Files / Docs

`docs/lessons/17-ledger-machine-grammar-sections-and-paths.md`（规则 6 erratum 通道——通道面 dedup 依据）、`docs/lessons/09-test-counts-and-receipt-hygiene.md`（写后必验）、`docs/lessons/12-evidence-must-be-probed-primary-source.md`（一手实测）、WI15 计划 `## Closure` :179、WI13 计划 Current Baseline F-2 段与 Phase 1 Fix :74-76、WI12 审核报告 `docs/audits/2026/2026-12-30-2245-engine-compat-open-audit.md` :31（冻结，只引用）。
