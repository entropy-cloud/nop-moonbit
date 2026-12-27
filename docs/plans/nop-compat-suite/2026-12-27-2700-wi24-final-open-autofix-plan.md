---
status: active
mission: nop-compat-suite
work-item: M6-WI24
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, ci-report-fixture, inventory-check, age-docs, plan-check, digest-consistency]
---

# 2026-12-27-2700-wi24-final-open-autofix-plan 按最终开放审核报告自动修复

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M6-WI24；消费冻结报告 `docs/audits/2026/2026-12-27-2600-wi23-final-open-audit.md`（F-1/F-2/F-3 P2 + F-4/F-5 P3 + F-7 裁决）；先例：WI18/WI22 修复型流程
> Related: 审计面两仓——F-3 在 Nop 分支 worktree 提交（专用分支纪律，master 零接触）

## Current Baseline

- suite digest `df0e242a…` @ pin 74cb4db6；canonical Nop 分支 feat/nop-compat-migration @ d9323957；本仓镜像只读；tag `nop-compat-v1.0.0` @ 23cddc2b 仍锚旧语料（F-1）。
- 待修（WI23 报告）：F-1 tag/§7 双 digest 失锚；F-2 owner §2 canonical 行 295db82da5×df0e242a 拼接态；F-3 Nop 分支 docs-for-ai（module-groups 行 + 03-modules stub）旧 digest；F-4 MIGRATION.md 3× 旧 digest；F-5 WI21 计划 Verification 模板行 ×2 残留；F-7 裁决：建 digest/pin/branch 引用一致性检查脚本。

## Goals

- **F-1（tag 重锚）**：suite corpus 语料自 WI19 冻结后经两次 F5 清单再生（元数据级：inventory sha256/pinnedCommit）——SemVer 判定按 owner §7（patch=元数据）：suiteVersion 保持 1.0.0，**tag 移动**至当前交付 HEAD（`git tag -f nop-compat-v1.0.0 <new>`，消费口径 = tag 锚定当前唯一 digest `df0e242a…`），owner §7 与 nop-compat/README 同步声明 tag 已重锚 + 历史锚点记录于日志。
- **F-2（owner §2 纠正）**：canonical 行改为分支 @ d9323957（真实状态，与 README/roadmap/根 README 一致）。
- **F-3（Nop 分支 docs 同步）**：Nop 分支 worktree 提交一修：module-groups 行 + 03-modules/nop-compat.md stub 的 digest 3b07d385… → df0e242a…（+ pinnedCommit 74cb4db6 口径）；不 push、master 零接触。
- **F-4**：MIGRATION.md 3× 旧 digest → df0e242a…（含 WI21 F-5 豁免前提注记更新：切换门裁决注记顺带补上）。
- **F-5**：WI21 计划 Verification 模板行重复 ×2 删除（冻结面残留清理——只删重复的模板说明行，不动任何回执行）。
- **F-7（一致性检查脚本）**：新增 `nop-compat/tools/check-digest-consistency.mjs`（+ 自测）：扫描 owner §2/§7、两 README、roadmap、MIGRATION.md、module-groups 行（Nop 侧文件路径注入）中的 digest/pin/branch-token 引用，断言 live digest/pin 唯一、旧值仅存历史记录面（显式豁免清单）；gate key `digest-consistency` 纳入 verify。
- 复审回执（独立 reverifier）→ 闭环审计 → 交付；220 case/零行为变化（语料字节不动，digest 恒 `df0e242a…`）。

## Non-Goals

- F-6（WI16/18 遗留豁免）不修；nop-compat-nop Java 化；CI remote；Nop master。

## Task Route

- Type: `implementation`（文档/tag/清理 + 新检查工具）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs && node --test nop-compat/tools/check-inventory.test.mjs && node --test nop-compat/tools/check-support-matrix.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `ci-report-fixture` | `bash nop-compat/tools/ci-report.sh`（+ `--self-test`） |
| `inventory-check` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json`（漂移 exit 3 = 守卫正确行为，scoped 记录） |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs`（新） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-2700-wi24-final-open-autofix-plan.md` |

## Phase 1 — 修复落地（本仓 + Nop 分支）

Targets: tag 重锚, `docs/architecture/nop-compat-suite.md`, `nop-compat/README.md`, `nop-compat/MIGRATION.md`, `docs/plans/nop-compat-suite/2026-12-27-2400-wi21-final-deep-audit-plan.md`, `nop-compat/tools/check-digest-consistency.mjs` (+ .test.mjs), Nop 分支 docs-for-ai 两文件, 本计划

- [x] Fix: F-1 tag 重锚 + §7 声明；F-2 owner §2 行纠正；F-3 Nop 分支 docs digest 同步（分支提交）；F-4 MIGRATION.md digest 更新 + 切换门注记；F-5 WI21 计划模板行去重；F-7 一致性检查脚本 + 自测。
- [x] Proof: `digest-consistency` exit 0（旧值仅历史面）；tag 指向验证；Nop 分支提交在案 master 零接触；门禁（moon ×2/fmt/test-all/validate-suite+自测/recorder/ci-report/inventory-check scoped）exit 0。

Exit Criteria:

- [x] 六项修复落地；`digest-consistency` 绿；Nop 分支提交在案。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-27.md`, 本计划

- [x] 独立复审逐项（六修 + digest-consistency 实跑 + 门禁复跑 + 双仓面复核）→ 复审回执；计划回执；日志一节。
- [x] Proof: 门禁全绿；复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> exec-wi24cs-1-<n> exit=0` 行；守卫类如实 `- fail` + 说明）

- pass digest-consistency exec-wi24cs-1-1 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - `node nop-compat/tools/check-digest-consistency.mjs` exit 0（all digest/pin/branch references consistent）；开发过程中曾如实 exit 1 两次（Nop 侧 F-3 修复前旧 digest ×2、F-3 提交后 canonical 分支引用未跟新 HEAD）——均为守卫按设计拦截，修复后转绿。
- pass moon-check exec-wi24cs-1-2 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
- pass moon-check-all exec-wi24cs-1-3 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
- pass moon-fmt exec-wi24cs-1-4 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
- pass moon-test-all exec-wi24cs-1-5 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - wasm 551 / js 514 / wasm-gc 508+4 unsupported / native 554+2 unsupported——与 WI23 基线逐项吻合，零回退。
- pass validate-suite exec-wi24cs-1-6 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - corpus exit 0（220 case，digest `df0e242a…` 不变）+ `--report nop-compat/reports/baseline-wi18.json` exit 0 + 4 工具自测（validate-suite / embed-suite / check-inventory / check-support-matrix）各 exit 0；套件语料字节零变化。
- pass recorder-selftest exec-wi24cs-1-7 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - node --test 59/59 pass。
- pass ci-report-fixture exec-wi24cs-1-8 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - `bash nop-compat/tools/ci-report.sh` exit 0 + `--self-test` exit 0。
- pass inventory-check exec-wi24cs-1-9 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - HEAD==pin `74cb4db6c17f…`，items 11168 / orm 166，scanned paths clean（非漂移形态，如实记录）。
- pass age-docs exec-wi24cs-1-10 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 各 exit 0。
- pass plan-check exec-wi24cs-1-11 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-2700-wi24-final-open-autofix-plan.md` exit 0（pending-reverify 为执行期预期状态）。
- pass check-plan-receipt-format exec-wi24cs-1-12 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
- pass tag-anchor exec-wi24cs-1-13 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - `git tag -f nop-compat-v1.0.0 HEAD`：旧锚 `23cddc2b48b20074213fca644630c614bc57c9ee` → 新锚 `e3c9d2c8e941761d8e7460c36daa8c3e55630e5b`；`git show nop-compat-v1.0.0:nop-compat/suite/suite.json` 的 `suiteDigest` = `df0e242aca0fdd09eed65244036f1ae94707438df2cfe06e9d21e2762d9bd8a3`。
- pass nop-branch exec-wi24cs-1-14 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
  - Nop 分支 `feat/nop-compat-migration` 新 commit `687ec179fcbf999b92843bb4d24daececff0eaea`（F-3 docs 同步）；master `74cb4db6c17f` 前后恒等（零触碰）、worktree clean、未 push；`diff -r` 本仓镜像 vs 分支 suite 恒等。
- pass cli-spot exec-wi24cs-1-15 exit=0 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7
- 2026-12-27：复审 pass #reverify-wi24cs-reverifier-1-930057f1 六项修复逐项 fixed-verified（F-1 tag@e3c9d2c8 锚 df0e242a… + §7 判定/常设约定；F-2 §2=687ec179 live + d9323957 语料载体口径四面一致；F-3 Nop 分支 687ec179 单亲、master 零触碰、diff -r 恒等；F-4 MIGRATION 旧 digest 零残留 + 步骤5裁决注记；F-5 WI21 模板行×1、回执未动；F-7 脚本约束全满足 + 自测 5/5 + NOP_COMPAT_REPO_ROOT 对抗 fixture 实证拦 stale token）+ 门禁全复跑 exit 0（moon×2/fmt/test-all 551·514·508+4·554+2、validate-suite+4自测、recorder 59/59、ci-report+自测、inventory、age-docs、receipt-format、plan-status pending-reverify 预期、digest-consistency、offline cli spot 2 case 相对 --nop-dir 1/1×2）。tag 锚定验收口径 = tag 目标 commit 含逐字节恒等镜像（suiteDigest df0e242a…），不要求 = 交付 HEAD——coordinator 在交付 commit 重锚合规。未编辑任何文件。
- payload 4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7 base=e3c9d2c8e941761d8e7460c36daa8c3e55630e5b paths=["README.mbt.md","docs/architecture/nop-compat-suite.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-2400-wi21-final-deep-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/MIGRATION.md","nop-compat/README.md","docs/plans/nop-compat-suite/2026-12-27-2700-wi24-final-open-autofix-plan.md","nop-compat/tools/check-digest-consistency.mjs","nop-compat/tools/check-digest-consistency.test.mjs"]

  - offline 抽验 2 case：`cli:convert#record-mapping-xml-to-yaml`、`cli:convert#dict-yaml-to-xml`（相对 `--nop-dir /Volumes/data2/app/nop-entropy`）各 1/1 pass exit 0，报告落 /tmp。

## Independence Record

- Plan author: lead · Plan review: wi24cs-plan-reviewer · Executor: wi24cs-executor · 复审: wi24cs-reverifier · Closure audit: wi24cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-2700-wi24-final-open-autofix-plan-1-64e9a1b3 to wi24cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-2700-wi24-final-open-autofix-plan-1-64e9a1b3
  （5 项必需修正后通过：①digest-consistency gate 补自测命令；②F-7 细化——live 值三来源（suite.json×validate-suite 交叉/inventory pinnedCommit/Nop 路径 rev-parse）、节级行级豁免（roadmap 回执行合法含旧值）、截断形式前缀归一、exit 约定 0/1/2、常设约定入 owner §7+roadmap（未来触及 digest/pin 事实的计划必须含本 gate）、F-1 proof 记新 tag 锚；③F-4 计数纠正 2×（非 3×）；④F-5 锚点精确到 :87/:96 模板行 + :15 历史叙事保留声明；⑤其余裁决：F-1 tag force-move 正确（§7 patch=元数据、suiteVersion 恒 1.0.0、tag 名↔版本恒等、未发布资产消费者仅两仓同批更新）、F-3 分支纪律合规。）

## Execution

- Executor: wi24cs-executor
- 2026-12-27：wi24cs-executor（冷启动独立，非 wi15–wi23 任何 actor）执行 Phase 1 六项修复（证据详见上方 Verification 各行 continuation 与 `docs/logs/2026/12-27.md` WI24 节）。要点与偏差：① F-1 tag 于执行时工作树 HEAD `e3c9d2c8e941761d8e7460c36daa8c3e55630e5b` 重锚（force-move，旧锚 `23cddc2b48b2` 如实记录于日志节与 owner §7 判定记录）——本仓交付 commit 由 coordinator 落地，若交付 commit ≠ `e3c9d2c8`，验收时需对交付 commit 复核 tag 锚位（tag 语义 = 锚定现行唯一 digest `df0e242a…`，任何含全套件镜像的 commit 均满足）。② F-3 Nop 分支提交 `687ec179` 使分支 HEAD 由 `d9323957` 前移——canonical 分支引用面（owner §2 / nop-compat README / 根 README / roadmap baseline）随之更新为新 HEAD，`d9323957` 以「语料载体 commit」历史口径保留于各面；digest-consistency 门禁以 rev-parse 实测 HEAD 为 live 值，全程自洽。③ check-digest-consistency 自测 fixture 的 suite digest 取 validate-suite 对 fixture 语料的重算值（门禁交叉核对特性使伪造值不可能过闸），自测 5 例（一致 0 / 旧值出历史豁免 1 / 缺文件 2 / 行级豁免 0 / 交叉核对失配非零）。④ digest-consistency 门禁开发期两次如实 exit 1（见 exec-wi24cs-1-1 continuation），为守卫按设计拦截 F-3 前后真实过期引用，非误报。套件语料字节零变化；Phase 2 复审/闭环归 wi24cs-reverifier / wi24cs-closure-auditor。

## Closure

- dispatch audit #audit-20261227-2026-12-27-2700-wi24-final-open-autofix-plan-1-011b798c to wi24cs-closure-auditor
- accepted #audit-20261227-2026-12-27-2700-wi24-final-open-autofix-plan-1-011b798c: 闭环审计 PASS（wi24cs-closure-auditor 冷启动独立，异于 author/reviewer/executor/reverifier；初判 FAIL——payload 50 位截断为 coordinator 编辑事故族复发，定点重录 64 位全量后消解，事故注记于日志）。六项修复（F-1..F-5+F-7）逐项实证：tag nop-compat-v1.0.0 锚 df0e242a…、owner §2/§7、MIGRATION 零旧 digest、WI21 模板行×1、Nop 分支 687ec179（单亲 d9323957、master 零触碰、镜像 diff -r 恒等）、digest-consistency 门禁 exit 0 + 自测 5/5。门禁复跑 exit 0：validate-suite 220 case、4 自测、moon check/fmt、age-docs 三检、check-plan-receipt-format、plan-status exit 0；inventory-check exit 3 如实记录（Nop master 前移 5b0e96ca，pin 74cb4db6 守卫形态）。快照复现 payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7 base=e3c9d2c8… paths=[10] 与 Proof 行一致；payload=4f08b8e542e7465af23de5f2b024f50d3f2eb8ea21d3ea4123448fa71f06daa7 ownership=whole-files


## Deferred But Adjudicated

（F-6 豁免维持；nop-compat-nop Java 化 → 后续；CI remote → ISS-0042）
