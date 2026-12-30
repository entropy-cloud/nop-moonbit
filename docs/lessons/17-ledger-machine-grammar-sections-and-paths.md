# Lesson 17: 计划台账整面是机器语法——节名/token/路径集/工作区态全按解析器口径写

> Date: 2026-12-30
> Severity: medium（违者 plan-status/commit-plan 直接拒收，交付回执反复返工）

## Problem Context

nop-dsl-compat WI6–WI13 交付链中，回执/载荷面的「写成人话、机器自己能懂」假设三振复发：receipt 节内预写占位语法行被解析为 malformed；Closure accepted 行夹带 `findings=` 字面 token 被判非法；结论行写在 receipt 节外不被扫描；`payload=`/`ownership=whole-files` 用中文化写法（`载荷=`/`全文件归属=`）拒收；ledger 节名用中文（`## 验证`）不被扫描（要求 canonical 英文节名 `## Verification`/`## Closure`）；`- Executor:` 行加括注或重复多条破坏配对；base hash 截断形（短 sha）拒收；staged/unstaged 混合工作区态下 snapshot 不可复算；交付路径集与 proof `paths=[...]` 不恰等即 payload 失配。

## Initial Judgment

回执与结论是给人读的记录，节名/措辞中英混排、占位行先写后填、路径集「大致覆盖」即可——解析器应当容错。

## Why It Looked Plausible

- lesson 05 已载「回执行是机器语法」，容易误以为该面已被 lesson 05 + guard 全覆盖，无需再记。
- 单看每条都像措辞细节，不构成「模式」；只有跨 WI 反复红在 pre-commit / plan-check 才显形。

## Why It Was Wrong

- lesson 05 的覆盖面仅是 **review conclusion 行形态**（且已升格 `tools/check-plan-receipt-format.mjs`，该面明文「不再新增 lesson」）；ledger 的机器解析面远大于此：`plan-status.mjs`/`commit-plan.mjs` 解析的是**整份计划**——canonical 英文节名定位、豁免行 token、`- Executor:` 单条裸行配对、base 全长 sha、工作区 git 态、路径集恰等。
- lesson 09 的面是计数+写后必验，lesson 10 的面是 payload 自指收敛流——均不承载「节名/token/路径集/工作区态」这一事实面。

## Decisive Evidence

- 本 goal 内三振记录：WI12 报告「receipt 节内占位语法行 malformed」、WI13 修复计划 Closure 行 `findings=` 拒收（ruling 7 明文禁 token）、WI6–WI13 计划回执均以 `payload=`/`ownership=whole-files` 字面英文 token + 全长 base sha + paths 恰等通过（回执实例见各计划 `## Verification`）。
- guard 口径实读：`tools/check-plan-receipt-format.mjs` 扫描的是 review conclusion 行形态（2026-12-30 实跑 215 plans / 0 malformed），节名与路径集不在其扫描域——面外部分只能靠本 lesson 的写法规则承载。

## Correct Decision Rule

**写 ledger/回执前，先按解析器口径写，再按人读口径润色，顺序不可反：**

1. 节名用 canonical 英文（`## Verification`、`## Closure`、`## Execution`、`## Draft Review Record`）——中文节名不被扫描。
2. receipt 节内**不预写任何占位语法行**（`- pass …`/`- dispatch audit …`/`- accepted …` 只在真实值就绪时落，占位即 malformed）；结论行只写在对应 receipt 节内。
3. `payload=`、`ownership=whole-files`、`base=`、`exit=` 是字面英文 token，禁中文化改写；Closure accepted 行禁 `findings=` token。
4. `- Executor:` 全计划恰一条、单行裸形（无括注）；base hash 全长 `[0-9a-f]{64}`，禁截断。
5. snapshot 前工作区必须单一态（全 staged 或全 unstaged），交付路径集与 proof `paths=[...]` **恰等**（多列、漏列都失配）。
6. delivered 计划体发现失真**不改写**（回执已冻结、payload 不可重放）——真相走 erratum：登记在后续计划的 Execution/记录面，原计划体保持字节不动。

## Preventive Checklist

- 回执落盘前逐条对照本规则 1–5，`plan-status --check` + `commit-plan --snapshot` 双跑复现后才提交。
- 任何「顺手改一下已交付计划的措辞」冲动 = erratum 通道，不直改。
- 若本族再复发 ≥2 次，晋升方向是扩展 `check-plan-receipt-format.mjs` 扫描域（节名/路径集/Executor 行），不是第四条 lesson。

## Related Files / Docs

`docs/lessons/05-moonbit-toolchain-quirks-verify-before-trust.md`（review 行形态 + guard 晋级）、`docs/lessons/09-test-counts-and-receipt-hygiene.md`（计数/token 纯度）、`docs/lessons/10-receipt-fixed-point-renewal-flow.md`（豁免面与收敛环）、`tools/plan-status.mjs`、`tools/commit-plan.mjs`、`tools/check-plan-receipt-format.mjs`、nop-dsl-compat WI6–WI14 计划回执（先例行号：WI13 计划 `## Closure` ruling 7 形、WI14 计划 Coordinator rulings 4/6/7）。
