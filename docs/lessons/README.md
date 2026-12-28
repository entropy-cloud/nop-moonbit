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
| 09 | [测试计数与回执卫生——取原始行、写后必验](09-test-counts-and-receipt-hygiene.md)（计数口径已升格 tools/check-test-counts.mjs guard） | 2026-12-28 |
| 10 | [回执 fixed-point 续期流——执行后再编辑计划面须收敛后提交](10-receipt-fixed-point-renewal-flow.md) | 2026-12-28 |
