# 2026-12-27-2400 WI21 最终深度审核报告（v1.0 冻结 / canonical 迁移 / 双仓唯一性 / 参考基线）

- Auditor: wi21cs-auditor（冷启动独立，异于 wi5cs/wi7cs/wi15cs/wi17cs 审计者及 wi16/wi18/wi20 全体 actor）
- Audited object: WI19 v1.0 冻结（tag `nop-compat-v1.0.0` @ `23cddc2b`）+ WI20 canonical 迁移（Nop 分支 `feat/nop-compat-migration` @ `295db82da5c66a4fe6b57f0ae3c43d175e1fe698`，worktree `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`）+ 本仓 HEAD `06b87e6e02a7b944b8f9061f850db9dae0daeb58`
- Scope caliber: 报告型 WI——只审不改。live verify（recorder 实跑 220 case）沿 WI18 基线口径 SKIP，由 `reports/baseline-wi18.json`（committed，220/220 pass @ pin `820abc8e1334`）承载；抽样 live 校准不在本轮窗口，声明如上。
- **Verdict: pass**（P0 0 / P1 0 / P2 2 / P3 4；全部 findings 已显式 carrier）

## A1 · canonical 现状显式记录（评审 A1，必须项）

canonical 套件语料当前居于 **nop-entropy 仓未合并分支** `feat/nop-compat-migration` @ `295db82da5`（worktree HEAD 实测一致）；`master` 零 nop-compat 路径（`git ls-tree master --name-only | grep nop-compat` 为空），且外部并行流持续漂移（inventory-check 实测 Nop master HEAD `bef81328ff` ≠ 基线 pin `820abc8e13`）。该状态为 **WI20 评审裁决的显式形态**（Nop 侧合并不在本仓控制内），非缺陷；但本报告按裁决要求显式记录，不沉默。

**重开触发条件**（任一发生即须重审双仓 canonical 唯一性）：① Nop 侧将 `feat/nop-compat-migration` 合并进 `master`；② 该分支被 rebase/force-push/删除；③ 本仓只读镜像发生任何换钉（digest 锁更新）或 `nop-compat/suite/` 字节变化。

## A2 · nop-compat-nop 基线审计口径声明（评审 A2，必须项）

本轮对 nop-compat-nop 基线按 **「placement / anchor integrity」口径**审计：实测 Nop 侧 `nop-compat/nop-compat-nop/src/test/resources/baseline-wi18.json` 在位，三锚与本仓 committed 基线完全一致（`suiteVersion=1.0.0`、`suiteDigest=3b07d3859ec37c7ecf85cab0f79c8e407e5721520454cd9e88df3140ae0f8256`、`pinnedCommit=820abc8e1334f98dc75c79c91aa8daf3e5806f22`），并有 `README-baseline-wi18.md` 说明位。**未执行任何 Java harness 运行**：nop-compat-nop 为占位骨架（实测 0 个 `.java` 文件），Java 化已裁决 DEFERRED（WI20 计划「canonical 切换点裁决」节）。该口径避免误读为「缺 harness 运行」的缺陷——基线的验收义务随 Java port 落地时履行，非本轮缺口。

## 维度结论（①–⑥）

**① 设计契约/迁移清单一致性 — 一致（1 项 P3 表述残留）**
- MIGRATION.md §1/§2 映射 vs 实际迁移产物逐项核验：四子模块 `nop-compat-{core,junit,suite,nop}` 在位（各自 pom + 组 pom），`nop-compat-suite` 资源落 `src/main/resources/nop/compat/suite/`（与 owner §2 声明路径一致），资源内容（suite.json/schema/drivers/inventories/cases/templates）与本仓镜像 `diff -r` **exit 0 逐字节恒等**；`embed-suite.mjs` 未迁（清单口径）、`recorder/nop` 未迁（本仓保留）、baseline 报告落 nop-compat-nop 测试基线位——映射零漏项零多迁。
- 五步顺序 vs 裁决偏离：WI20 计划「canonical 切换点裁决」节显式记录切换门 = digest 恒等 + 独立复审（替代 §3 第 5 步 adapter-baseline 先决门），record 权威在 Java port 落地前暂留本仓 `recorder/nop`——owner §2、两仓 README、module-groups 行四处表述互相一致。残留偏差见 F-5（MIGRATION.md 本体未注记裁决）。

**② 双仓 canonical 唯一性 — 通过**
- 门禁按计划 prereq 表逐项实测：`diff -r nop-compat/suite <Nop resources>/suite` **exit 0**；双侧 `validate-suite.mjs --digest` 恒等 = `3b07d3859ec37c7ecf85cab0f79c8e407e5721520454cd9e88df3140ae0f8256`（各自 exit 0，registry 220）；`git -C <worktree> ls-tree master --name-only | grep nop-compat` **为空**；worktree pin 实测 `295db82da5c66a4fe6b57f0ae3c43d175e1fe698`。
- 对抗搜索：两仓 `staging/`（本仓 recorder，gitignored 证实 `git check-ignore` exit 0、`git ls-files` 0）、`reports/runs/`（gitignored、0 tracked）、backup/bak/copy 目录（Nop 仓全树无）均无第二套 committed expected；本仓 `suite.json` 全树仅 1 个实体（`nop-compat/suite/suite.json`）+ 1 个空壳目录 `undefined/suite.json/`（见 F-3，无内容）。唯一 canonical 成立。

**③ module-groups/设计/roadmap 同步 — 基本同步（2 项 P2/P3）**
- Nop 侧：`docs-for-ai/01-repo-map/module-groups.md` nop-compat 行与实际结构一致（四子模块、digest、record 权威注记）；`docs-for-ai/03-modules/nop-compat.md` stub 与实际一致（canonical 路径、core/junit 骨架状态、nop 占位 DEFERRED、record 权威注记）；组 pom `<module>nop-compat</module>` 在位。
- 本仓：owner `nop-compat-suite.md` §2/§7 现状口径与实际一致；`nop-compat/README.md` canonical 指针/只读镜像声明与实际一致；roadmap WI19 [x]/WI20 [x]/WI21 [ ] 与实际一致，Deep Audit Record 在案。残留偏差见 F-1/F-2/F-4。

**④ nop-compat-nop 基线 + 全部 active cases — 通过（placement 口径，见 A2）**
- 独立重算链：`suite.json` registry 220 case；`registry_generated.mbt` 解析出 **220** 个 case ID（正则全量提取），与 suite.json ID 集**差集为空**；`reports/baseline-wi18.json` `results` 220 条、ID 集差集为空、状态计数 `pass=220`；三锚（v1.0.0 / digest `3b07d385…` / pin `820abc8e1334`）逐一匹配；digest 由 `validate-suite --digest` 独立重算确认。Nop 侧基线 placement + 三锚与 owner/README 声明一致。

**⑤ 本仓消费固定版本无镜像分叉 — 通过**
- live pins 全部锁定 `3b07d385…`：`suite/suite.json`、`runner/registry_generated.mbt`（`suite_digest` 字段 + 头注）、`runner/support-matrix.json`（recorder-nop note）、`reports/latest.json`、`reports/baseline-wi18.json`。
- 历史旧 digest（`c0ae83fe…`/`1437144fc9…`）仅出现在 `reports/runs/`（gitignored 明细，历史 artifact）与审计/日志历史文档——**无任何旧 digest 作为 live pin**。MoonBit runner 经 `registry_generated.mbt`（embed-suite 由 suite 字节生成）消费镜像字节，符合 owner §7 固定版本消费口径；无 orphan corpus。

**⑥ WI16/18 遗留观察终核 — 状态确认（见 F-6）**
- `runner_tests.mbt:1028–1029` 注释粘连（`/// WI9 profile.excludePointers///|` + 次行重复）——**仍在**，记录性豁免（WI17 F-5 处置）。
- `report-cli/main.mbt:97` 错误诊断走 `println`（stdout，exit 1 正确）——**仍在**，记录性豁免。
- `recorder/nop/core.mjs:559` 「or null when absent/unreadable」过期注释（F-2 收窄为 ENOENT-only loud 后未同步）——**仍在**，记录性豁免。
- 日志措辞项（WI15 F-5 / WI14 自测计数措辞）——已按 WI17 处置闭环（被 WI16 自测扩容事实超越）；WI15 F-1 nopDir 宿主绝对路径 — **已修复**（实测清单 `nopDir` 现为 `../nop-entropy-wt/nop-entropy-master` 相对形态）。

## Findings

### F-1 · P2 · WI19 计划 frontmatter `status: active` 未翻转（状态面不一致）
- **Anchor**: `docs/plans/nop-compat-suite/2026-12-27-2200-wi19-v1-freeze-plan.md` frontmatter + `docs/roadmaps/nop-compat-suite-roadmap.md:46`（WI19 [x]）
- **Evidence**: 实测 frontmatter `status: active`；该计划全部 checkbox 已勾、Verification 11 条 pass 在案、roadmap WI19 已 [x]、WI20 计划同类收口后已翻 `completed`（commit `06b87e6`），唯独 WI19 计划 frontmatter 未翻转，且计划缺 `## Closure` 节。`plan-status --check` 实测 WI19 `rawStatus=active`（receipt integrity PASS）。
- **Why/rating**: 违反「one fact, one surface」——同一事实两个状态面出现分歧，会造成后续 plan-status 消费误判；无运行时危害，不阻塞 → P2。
- **Why-new**: 对比本计划与 WI20 计划状态面（completed），既往审计未覆盖此面（WI19 收口先于 WI17 报告的遗留清单范围）。
- **Carrier**: WI22（翻转 frontmatter + 补 `## Closure` 收口记录）。
- Disposition: → WI22

### F-2 · P2 · roadmap `Current Baseline` 叙述过期，与同文档迁移事实自相矛盾
- **Anchor**: `docs/roadmaps/nop-compat-suite-roadmap.md`（`## Current Baseline` 节，「v0.4.0 / 38 active case」叙述 + 「`nop-entropy` 平台侧暂未修改（尚未在平台仓创建 Maven 模块或 roadmap）；套件成熟后按 WI20 迁移」行）
- **Evidence**: 实测该节仍描述 M3-WI11 后状态（v0.4.0、38 case、Nop pin `fbfa9a25aa06`）并称 Nop 侧未动；而同文档 WI20 行 [x]、注意项「迁移不双源」行已更新为「WI19 后 canonical 归 `nop-entropy`」。canonical 现状的唯一真面是 checkbox，但 baseline 叙述的「暂未修改」是与现状相反的事实断言，非历史标注。
- **Why/rating**: 同文档内新旧事实并存且旧断言为现在时，误导后续消费；无行为危害 → P2。
- **Why-new**: 既往审计未复核 roadmap baseline 叙述层。
- **Carrier**: WI22（刷新 Current Baseline 至迁移后现状，或将其显式标注为历史里程碑快照）。
- Disposition: → WI22

### F-3 · P3 · 仓根游离空目录 `undefined/suite.json/`
- **Anchor**: `/Volumes/data2/app/nop-moonbit/undefined/suite.json/`（空目录，无任何文件）
- **Evidence**: 实测 `undefined/suite.json` 为空目录（find 0 项），untracked（`git ls-files` 0，`git check-ignore` exit 1），mtime 2026-12-27 08:28——目录名形态指向某工具以未定义变量拼接路径的副作用（WI19/WI20 当日执行窗口）。非语料拷贝（空），不影响 digest（validate-suite 全绿）。
- **Why/rating**: 纯卫生项 → P3。
- **Why-new**: 本轮双仓唯一性对抗搜索新发现。
- **Carrier**: WI22（删除该目录；若复现，溯源生成工具加路径守卫）。
- Disposition: → WI22

### F-4 · P3 · 根 README 缺 canonical 指针，与 `nop-compat/README.md` 权威引用脱节
- **Anchor**: `README.mbt.md:31`（仅目录树一行）vs `nop-compat/README.md`「隔离边界」节（「canonical 归属以本目录 README 与根 README 声明为准」）
- **Evidence**: 实测根 `README.mbt.md` 无任何 canonical/镜像声明文字；nop-compat/README 声称权威面包含根 README，根面实际缺该事实。
- **Why/rating**: 指针完整性小缺口 → P3。
- **Why-new**: 维度③同步核对新发现。
- **Carrier**: WI22（根 README 补一行 canonical 指针，或修订 nop-compat/README 引用面）。
- Disposition: → WI22

### F-5 · P3 · MIGRATION.md §3 第 5 步未注记 WI20 裁决偏离（表述残留）
- **Anchor**: `nop-compat/MIGRATION.md` §3 步骤 5（「`nop-compat-nop` 基线测试通过并通过独立复审后，canonical 归属…切换」）vs WI20 计划「canonical 切换点裁决」节（切换门 = digest 恒等 + 独立复审）
- **Evidence**: 裁决在 WI20 计划、owner §2、两仓 README 四处一致记录，但 MIGRATION.md 本体仍保留先决门原文且无偏离注记；MIGRATION.md 自述为过程资产（WI20 后归档/删除）。
- **Why/rating**: 过程文档与裁决文本不一致，但裁决权威面（owner §2）清晰且 MIGRATION.md 生命周期即将终止 → P3，建议记录性豁免。
- **Why-new**: 维度①一致性核对新发现（既往审计核的是裁决落地，非清单文本回写）。
- **Carrier**: 记录性豁免（MIGRATION.md 归档时随之消解；若 WI22 顺手，可加一行裁决注记）。
- Disposition: → 记录性豁免

### F-6 · P3 · WI16/18 遗留观察项三处仍在（终核确认，维持既有豁免）
- **Anchor/Evidence**: 见「维度⑥」逐项实测（runner_tests.mbt:1028–1029 / report-cli/main.mbt:97 / core.mjs:559）。
- **Why/rating**: 纯注释/输出通道措辞，无行为危害；WI17 已给记录性豁免，本轮终核确认仍在且无恶化 → P3 维持豁免。
- **Why-new**: 非新发现——WI17 F-5 载体复核，零漂移确认。
- **Carrier**: 记录性豁免维持（WI22 可顺手清理）。
- Disposition: → 记录性豁免

## 独立复跑记录（auditor 实跑，非转抄）

| gate | 结果 |
| --- | --- |
| dual-repo-uniqueness | diff -r **exit 0**；双侧 `--digest` 恒等 `3b07d385…`（各 exit 0）；master ls-tree grep 空；worktree pin `295db82da5` ✓ |
| moon-check --deny-warn | exit 0 |
| moon-check --deny-warn --target all | exit 0 |
| moon fmt --check | exit 0 |
| moon test --target all | exit 0（wasm 551 / js 514 / wasm-gc 508+4 unsupported / native 554+2 unsupported——与计划预期逐一吻合） |
| validate-suite + 4 自测 | 全 exit 0（220 case + digest ok） |
| recorder-selftest | exit 0，**59/59** pass |
| ci-report.sh / --self-test | 各 exit 0 |
| inventory-check | **exit 3**（HEAD `bef81328ff` ≠ pin `820abc8e13`）——共享 Nop worktree 外部漂移守卫正确行为，scoped 口径如实记录为 fail-with-guard（非本仓缺陷） |
| age-docs 三件套 | ref / timeliness / garbled --blocking 全 exit 0 |
| check-plan-receipt-format | exit 0 |
| plan-status --check（本计划） | exit 0（receipt integrity PASS；执行期 not delivery-ready 符合预期） |
| live verify | SKIP（声明于 Scope caliber） |

payload hash：`bd9163192c13feaba57bf4aa3a16890ab5684c465eca3503863f9b4ea8a3ac01`（HEAD `06b87e6e02a7b944b8f9061f850db9dae0daeb58` 工作树状态）

## Provenance

- 审计者：wi21cs-auditor（冷启动；本会话内未复用任何既往审计/复审/执行 actor 的结论作为证据——全部维度证据为本轮独立实跑/实测）。
- 输入：WI21 计划、AGENTS.md、`docs/age-guides/audit-execution.md`、`docs/architecture/nop-compat-suite.md` §2/§7、`nop-compat/MIGRATION.md`、两仓实测（本仓 HEAD `06b87e6`、Nop worktree `295db82da5`）。
- 既往报告对照（dedup 用）：WI15 `2026-12-27-1800`、WI17 `2026-12-27-2000`（F-6 dedup 来源）。
- 本报告冻结于 2026-12-27T08:55Z；findings 处置进度以各自 carrier 状态为准（本报告不再回写）。
