# Lesson 12: 审核证据取一手实测——上游面 / 上游语义 / 基线计数三类二手转述订正

> Date: 2026-12-28
> Severity: medium（二手证据入档后会被后续会话当作事实复用）

## Problem Context

nop-data-service roadmap 三处审核/记录把「转述」当证据，独立复核逐一订正：

1. **上游面误记**（WI4 复审订正）：记录面引用上游 `InMemoryDbMeta`/`IDbMeta` 作为内存元信息载体先例——对 pin commit 全仓 `git ls-tree` + grep 实测**不存在**；内存构造即 `DataBaseMeta` 直接装配。
2. **上游语义转述失真**（WI4 isUselessDiff 裁决）：lead 摘要称 comment-only 变更是「无用差」；对上游 `OrmModelDiffer`/`isUselessDiff` 逐句对读实语义 = **列维度 comment-only 是有用差**（仅 name/stdDataType 过滤 + displayName/comment 互斥消解），按代码落地并 README 登记。
3. **基线误跑**（WI2）：计数基线在成员未就绪的误跑状态下取得；先逐包 delta 归因对账，再重新钉定基线，误跑值未进入任何门禁。

## Why It Looked Plausible

lead 摘要、上一会话记录、计划转述在语感上都「像真的」；复核成本（grep/逐句对读/重跑 tail 行）看似可省。

## Correct Decision Rule

**凡「上游有什么 / 上游语义是什么 / 基线是多少」的断言，证据必须是当次一手实测——存在性用 `git ls-tree`/grep 对 pin commit 探针（ISS-0045 形），语义逐句对读源文件行号，计数取 `moon test` 原始 tail 行。禁止从 lead 摘要、计划转述或记忆转写。**与 lesson 01（编译器实证）同族：本条把「实证后写入」规则扩展到上游代码库与计数基线面；计数面细则见 lesson 09。

**增补（2026-12-30 WI13，三振复发 ISS-0013 → ISS-0045 → WI12 F-1）**：**证伪/探针型结论在冻结进审计报告/计划/bug note 之前，必须附可执行（可重放）的探针产物**——临时测试实跑 RAW 输出、对 pin commit 的直读命令与行号、逐行边界表——原样粘贴进结论所在的记录面；仅写「已验证」「经直读确认」而无可重放产物即 weak proof。WI12 F-1 反例：convert「首 dot 语义」结论以三方转述冻结（审计执行探针 + 独立精读 + closure 手工推导均在案但未随结论落盘），致使 WI12 报告「两侧非空 ⇔ parts.length==2」的 JS split 等价误判进入计划初审稿——评审 round-1 以 oracle xlib :31-39 直读证伪，空侧计入、退化反向名 oracle 仍生成。结论若不可重放，其真值不可审计。

**增补（2026-12-31 WI14，WI11 F-A1 先例）：机械任务的工具/约定本身也是待探针的一手事实——先发现仓库 canonical 工具，再动手，禁止自创约定冒充权威**。凡哈希计算、计数对账、回执生成这类有机器权威面的任务，落笔前先探针仓库是否已有 canonical 工具/算法（`tools/` 目录、既有计划回执句式、AGENTS 路由表）；自创约定（自拟哈希截断、手算口径）产出的值即使真值无误也不可复现、不可审计，回执即失真。WI11 F-A1 反例：executor 未发现 `tools/commit-plan.mjs` canonical snapshot 算法而自创约定，proof hash 不可复现判 needs-fixes，按 canonical 算法重锚才收口（WI11 计划 `## Closure Findings` F-A1 行在案）。本条与上文三类二手转述订正同族：自创约定是「把自己当一手源」的第四变体。lesson 10/17 承载 canonical 工具的**使用**语法（收敛环/解析器口径），不承载「先探针发现 canonical 工具」这一前置纪律——本增补不与其重复。

## Preventive Checklist

- 审计报告中任何上游类名/文件断言，落笔前先对 pin commit 跑存在性探针。
- 「按摘要裁决」禁止：语义裁决必须给出上游源文件 + 行号。
- 基线计数写入门禁前先跑逐包 delta 分解，归因不了的差值不钉定。

## Related Files / Docs

`docs/lessons/01-verify-normative-claims-with-the-compiler.md`、`docs/lessons/09-test-counts-and-receipt-hygiene.md`、WI4/WI2 计划与日志（证据在案）。
