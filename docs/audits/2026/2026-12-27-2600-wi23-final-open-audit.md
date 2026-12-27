# 2026-12-27-2600 WI23 最终开放式审核报告（套件 / 迁移产物 / 双仓消费对抗式审查）

- Auditor: wi23cs-open-auditor（冷启动独立，非 wi21cs-auditor，非 wi15–wi22 任何 actor）
- Method: `docs/skills/common/open-ended-audit-prompt.md`（六类隐藏风险），偏置按 WI23 计划高风险面：双仓镜像一致性（F5 再生 rebase 后）、共享 worktree 外部漂移纪律、计划编辑事故复发模式、proof/ledger 易错点、复发模式升级裁决、遗留豁免复核。
- Audited object: 本仓 HEAD `a18984e880d80a18ae076081e80107cbb35011f6`（WI22 交付后）；Nop worktree `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（`feat/nop-compat-migration` @ `d93239574060baa4ec21ada005e334bcc80734bd`，master @ `74cb4db6c17f`）——只读探测。
- Scope caliber: 报告型 WI——零改动；live verify（recorder 220 case 实跑）沿 WI18/WI21 口径 SKIP，由 `reports/baseline-wi18.json`（220/220 pass @ pin `820abc8e1334`）承载，声明如上。
- **Verdict: passes open-ended audit**（P0 0 / P1 0 / P2 3 / P3 4；全部 findings 已显式 carrier；无阻塞项）

## 双仓镜像一致性实测（背景事实，findings 依据）

- `diff -r nop-compat/suite <Nop worktree>/nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/` **exit 0**（逐字节恒等）。
- 双侧 `validate-suite --digest` 独立重算均 = `df0e242aca0fdd09eed65244036f1ae94707438df2cfe06e9d21e2762d9bd8a3`，各 exit 0，registry 220。镜像字节级同步成立。
- 本仓 live pins 全锁 `df0e242a…`：`suite/suite.json`、`registry_generated.mbt`、`runner_tests.mbt`、`support-matrix.json` 注记、`reports/latest.json`、`nop-compat/README.md`、根 `README.mbt.md`、owner §2.1、roadmap baseline。旧 digest `3b07d385…` 作为 **live pin 已无残留**（仅存于历史 artifact `reports/runs/`（gitignored）、审计/日志/计划历史记录、以及下述 F-2/F-4 两处**过期 live 文档**）。
- `undefined/` 游离目录确认已不存在（WI22 F-3 修复验证）；ISS-0042/ISS-0043 在 `docs/issues/` 在案。

## Findings

### F-1 · P2 · git tag `nop-compat-v1.0.0` 冻结锚与现行冻结语料 digest 脱钩，F5 digest 变更未走 §7 SemVer 判定
- **Anchor**: `nop-compat-v1.0.0` → `23cddc2b`（实测 tag 指向 commit 中 `suite.json` 的 `suiteDigest` = `3b07d3859e…`）vs 现行 live `suite.json` `suiteDigest` = `df0e242ac…`；owner `docs/architecture/nop-compat-suite.md` §7（「语料 digest 以 tag 指向 commit 中 `suite.json` 的 `suiteDigest` 字段为准」＋「任何 digest 变化……必须伴随对应的 SemVer major/minor 判定与审核，不得作为元数据变更静默通过」）。
- **Evidence**: WI21 交付门前 F5 清单再生把 digest 从 `3b07d385…` 重算为 `df0e242a…`（`suiteVersion` 仍 `1.0.0`，tag 未动、未新建 tag、无任何 SemVer 判定记录——WI21 计划 Execution addendum 与 WI22 计划均只记「digest resync」，无版本判定）。结果：同一个 `suiteVersion 1.0.0` 名下存在两个不同 digest（tag 锚 `3b07d385…` / live 锚 `df0e242a…`），owner §7 的固定版本消费口径（按 tag 取 digest）现在指向**旧语料**，与 §7 自身的 digest-变更-SemVer 义务直接冲突。
- **Why/rating**: 这是隐藏漂移的典型形态——门禁全绿（validateSuite 按现行 suite.json 自洽校验），但对外身份锚（tag）静默失真；按 §7 语义这是「digest 变化未伴随 SemVer 判定」的契约违反，属流程面而非字节面危害（两套字节本身一致），不阻塞 → P2。
- **Why-new**: WI21 审核对象是 F5 再生**前**语料（digest `3b07d385…`），F5 再生被定性为「审计后机械维护」未入审计范围；WI22 只修 F-1..F-4（不涉 tag/SemVer）。既往任何审计/计划均未核 tag↔现行 digest 一致性。非 WI21 F-5（MIGRATION.md 步骤注记）重复。
- **Carrier**: WI24——二选一并记录裁决：① 按 §7 补 SemVer 判定（inventory sha 漂移若判为纯元数据则显式记 patch/豁免判定；若判为语义覆盖面变化则 bump `1.0.x` 并重打/新增 tag）；② 或至少给 `nop-compat-v1.0.0` 补一个指向 `d9323957` 语料的 `nop-compat-v1.0.1` tag 并同步 owner §7「当前 tag」表述。任一路径都需在 owner §7 留下显式判定记录，消除双 digest 同版本状态。
- Disposition: → WI24

### F-2 · P2 · owner doc §2 canonical 行过期：分支 pin 仍写 `295db82da5`，与同句新 digest 拼接成从未为真的状态
- **Anchor**: `docs/architecture/nop-compat-suite.md:19`（「分支 `feat/nop-compat-migration` @ `295db82da5c6…`，digest `df0e242ac…` 锁定」）。
- **Evidence**: 实测分支 HEAD = `d932395740…`（F5 rebase 后），`295db82da5` 时刻的语料 digest 是 `3b07d385…`——§2 该句是「旧分支 pin + 新 digest」的拼接态，历史上从未同时为真。同事实的其余 canonical 声明面（`nop-compat/README.md`、根 `README.mbt.md`、roadmap Current Baseline）均已更新为 `d9323957`/`df0e242a…`，唯独 owner doc 权威节残留。F5 再生清单（WI21 addendum）声称更新「owner doc §3.1/§3.3 摘要提及」但漏了 §2 行首分支 pin。
- **Why/rating**: owner doc 是 canonical 归属权威面（AGENTS 文档地图），现行时态的分支 pin 错误会让消费方 checkout 到没有 `df0e242a…` 语料的 commit；无行为危害（digest 锁与镜像 diff 守住实际一致性）→ P2。
- **Why-new**: WI21 维度③核过 owner §2/§7「现状口径与实际一致」，但对象是 F5 前状态；F5 rebase 后该行失守，WI22 修复范围未含 owner doc（paths 仅 roadmap/log/两 README）。非 WI21 F-2（roadmap baseline 叙述，已修）重复。
- **Carrier**: WI24（§2 分支 pin `295db82da5…` → `d932395740…` 单点更正；建议同轮把「canonical 分支 pin」的机械核对加入 F5 再生口径清单，见 F-7）。
- Disposition: → WI24

### F-3 · P2 · Nop 侧 docs-for-ai 两处 canonical digest 行仍写旧值 `3b07d385…`，F5 再生未同步 canonical 仓自身文档
- **Anchor**: Nop worktree `docs-for-ai/01-repo-map/module-groups.md:23`（nop-compat 行「digest `3b07d3859e…`」）＋ `docs-for-ai/03-modules/nop-compat.md` 模块定位节（「digest `3b07d3859e…`，220 active case」）——分支 `feat/nop-compat-migration` @ `d9323957` 工作树实测。
- **Evidence**: 同一 commit 里 `nop-compat-suite` 资源已重算为 `df0e242a…`，而 canonical 仓自己的两处文档行仍钉旧 digest：canonical 仓内文档与自身语料自相矛盾，且与本仓全部 `df0e242a…` 引用面不一致。F5 提交（d9323957）diff 仅含清单 + suite.json，未触碰 docs-for-ai。
- **Why/rating**: canonical 侧文档是 Nop 侧 AI/开发者消费入口；digest 是该文档行声明的核心事实，错值会直接误导 Java port 消费与后续演进审核（「任何 expected/digest 变更必须可见并审核」的 §7 纪律在文档面断链）→ P2（跨仓文档，本仓不可直接修）。
- **Why-new**: WI21 维度③曾核「module-groups 行与实际一致」，同样是 F5 前口径；F5 再生把 Nop 侧文档排除在收口清单外，既往审计无此面。非 WI21 任何 finding 重复。
- **Carrier**: WI24（跨仓改动走 `nop-git` Cross-Repo Fixes：在 Nop 分支补一行 digest 更正提交，或登记 `docs/issues/` 显式指派 Nop 侧 carrier；若 WI24 窗口无法跨仓，最低限度在 roadmap/baseline 注记「Nop 侧两处 docs-for-ai digest 行待同步」防静默）。
- Disposition: → WI24（或 docs/issues/ 记录）

### F-4 · P3 · MIGRATION.md 三处仍钉 `3b07d385…`，F5 后从「过程资产」变为含现行错误事实的文档
- **Anchor**: `nop-compat/MIGRATION.md:3`（冻结基线行）＋ `:58`（§3 验收句「220 case @ v1.0.0/digest `3b07d385…`」）。
- **Evidence**: WI21 F-5 豁免口径只覆盖 §3 步骤 5 的「切换门未注记裁决」表述问题；digest 数字当时是正确的。F5 再生后这两处 digest 成为**现行错误事实**（非历史标注），豁免前提（「裁决权威面清晰、文件生命周期即将终止」）仍部分成立，但错误类别从表述残留变为事实过期。
- **Why/rating**: 文件自述迁移完成后归档/删除，短期危害低 → P3，建议记录性豁免升级注记（豁免理由需补「digest 过期，F5 后」一句）或在 WI24 顺手更正两行。
- **Why-new**: WI21 F-5 豁免不含 digest 事实过期维度（当时 digest 尚未变）。
- **Carrier**: WI24 顺手更正，或记录性豁免（注记升级）。
- Disposition: → WI24 / 记录性豁免

### F-5 · P3 · WI21 计划 Verification 模板行重复（编辑事故残留形态），且无脚本守卫可拦截
- **Anchor**: `docs/plans/nop-compat-suite/2026-12-27-2400-wi21-final-deep-audit-plan.md`——「（审计者按 gate key 落 `- pass <key> …` 行…）」行出现 **2 次**（Verification 段内 + Execution 段后各一）；全部 22 个 nop-compat-suite 计划中唯此文件该行计数为 2，其余为 1。
- **Evidence**: 系统化扫描 WI19–WI22 四计划全部 `- payload`/`- accepted`/`- dispatch`/`- pass` 行：token 结构、payload 恒等性、base↔HEAD 对应均完整（WI21 R-1 修正后无新失配；WI22 两处 payload 行与快照复现一致）；唯一残留异常即此重复模板行——与 WI16/WI22 coordinator 编辑割裂同族（重复插入/拼接残片），本次落在计划正文而非叙述段，`check-plan-receipt-format`（回执结构向）与 `check-docs-garbled`（乱码向）均无法识别「合法行的整行重复」。
- **Why/rating**: 已闭环计划内的纯文档残留，无消费危害 → P3。
- **Why-new**: WI16/WI22 编辑事故均发生在叙述段并被当次人工发现；此例是首次在**已验收冻结**计划中留存的同族残留，说明现有两道 doc 检查对该模式不设防。非既有 finding 重复。
- **Carrier**: WI24 顺手删除重复行；复发模式升级裁决见 F-7。
- Disposition: → WI24

### F-6 · P3 · 遗留豁免项终核：WI16/18 三处 + WI21 F-5/F-6 全部零恶化（豁免维持确认）
- **Anchor/Evidence**: `runner/runner_tests.mbt:1028–1029` 注释粘连、`report-cli/main.mbt:97` 错误诊断走 stdout、`recorder/nop/core.mjs` ENOENT-only 收窄后过期注释——本轮实测三处仍在、形态与 WI21 终核一致，零恶化；WI21 F-5（MIGRATION 步骤注记）与 F-6 维持。WI16/18 P3 项（inventory 桶拆分 deferred、断言短名等）无回潮迹象。
- **Why/rating**: 非新发现——载波复核，零漂移确认 → P3 维持豁免。唯一注记：F-4 所述 MIGRATION digest 过期使 WI21 F-5 豁免的表述前提略有变化（已单列）。
- **Carrier**: 记录性豁免维持（WI24 可顺手清理）。
- Disposition: → 记录性豁免

### F-7 · P3 ·【复发模式升级裁决】F5 型「再生收口清单」缺机械核对面，建议升级为检查项
- **Anchor**: 三轮同型事件链：WI15（清单 pin `ec71fe49` 失守 → 再生）→ WI17/18（`1efa1c25`/`820abc8e` 漂移 → 再生 + digest 链收口）→ WI21 F5（`820abc8e`→`74cb4db6` → 再生 + digest 链收口）；本轮 F-2/F-3/F-4 证明收口清单本身漏项（owner §2 分支 pin、Nop 侧 docs-for-ai digest、tag 锚判定）。
- **Evidence**: digest 链的**字节面**收口每轮完整（validate-suite/registry/matrix/README 齐更新），但**事实引用面**（各文档里的分支 pin / digest 行 / tag 表述）靠人肉清单，每轮再生后必然重新散布过期引用；`check-inventory`（HEAD==pin 守卫）与 `validate-suite --digest` 守住两端，中间的「文档引用一致性」无守卫。现行 `tools/check-doc-references.mjs` 只查链接存在性，不查语义值。
- **Why/rating**: 按 AGENTS 规则 9（复发模式 → 检查脚本）该升级条件已满足：同型事故 ≥3 次、每次均靠事后审计兜底 → P3（流程改进项，非当下缺陷）。
- **Carrier**: WI24 或独立小计划：给 `tools/` 增加一个 nop-compat 事实一致性检查（输入：`suite.json` 的 `suiteDigest` + inventory `pinnedCommit` + canonical 分支 HEAD；扫描 owner §2、两 README、roadmap baseline、module-groups 行、MIGRATION.md 中的 digest/pin/分支 token 全部相等或显式标注为历史/基线锚），并纳入 age-docs 或 nop-compat 门禁组。
- Disposition: → WI24（建议单列或顺手落地）
- Disposition 备选: docs/issues/ 记录（若 WI24 范围不容）。

## 维度小结（对抗式搜索覆盖声明）

- 双仓镜像一致性：字节/ digest 守住（diff -r 0、双侧 digest 恒等）；失守在**引用面**（F-1 tag 锚、F-2 owner §2、F-3 Nop 侧文档、F-4 MIGRATION）——镜像纪律的盲区是「非 suite 字节的 digest/pin 表述」。
- 共享 worktree 漂移：本轮 inventory-check **exit 0**（HEAD==pin `74cb4db6`，非漂移形态）；守卫三轮行为一致正确；`nop-compat-migration` worktree 与 `nop-entropy-master` worktree 分属两 HEAD，无串扫证据。
- 计划编辑事故：WI19–WI22 四计划 receipt/payload/proof 行全量逐行解析，token/恒等性无异常；唯一残留 F-5。
- proof/ledger：本计划（WI23）交付时 base = 现行 HEAD `a18984e`，无 pending 交付的过期 base 计划；WI21 计划 payload 链已按其 addendum 披露被 F5 再生超越（声明在案，不另立 finding）。
- 未记录假设 / fake closure：live verify SKIP 双轮声明一致；WI22 reverifier「离线 cli spot verify 2 case」口径诚实；无冒充通过面。F-1 的「v1.0.0 冻结」叙事是本轮唯一发现的弱证明点。

## 独立复跑记录（auditor 实跑，非转抄）

| gate | 结果 |
| --- | --- |
| moon check --deny-warn | exit 0 |
| moon check --deny-warn --target all | exit 0 |
| moon fmt --check | exit 0 |
| moon test --target all | exit 0（wasm 551 / js 514 / wasm-gc 508+4 unsupported / native 554+2 unsupported——与 WI21/WI22 基线逐项吻合） |
| validate-suite corpus + --digest + 4 自测 | 全 exit 0（220 case；digest `df0e242a…`；自测 validate/embed/inventory/matrix） |
| recorder-selftest | exit 0，**59/59** pass |
| ci-report.sh / --self-test | 各 exit 0 |
| inventory-check | **exit 0**（HEAD==pin `74cb4db6c17f…`，items 11168 / orm 166，scanned paths clean——本轮非漂移形态，如实记录） |
| dual-repo mirror | diff -r exit 0；双侧 --digest 恒等 `df0e242a…`；master ls-tree grep nop-compat 为空 |
| age-docs 三件套 | ref / timeliness / garbled --blocking 全 exit 0 |
| check-plan-receipt-format | exit 0 |
| plan-status --check（本计划） | exit 0（receipt integrity PASS；执行期 not delivery-ready 符合预期） |
| live verify | SKIP（声明于 Scope caliber） |

payload hash：`c6b6a77a6e58b5ce0718923fff191bb8de82900097140b122161a3e509ccb93a`（= sha256(base `a18984e880d80a18ae076081e80107cbb35011f6` 字节 ‖ 本报告冻结字节)，公式显式给出可复现）。

## Verdict

**passes open-ended audit**（P0 0 / P1 0）。无阻塞项；findings F-1..F-3（P2）全部显式 carrier → WI24。需警惕的隐藏风险已全部落 finding，不再附加 open revision 条件。

## Residual Unknowns（残留观察清单）

1. **tag 锚失真窗口**（F-1 修复前）：任何按 owner §7「以 tag 取 digest」消费 `nop-compat-v1.0.0` 的外部方会拿到 `3b07d385…` 旧语料——Java port 启动前必须先修。
2. **Nop 侧文档自相矛盾窗口**（F-3 修复前）：Nop 分支自身 docs-for-ai 与自身语料 digest 不一致，Java 化/后续 Nop 侧 AI 会话可能据旧值复核失败或更糟——静默「纠正」语料。
3. **共享 worktree 再漂移**：pin `74cb4db6` = 本轮 master HEAD，上游一日数 commit 的节奏下，下一次 nop-compat 交付门前大概率再次 exit 3——属守卫正确行为，但 F5 型再生每次都伴随 F-2/F-3/F-4 型引用散布，F-7 检查落地前需人工清单。
4. **branch 未 push / master 未合并**：canonical 仍在未合并分支（WI21 A1 重开触发条件继续有效），分支被 force-push 或 Nop master 推进越过 `d9323957` base 时双仓镜像需立即复验。
5. **WI21 计划 payload 链已被 F5 再生超越**（其 addendum 已声明）：未来若需快照定点复现 WI21 审核对象，须先回 `06b87e6`，不可用现 HEAD 复现。

## Provenance

- 审计者：wi23cs-open-auditor（冷启动；本会话内未复用 wi15–wi22 任何 actor 结论作为证据——全部维度证据为本轮独立实跑/实测）。
- 输入：AGENTS.md、`docs/skills/common/open-ended-audit-prompt.md`、WI23 计划、`docs/architecture/nop-compat-suite.md` §2/§7、`docs/audits/2026/2026-12-27-2400-wi21-final-deep-audit.md`（dedup）、`docs/audits/2026/2026-12-27-2000-wi17-stage2-open-audit.md`（dedup，经 roadmap 回执）、roadmap `## Deep Audit Record`、`docs/logs/2026/12-27.md`、WI19–WI22 四计划全量 receipt/proof 行、本仓 HEAD `a18984e8` 工作树、Nop worktree `d9323957`（只读探测）。
- dedup 基准：WI15（2026-12-27-1800）、WI17（2026-12-27-2000）、WI21（2026-12-27-2400）全部 findings 及 WI16/18/22 处置记录——F-1..F-5 均为新面（F-4 为 WI21 F-5 豁免前提变化的显式再裁定，F-6 为载波复核）。
- 本报告冻结于 2026-12-27T10:56Z；findings 处置进度以各自 carrier 状态为准（本报告不再回写）。
