# Lessons Index

Writing convention and structure: follow `docs/age-guides/lesson-writing.md`.

Use this directory for numbered reusable lessons learned from development.

These are not day-by-day notes. They are durable engineering lessons that should help future sessions avoid repeating the same mistake.

Numbered filenames `NN-<short-rule-statement>.md`; when a bug, retrospective, or audit reveals a repeatable pattern, record it here per the guide and consider the promotion ladder.

## Index

| NN | Lesson | Date |
| --- | --- | --- |
| 01 | [verify normative claims with the compiler](01-verify-normative-claims-with-the-compiler.md) | 2026-12-21 |
| 02 | [accept-before-roadmap-tick](02-accept-before-roadmap-tick.md) | 2026-12-23 |
| 03 | [mooncakes coordinate upgrade requires API-break check](03-mooncakes-coordinate-upgrade-api-break-check.md) | 2026-12-24 |
| 04 | [doc paths are written in full](04-doc-paths-are-written-in-full.md) | 2026-12-26 |
| 05 | [MoonBit 工具链暗坑须实证后写入规范](05-moonbit-toolchain-quirks-verify-before-trust.md)（排序确定性/包级门控+拒选语义与计数口径/回执机器语法——回执规则已升格 check-plan-receipt-format guard） | 2026-12-26 |
| 06 | [生成物消费走 derive→embed→assert→gate 四步](06-generated-artifacts-derive-embed-assert-gate.md) | 2026-12-28 |
| 07 | [跨语言 golden 语料只做 verify-only 消费，镜像钉死版本不设第二权威](07-golden-corpus-verify-only-consumer.md) | 2026-12-28 |
| 08 | [重复性批量编辑必须幂等脚本化](08-edits-repeat-must-be-idempotent-scripts.md) | 2026-12-28 |
| 09 | [测试计数与回执卫生——取原始行、写后必验](09-test-counts-and-receipt-hygiene.md)（计数口径已升格 tools/check-test-counts.mjs guard；简报面计数不信/grep 判据意图裁定为 WI12 增补；毛增/净计第四精度为 WI14 增补） | 2026-12-28 |
| 10 | [回执 fixed-point 续期流——执行后再编辑计划面须收敛后提交](10-receipt-fixed-point-renewal-flow.md)（计数/哈希口径已升格 reusable prompt `docs/skills/common/plan-payload-fixed-point-prompt.md`，2026-12-29 WI37 裁决；日志 prose 零字面 hash 为 WI12 增补；不动点恢复侧灾难复原证明为 WI14 增补） | 2026-12-28 |
| 11 | [deps/状态列措辞以 moon.mod×moon.pkg 实测为先——「声明未消费」≠「预留边未声明」](11-deps-cell-wording-follows-probed-declaration.md) | 2026-12-28 |
| 12 | [审核证据取一手实测——上游面/上游语义/基线计数三类二手转述订正](12-evidence-must-be-probed-primary-source.md)（可重放探针产物 WI13 增补；canonical 工具先发现后动手 WI14 增补） | 2026-12-28 |
| 13 | [日志日期组单调递减且同组连续——三振晋级 guard](13-log-date-groups-monotonic-with-guard.md)（已晋级 `tools/check-log-order.mjs`） | 2026-12-28 |
| 14 | [canonical 序合同面禁用平台 sort——包内排序承载字节稳定合同](14-contract-order-faces-no-platform-sort.md) | 2026-12-29 |
| 15 | [分歧表概括句须逐分支实证——「均为/无/全部」形断言先列全分支再落笔](15-divergence-table-claims-verify-per-branch.md) | 2026-12-29 |
| 16 | [phase 数量不是工作分解——每个 phase 必须交付可独立核验的成果](16-phase-count-is-not-work-decomposition.md) | 2026-12-29 |
| 17 | [计划台账整面是机器语法——节名/token/路径集/工作区态全按解析器口径写](17-ledger-machine-grammar-sections-and-paths.md) | 2026-12-30 |
| 18 | [勘误必须回写权威面——只登记在回执里的勘误不是订正](18-errata-must-reach-authority-surfaces.md) | 2026-12-30 |
