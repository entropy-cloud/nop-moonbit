# Lesson 06 — 生成物消费走 derive→embed→assert→gate 四步（derive-embed-assert-gate）

> Date: 2026-12-28
> Severity: medium（绕过任何一步都会让「生成物」退化为可漂移的手工数据）

## 场景 / Scenario

nop-compat-suite（WI1–WI25）把 220-case 语料与 support-matrix 消费进 MoonBit runner：`embed-suite.mjs` 从语料目录生成 `runner/registry_generated.mbt`（生成文件头带 `suiteDigest`），runner 只读消费该表，测试断言 `suite_version` 与嵌入 digest，工具链侧另有 guard 脚本族（`validate-suite.mjs` / `check-inventory.mjs` / `check-support-matrix.mjs` / `check-digest-consistency.mjs`，各带自测）守卫语料、清单、矩阵与 digest 链。

## 根因 / Root Cause

（反面模式）生成物一旦被当作普通源码手工补丁，或者生成时没有同时写入可校验指纹、消费时没有断言指纹、CI 没有独立 gate 复核，四处漂移（语料 / 生成文件 / 消费方 / 文档引用）就不会在同一处暴露——WI22–WI24 的审计失败集中出现在「digest 链一处漏改」正是这一模式的成本证据。

## 正确做法 / Correct Practice

任何「外部数据 → 编译进产物」的消费都按四步落地，缺一即视为未完成：

1. **derive**：确定性生成器从唯一权威源生成源码（输出字典序确定、生成文件头声明 `Generated … — DO NOT EDIT`，改数据必须重生成、永不手编）。
2. **embed**：生成器把可校验指纹（digest）与版本一并写进表里，指纹算法冻结在 schema 并注明「FROZEN」。
3. **assert**：消费方测试断言指纹与版本（`assert_eq(registry.suite_digest, "<live-digest>")`，占位符——实际值以 `check-digest-consistency.mjs` 守卫门禁所指 live digest 为准），生成器自测断言自身与权威校验器的 digest 实现逐位同步。
4. **gate**：独立脚本（非测试进程）在 CI/收尾复跑同一校验并对漂移非零退出；digest 链上的每个引用点（suite.json、registry、测试、文档、tag）由 `check-digest-consistency.mjs` 一类脚本比对，不靠人记忆同步。

## 判定规则 / Decision Rule

**引入任何生成式嵌入物时，四步各找一个具体载体（生成器/指纹/断言/守卫脚本）再动手；评审时问「指纹在哪一步被谁断言、漂移时哪条命令非零退出」——答不出即未完成。**
展开范例与 guard 脚本清单见 `docs/moonbit-guide/03-engineering/testing.md` 生成物嵌入节与 `docs/architecture/nop-compat-suite.md`。

## 相关文件 / Related Files

`nop-compat/tools/embed-suite.mjs`、`nop-compat/runner/registry_generated.mbt`、`nop-compat/runner/runner_tests.mbt`、`nop-compat/tools/check-digest-consistency.mjs`、lessons 05（回执 guard 升格先例）。
