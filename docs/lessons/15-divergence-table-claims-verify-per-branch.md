# Lesson 15: 分歧表概括句须逐分支实证——「均为/无/全部」形断言先列全分支再落笔

> Date: 2026-12-29
> Severity: medium（文档断言被实测证伪，四振复发）

## 场景 / Scenario

module README「保真/降级分歧表」的概括断言四度被审计探针证伪：WI20（datav NaN fail-silent 面）、WI21（credential W11 创建路径「闭面」表述切宿主矛盾）、WI33（datav「无 fail-silent 值错误」被 `1e-2`→100.0 探针证伪）、WI35（datav 行②「以上均为接受面放宽」被指数 Int32 回绕 `1e±2147483648`→1.0 探针证伪——WI34 esign 修复自身引入第二回绕面）。见 `docs/audits/2026/` WI20/21/33/35 各报告 F-1。

## 根因 / Root Cause

- 概括句在写句时只覆盖了当时探过的分支；后续修复/新边界（如 WI34 esign 取反引入 `Int32::MIN` 回绕）落在句外即成假断言。
- 「均为/无/全部」是全称量词，任何一个未实测分支都能证伪它，而写作者通常只验证了典型分支。

## 正确做法 / Correct Practice

1. 写断言前先列全分支清单（每个接受面/拒绝面/边界值一行），逐分支给出实测证据行（探针输出或测试名），有缺口即不写全称句。
2. WI36 兑现形：分歧行改为逐分支定性（「②④ fail-silent 已修复/①③ 接受面放宽」），不写「以上均为」。
3. 每次修改该面的代码（尤其修复类）后，重读本面 README 断言行——修复引入的新边界是证伪高发点（WI34→WI35 即此形）。

## 判定规则 / Decision Rule

任何 README/分歧表断言含「均为/无/全部/不存在」形全称量词时：先枚举分支、逐分支挂证据，再落笔；枚举不完整就用限定词写已证分支（「分支 X 已修复，分支 Y 为接受面」）。审计侧对称规则：全称句是优先证伪采样目标。

## Related Files / Docs

- `docs/audits/2026/2026-12-29-0500-wi35-engines-formats-final-open-audit.md`（第 4 振 + 候选登记）
- `docs/lessons/01-verify-normative-claims-with-the-compiler.md`（编译器面同族规则；本条覆盖运行期探针面）
- `docs/lessons/12-evidence-must-be-probed-primary-source.md`（证据取一手实测）
