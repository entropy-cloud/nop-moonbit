# 2026-12-28-1300-wi11-stage1-open-audit — 阶段 1 开放式（对抗）审核（M1 八 module，未登记假设 / owner-doc 缺口 / 弱证明 / 脆性路径 / 重复失败模式，HEAD 089af28）

- Auditor: wi11-open-auditor（冷启动独立开放式审计；非 wi9-deep-auditor、非 wi1kr–wi8kr 任一 actor、非 lead）
- Date: 2026-12-28（Asia/Shanghai）
- Audited object: nop-kernel-runtime 阶段 1 交付——`modules/{nop-serialization,nop-vfs,nop-cache,nop-dataset,nop-graph,nop-jpath,nop-validate,nop-security}` 及其记录面（计划/日志/roadmap/module map），HEAD `089af28`
- Method: `docs/skills/common/open-ended-audit-prompt.md`（对抗式：专找结构化清单之外的风险）；对抗偏置方向 = 项目失败史（payload/计数转写事故族、快照豁免面、薄证据 module、跨模块一致性、wasm-gc 计数误记）
- Dedup basis: `docs/audits/2026/2026-12-28-1200-wi9-stage1-deep-audit.md`（唯一 finding F-1，已由 WI10 消化）、`docs/lessons/01–08`、`docs/issues/ISS-0001–0043`、`docs/bugs/`（仅 README，无 stage-1 相关条目）
- 本报告为冻结记录；disposition 状态只活在各 finding 的 carrier，不回写本报告。

## Verdict

**passes open-ended audit** — 零 P0、零 P1、P2 ×4、P3 ×1，全部显式 carrier。无阻断项；P2 findings 均为记录面一致性 / 流程促升缺口 / 证据可复现性，不涉及 8 个 module 的行为缺陷（本次对抗阅读未发现 vacuous test、第二值模型或未披露的语义偏离——与 WI9 深审结论一致，且为独立再证）。

残余警戒面（不构成 finding）：`pkg.generated.mbti` 为 gitignored 生成面，README 的 API 面声明无守卫（本次 sig 包 README↔mbti 抽查一致，但漂移不会被任何 gate 拦截）；阶段 2 module（nop-eql 等）已出现「声明 nop-core 零消费」且 README 尚无披露——属后续 WI 范围，仅登记观察。

## Findings

### F-1 · P2 · WI8 wasm-gc 计数「订正」自相矛盾且回执虚称「已落日志」——订正动作本身改错了字段

- **Anchor**: `docs/plans/nop-kernel-runtime/2026-12-28-0900-wi8-nop-security-plan.md` 验证记录行（现文：「wasm-gc **725（+4 unsupported）** …（WI7 基线 764/**740+4**/727/767+2 零回退零失败）」）；`docs/logs/2026/12-28.md` WI8 验证行（仍为「wasm-gc **725（721+4 unsupported）**…（WI7 基线 764/721+4/…）」，未订正）；roadmap WI8 验收回执（「计数叙事订正已落计划**与日志**」）
- **Evidence**: 三处互斥：①计划总数仍写 725（+4），但基线被改为 740+4 → 「725 相对 740 基线」按同一行自己的口径是 **−15 回退**，与同句「零回退」直接矛盾（本应订正的是**总数** 725→740+4，基线 721+4 是 WI7 当日实跑真值，见 `docs/logs/2026/12-28.md` WI7 行「wasm-gc 721（717+4）」，链式核验 694+27=721 亦自洽）；②日志 12-28.md 的 WI8 行未改动（`grep -c "725" docs/logs/2026/12-28.md` = 1，仍为原误记 725/721+4）；③而 WI8 closure 回执与 480bcb2 commit 均声称「计数叙事订正**已落计划与日志**」。真值 740+4 由 wi8kr-reverifier 与 wi9-deep-auditor 两次独立实跑互证（native 面同理：计划记 788（786+2），WI9 实测 786+2，WI7 767+2+19 自洽）。
- **Why this level**: 纯记录面，无行为影响，真值已被两次独立复跑钉死；但这是「claimed proof actually exists」的教科书形态——回执声称的订正在一个声称落点上不存在，且订正把对的基线改错、留下内部矛盾文本，后续任何人以计划行为基线做零回退对账都会误判。不到 P1（无 rework 或 live defect 路径，module map 状态列计数经 WI9 逐位核验为真），记 P2。
- **Why-new**: WI9 深审只核对了「门禁实跑计数 vs lead 给定基线 vs module map」三 surfaces 一致，未审计划/日志文本内部的计数叙事；WI8 复审产出的「订正」本身未被任何一方复读。WI9 F-1 是 import 披露口径问题，无关。
- **Suggested carrier**: WI12（订正计划验证行总数 725→740+4、基线字段还原 721+4；日志为 append-only，以追加勘误条目落 12-28.md；两处订正同一次编辑完成后由复审确认）。
- Disposition: → WI12

### F-2 · P2 · 测试计数人工转写事故已两次复发，AGENTS 规则 9 的促升（lesson / check 脚本）未发生

- **Anchor**: AGENTS.md 规则 9（「repeated error pattern goes lesson → reusable prompt → check script when it keeps recurring」）；事故证据 = F-1 全链 + `docs/audits/2026/2026-12-28-1200-wi9-stage1-deep-audit.md` §④注（「模块级 `-p entropy-cloud/nop-<m>` 过滤会跑出更宽集合（vfs 123）……后续回执引用成员计数应以包级求和或全树计数为准」）+ `docs/logs/2026/12-28.md` WI7 行（「成员目录 moon 解析 workspace 全量口径」——历次回执的「成员级四后端全绿」实为全树跑，非 module 作用域证明）
- **Evidence**: `docs/lessons/` 01–08 无一条覆盖计数转写/过滤语义；`tools/` 无任何「计数 vs 回执/module map 对账」检查脚本（仅 doc-references/timeliness/garbled/plan-receipt-format/plan-status/docmeta/reflect-drift/age-drift）；计数仍靠手抄进计划、日志、roadmap、module map 四个 surface，转写语义（全树 vs 成员闭包 vs 包级求和）无机器可判定口径。
- **Why this level**: 一次误记已被 F-1 记录；本条针对的是**它已构成复发族**（WI8 计划行 + WI8 日志行 + 订正再次写错基线字段，三轮人手均错或险错）而规则 9 的促升义务未履行。不阻塞（记录面），记 P2。
- **Why-new**: WI9 只把过滤语义宽口径作为 §④ 注记（「非成员缺陷」），未上升为复发模式与促升义务的判定；无既有 issue/lesson 覆盖计数转写。
- **Suggested carrier**: `docs/issues/` 一条（ISS-0044：测试计数转写复发、促升缺位；reopen trigger = 下一次回执计数与实跑不符），issue 内建议最小 check 面——`moon test` 输出数与 roadmap/module map 状态列的机械 diff 脚本（可挂 WI26 对账顺带落地）。如 lead 偏好 roadmap 载体，亦可入 WI12 一并处理。
- Disposition: → docs/issues/（ISS-0044）

### F-3 · P2 · 「nop-core error 域规范」被 4+ module 当作契约锚引用，但该规范无 owner 落点（owner-doc 缺口）

- **Anchor**: `modules/nop-serialization/src/{json,poly,record,xml,yaml}/*.mbt` + 对应包 README、`modules/nop-vfs/src/path/path.mbt` 均写「域 suberror，nop-core error 域规范：显式分类、可判别、raise 传播」；对照 `modules/nop-core/src/error/error.mbt`（仅实现，无规范文本）、`modules/nop-core/src/error/` 无 README；`docs/architecture/nop-moonbit-naming-and-packaging.md` 仅一行「错误类型用 `*Error` / `suberror`」
- **Evidence**: `grep -rln "error 域规范" modules/*/src` 命中 serialization 五包 + vfs path（另 README 多处）；`grep -rn "域规范" modules/nop-core/` 零命中——被引规范在 nop-core 及任何 architecture doc 中都不存在为可引用文本。跨模块错误约定（suberror 形态、raise 受检、ErrCtx 同形桥接）实际靠仿写传播，无 owner 面；nop-vfs 更是在零 nop-core import 的前提下引用该规范。
- **Why this level**: 现状行为一致（WI9 ② 已核谱系成立），但约定无 owner 意味着阶段 2+ 新 module 的 error 面无对账依据，漂移只能靠审计事后抓——正是本 roadmap 自己定义的 owner-doc 缺口形态。记 P2（clarity/consistency/robustness）。
- **Why-new**: WI9 ② 验证了「谱系成立」，但未问「谱系所引规范是否存在于 owner 面」；ISS-0005（owner docs stale vs code）方向不同（是 stale，此处是缺失）。
- **Suggested carrier**: WI26（跨层契约一致性对账时把「错误域规范」落为明确 owner——最自然是 `docs/architecture/` 契约文档一节或 nop-core error 包 README；若 WI26 范围不容，转 `docs/issues/`）。
- Disposition: → WI26

### F-4 · P2 · 上游保真探针未钉 commit：保真证据对移动 worktree 不可复现（弱证明 / ISS-0013 族复发）

- **Anchor**: `docs/audits/2026/2026-12-28-1200-wi9-stage1-deep-audit.md` §①/§Provenance（「上游 worktree `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 只读探针」——通篇无 pinnedCommit / 文件 hash）；对照 `docs/logs/2026/12-28.md` WI25 行：同一共享 Nop worktree HEAD 已实测移动（`74cb4db6`→`5b0e96ca`，inventory 漂移 −160），nop-compat 侧全部探针记录均带 `pinnedCommit`
- **Evidence**: 本次复核探针文件**当前**仍实存且锚点成立：`nop-graph/nop-graph-core/.../algorithm/PageRank.java`（`DAMPING_FACTOR = 0.85` @ :16，:68–69 悬挂重分配式与 WI9 引文逐字一致）、`nop-kernel/nop-jpath/JsonPathParser.java`、`nop-core-framework/nop-security/{SecurityConstants.java,key/,rsa/,utils/}`、`nop-kernel/nop-dataset/` 均在——即**此刻**保真主张可证；但该 worktree 是共享移动面（WI25 已被其咬过一次 inventory-check exit 3），任何未来复核对账都可能因上游前进得出与冻结报告相异的比对结果而无从裁决是「漂移」还是「当初如此」。
- **Why this level**: 审计证据的可复现性缺陷，非行为缺陷；nop-compat 侧已有 pinnedCommit 惯例可循而 stage-1 module 交付与 WI9 审均未沿用。记 P2。
- **Why-new**: WI9 记录了探针方法但未钉版本；ISS-0013（scratch evidence not reproducible）是 prototype scratch 场景，本条是 stage-1 owner module 的保真证据面，无既有 carrier。
- **Suggested carrier**: `docs/issues/`（建议并入 ISS-0044 所在批次为独立一条：上游探针必须记录 pinnedCommit/文件 hash；reopen trigger = 下一次保真对账因上游移动无法复现）。若 lead 愿意，亦可作为 WI26 对账的前置条款。
- Disposition: → docs/issues/

### F-5 · P3 · 「声明未消费」依赖的权威对账点留在 module map §6 deps 行，披露却三处复制进 README（漂移面放大）

- **Anchor**: `docs/architecture/nop-moonbit-module-map.md` §6（`nop-vfs` deps 列 `nop-core`、`nop-jpath` deps 列 `nop-core`、`nop-serialization`、`nop-security` deps 列 `nop-core`——均为包级零消费名义边）；`modules/nop-vfs/README.mbt.md` 依赖方向段、`modules/nop-security/README.mbt.md`、`modules/nop-jpath/README.mbt.md` 三处各自的「本期未消费」披露句
- **Evidence**: WI10 修法选择了三份 README 各加一句同形披露（如 vfs：「本期五包未消费其面……与 nop-security/nop-jpath 披露口径统一」），module map deps 行未动。同一事实现存活于 4 个 surface；WI26 对账时改 deps 行则 3 份披露句须同步，漏一处即 F-1/WI16 同族的漏改复发（lesson 08 的多点引用链条款）。
- **Why this level**: WI9 F-1（披露口径不一致）已修结；本条是其下游结构问题——权威面（module map）与披露面（README×3）的关系应收敛：deps 行标注「名义/对账」或披露收单点，其余引用。纯文档一致性，P3。
- **Why-new**: WI9 F-1 审的是「披露有无/口径是否一致」；本条审的是「修完后遗留的复制结构与权威面错位」，且 WI9 明示待 WI26 对账——本条即给 WI26 的具体输入。
- **Suggested carrier**: WI26（deps 行按消费事实改写或标注名义边；README 披露收敛为指向 module map 的单点引用）。
- Disposition: → WI26

## Provenance（who / when / how）

- **Who**: wi11-open-auditor，冷启动独立开放式审计（本会话首次读取被审对象与全部记录面；非 wi9-deep-auditor、非 wi1kr–wi8kr、非 lead）。
- **When**: 2026-12-28 05:31–05:5x（Asia/Shanghai），审计 HEAD `089af28`，工作树仅本报告新增。
- **How**: 对抗阅读优先——不重跑全量门禁（WI9 已独立复跑且本审未发现其证明链疑点），实跑的核验面：`git show 480bcb2`（订正 diff 逐行）、`docs/logs/2026/12-28.md` WI7/WI8 行链式算术核验、`grep -c "725"` 日志订正缺位、全 module `moon.mod` 声明 vs `moon.pkg` 消费机械对账、`grep "error 域规范"` owner 面反查、上游 worktree 只读 `find/grep`（PageRank.java :16/:68–69、JsonPathParser.java、SecurityConstants.java 实存）、nop-security sig 包 README↔`pkg.generated.mbti` 抽查一致。`NOP_PG_LIVE_TESTS` 未设，未运行任何上游 Java。
