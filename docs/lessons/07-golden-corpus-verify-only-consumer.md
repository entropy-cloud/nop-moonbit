# Lesson 07 — 跨语言 golden 语料只做 verify-only 消费，镜像钉死版本不设第二权威

> Date: 2026-12-28
> Severity: medium（双权威语料必然漂移；消费方写路径必然侵蚀 oracle 身份）

## 场景 / Scenario

nop-compat adapter/runner 把 Java 侧（Nop 官方仓）录制并冻结的 220-case golden 语料当作比对基准：MoonBit 侧代码只读消费语料（digest 以 `check-digest-consistency.mjs` 守卫门禁所指 live digest 为准（随 Nop 侧 SemVer 升版换钉演进，不在此钉死具体值）），本仓持有只读镜像并在仓库文档钉死「canonical 在 Nop 分支 `feat/nop-compat-migration`，本仓不做第二权威」；凡涉及写回语料的改动一律回到 Nop 侧分支录制/审核后重新镜像。

## 根因 / Root Cause

跨语言比对的两个经典歧途：① 在消费方仓里「顺手修正」语料——语料一旦有两个可写副本，digest 锁定失效，比对结论的 oracle 身份悬空；② 消费方代码从 verify（读 expected → 比对）滑向 record（写 expected）——同一份代码既出题又判卷，测试退化为自证。

## 正确做法 / Correct Practice

- 消费方仓对 golden 语料**只读**：adapter/runner 仅实现 load + compare 面；record 面只存在于权威仓（此处为 Nop Java 侧 recorder）。
- 镜像纪律：镜像注明来源 commit/digest；同步 = 重新录制 + digest 变更走守卫脚本族（lesson 06），不在镜像上就地编辑。
- 版本钉死：消费方测试与文档引用固定版本的 digest/tag，不追浮动的 `master`；权威分支未合并时在 owner doc 声明 canonical 位置与重开条件。
- 消费方对语料的任何「发现的问题」走 issue/上游反馈，不改本地副本。

## 判定规则 / Decision Rule

**接到 golden 语料/fixture 消费需求时，先声明权威在哪一侧、本仓是否只读；只要存在「两处都能改语料」的路径，先砍掉一条再写代码。评审时问：这份 expected 由谁录制、能否被本仓代码改写？**

## 相关文件 / Related Files

`docs/architecture/nop-compat-suite.md`（owner §2/§3）、`nop-compat/recorder/`（record 面的唯一载体）、`nop-compat/MIGRATION.md`、`docs/issues/`（ISS-0043 原型/发布 module 残留重复归档待人类裁决——与本教训非同一主题，语料差异走 issue/上游通道，不另设编号 issue）。
