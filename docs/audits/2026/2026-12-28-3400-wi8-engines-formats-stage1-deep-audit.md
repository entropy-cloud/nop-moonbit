# WI8 独立深度审核（阶段 1：M1 的 7 个引擎 module）— nop-engines-formats

- 日期：2026-12-28 · 审计者：nef8-deep-auditor（冷启动独立，非 nef1–nef7 任一角色，非其它 roadmap 审计者）
- HEAD：`bd282b5`（与预期一致）· 环境：`NOP_PG_LIVE_TESTS` unset · 上游探针 worktree 仅只读
- 范围：`modules/nop-rule` `nop-wf` `nop-task` `nop-job` `nop-batch` `nop-retry` `nop-tcc` + 7 份 plan + module map §6.5 行 + roadmap/log 证据口径
- 结论：**pass-with-findings（无 P0/P1；P2 ×2、P3 ×2）**

---

## Findings（按严重度，每条单一 carrier）

### P0
无。

### P1
无。

### P2

**F-1 module map §6.5 deps 列违反本表 L126 对账口径（WI26 裁决）——三个 declared-unconsumed 边未标「声明未消费（理由）」。**
- 事实：map L126（WI26 对账裁决）钉定口径「deps 列 = moon.mod 声明边；包级零消费的边行内标『声明未消费（理由）』」，nop-vfs/nop-jpath/nop-ioc/nop-plugin/nop-codec 行均已照此标注。实测（moon.mod × 各包 moon.pkg × `@alias` 消费 grep）：
  - `nop-job`：moon.mod 声明 `nop-core`，src/cron 无 import、src/exec 仅 import `nop-job/cron`——nop-core 包级零消费；
  - `nop-batch`：moon.mod 声明 `nop-core`，src/shard 仅 import `moonbitlang/core/bigint`、src/chk 无 import——nop-core 包级零消费；
  - `nop-tcc`：moon.mod 声明 `nop-core`，两包零 import（README L55-56 已按「声明依赖，WI11 先例形偏离登记」披露，但 §6.5 行未用口径标记）。
  - 对照组：nop-rule/nop-wf/nop-task 的 nop-core/nop-xlang 声明均有包级真消费（`@vae`/`@xlang` grep 命中）；nop-retry 零声明零消费 ✓。
- 影响：deps 单点对账面失真——WI32 跨层对账会再次踩到（ISS-0044/lesson-11 族复发风险）。
- Carrier：本 roadmap WI9（按报告修复，改 §6.5 三行；或显式移交 WI32 对账，二选一不得双记）。
- Why-new：prior WI13/WI26 对账只覆盖当时已交付 module；三行均为 WI2–WI7 新交付（or 本期改写后未按新口径复核），prior 报告/issue 无此三条记录。

**F-2 nop-retry module README 缺 ISS-0045 path@commit 探针钉——7 个 module README 中唯一缺钉者。**
- 事实：`modules/nop-retry/README.mbt.md` 全文无 `ISS-0045`/commit pin/探针锚节（6 个同侪 README 均有「契约来源（上游只读探针锚，path@commit 钉定，ISS-0045）」节）；pin `5b0e96ca…` 只落在 plan L16 与两个包 README（src/policy/src/exec L5）。ISS-0045 追记 2（WI27 澄清）确立「README 钉形」为登记口径，module README 是保真声明的第一引用面。
- 影响：该 README 单独被引用时（map deps 列单点引用链）保真时间锚缺失；与同批 6 module 不一致（sibling-parity 缺口）。
- Carrier：本 roadmap WI9（补一节契约来源钉定，与同侪同形）。
- Why-new：nop-retry 为本期 WI6 新交付；ISS-0045 追记 2 清点对象是其它 roadmap 的历史 module，未含本期 7 module 全查。

### P3

**F-3 WI4 plan 任务行（L50）测试计数陈旧：「cron 5 测试 + exec 7 测试」，实态 cron 5 + exec 8 = 13。**
- 复核：reverifier 回执（plan L115）与 closure 回执（L118）均已按 exec 8 记录，权威记录面（回执）正确；任务行属计划期文本。机械 grep 证实 13 处 `test` 声明（cron 5 + exec 8），四后端全绿，无用户可见面失真。
- Carrier：登记即可——plan 回执区为 append-only，不建议改历史任务行；在 WI复盘/WI9 处理时以「回执计数为准」一句话登记，或作为 lesson-09（test counts and receipt hygiene）既有规则的已覆盖实例跳过。

**F-4 WI复盘 preview：7 module 无 dead code / 无 TODO 残留 / 命名一致（INV-E*/INV-S*/INV-C*/INV-J* 分配符体系统一），未发现需行为变更项。**
- Lesson 候选逐条裁决：本期五项上游面纠正（wf 无 SignPolicy enum / wf Evidence Weighted 公式错 / wf 退避 off-by-one / job 无 dependsOn / tcc 无 XID）均为「Evidence/盘点二手文档 vs 上游一手源」差异——lesson 12（evidence must be probed primary source）已完整覆盖，**不另立新 lesson**（已在各 README 关键发现节登记，形态正确）。
- 新候选（弱，观察级）：「sibling-parity 检查」——同批交付的 module README 结构面（契约来源钉定节/降级表/计数声明）应做一次横向 diff，F-2 即其漏网实例；建议留 WI复盘（WI31）作为 checklist 一行，暂不晋 lesson/guard。

---

## 全量门禁复跑（实跑 RAW，HEAD bd282b5）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` | exit 0（增量缓存 pass，"no work to do"） |
| `moon check --deny-warn --target all` | exit 0 |
| `moon fmt --check` | exit 0 |
| `moon test --target all` | wasm **1501**/1501 · wasm-gc **1462**（1458 passed + 4 unsupported）· js **1464**/1464 · native **1506**（1504 + 2 unsupported）——与 WI7 交付基线逐位一致，零回退零失败 |
| `node tools/check-test-counts.mjs 1501,1462,1464,1506` | exit 0 |
| 成员级抽检（nop-tcc、nop-wf，`cd modules/<m> && moon test --target all`） | 均走 moon.work 全树口径，四后端数值同上，全绿 |
| 机械 per-module 测试计数（grep `test "` 实数） | rule **25** / wf **28** / task **34** / job **13**（cron 5+exec 8）/ batch **35** / retry **13**（policy 7+exec 6）/ tcc **27**（model 9+exec 18）——与 map §6.5 行及各 plan 回执声明逐条吻合（合计 175） |
| age-docs 三检（age-drift / check-doc-references / check-docs-garbled）+ check-doc-timeliness + check-log-order | 全 exit 0 |
| `check-plan-receipt-format.mjs docs/plans/nop-engines-formats` | 7 plans scanned · 7 Draft Review Record · 0 malformed · exit 0 |
| `plan-status.mjs --check`（7 份逐份） | 全部 **delivery-ready**（Git payload check still required 提示为只读证明门，符合口径） |

## 语义面复核（7 module 全查 + 2 module 深抽）

- **深抽 1：nop-wf transition/vote**（src/exec/exec.mbt 亲读 643 行）：`transition` 单调终态守卫（`from.is_terminal()` 头拦截，终态不可离开不可回迁）+ 动作级允许集逐分支穷尽（ActStart…ActCancel；签署/委派动作不驱动步骤状态）；`VoteLedger.record` 双守卫（终态 ≥40 拒绝 + `(stepId,actor,action)` 幂等键 EDuplicateVote）；`tally` 排除 excluded 成员、非本组票不计入、remaining=total-approved-rejected；`vote_group_complete` 双阈值 OR（绝对权重 ‖ 有效比例）、`effective_percent` 缺省 0.5 / Weighted 形 −1 禁比例分支；`backoff_ms` = 60s×2^(failures-1) 封顶 1h（shift 12 上限、<1 归一）——与 README 登记的源形纠正（off-by-one 修正后形态）一致；`evaluate_due` 经 `@xlang.eval(Expr, Env)` **真消费** nop-xlang，EDueEval 错误面。
- **深抽 2：nop-tcc 路由**（src/exec/exec.mbt 亲读 633 行）：`end_async` 方向优先四段路由（CONFIRMING/CONFIRM_FAILED→强推 confirm；CANCELLING/CANCEL_FAILED→强推 cancel；timeout∧undirected→cancel（1.6-C6-015）；rollbackOnly‖exec_failed→cancel 否则 confirm）——非朴素 all-confirm/any-cancel ✓；`do_cancel`/`do_confirm` 互斥守卫对称；`begin_confirm` 重入闭集 {TRY_SUCCESS, CONFIRMING, CONFIRM_FAILED, CONFIRM_SUCCESS}；`begin_cancel` 走 `is_branch_cancellable`（null→false，TRY_SUCCESS 可取消）；`finish_*` 结果面按上游 :60-90/:112-123/:146-167 逐行（含 BizFatal→BIZ_CANCEL_FAILED、timeout 双终态名）；聚合保守（cancel：BIZ_CANCEL_FAILED> CANCEL_FAILED> TIMEOUT_FAILED 映射 > 未决可驱动→CANCEL_FAILED；confirm：遇 cancelled 分支 EInvalidPhase 抛错不折叠）；全部状态写经注入 `TccRecordStore` CAS（0 行→ECasConflict），首跳方向写 ≤3 非 CAS 重试、CAS 冲突结构性短路；null 脏分支跳过（:273-277 WARN 投影）。16 值 TccStatus 单 enum 无 XID 值对象 ✓。
- **宿主边界（7 module 降级表全查）**：锁（wf 条带锁/DB 乐观锁）、线程（wf/task/batch 扫描器与调度线程）、持久化（tcc 注入 Store、batch 注入 BatchStateStore+InMemory 可降级、wf/task 账本）、选主/集群协调（job/batch）全部落降级表为宿主，无意外实现 ✓。
- **状态机/表达式契约**：wf 14 态自建 StepStatus+transition（不复用 nop-state-machine，README/plan 双登记）；task 8+9 态双守卫 + TIMEOUT=EXPIRED 别名钉定；batch int 常量梯七值 + 派生函数；tcc 自有 16 值 enum。`@xlang` 真消费：rule（tree.mbt L301 eval + L124 OExpr）与 wf（exec.mbt L525 eval）实锚 ✓。
- **零 import 偏差**：nop-retry moon.mod 无 import 块、两包零外部 import ✓（纯逻辑零 import 声明成立）；nop-tcc nop-core declared-only（README L55-56 登记 ✓，map 行标记缺口=F-1）。

## 证据口径复核

- 7 module README：6/7 带 ISS-0045 path@commit 契约来源节（nop-retry 缺=F-2）；保真/降级表齐备。
- 7 plans：receipt pairing 完整（author=lead / reviewer / executor / reverifier / closure-auditor 五方互异逐 plan 记录），`plan-status --check` 逐份 delivery-ready，`check-plan-receipt-format` 0 malformed。
- roadmap 勾选 WI1–WI7 与 log（`docs/logs/2026/12-28.md` WI1–WI7 节、含门禁 RAW 尾行与基线 +27/+13 等差）一致；`docs/logs/2026/12-28-nop-parity.md` 按 worktree-slug 规则落位（ISS-0051 口径）。
- module map §6.5 本期五行（nop-wf/nop-task/nop-batch/nop-retry/nop-tcc）deps 实态订正均在（WI13/WI26 形）；遗留标记缺口=F-1。
- 本 roadmap `## Deep Audit Record` 目前为空——本报告回执由 coordinator 落入。

## Dedup（why-new 汇总）

- prior `docs/audits/2026/` 全部为其它 roadmap（foundation/ai-toolchain/data-service/guide）记录，无 engines-formats 7 module 的先期阶段审计；WI1–WI7 的 closure/review 证据只在 plan 内，本报告为该阶段首个独立深度审计——无重复面。
- ISS-0044（测试计数转录）：本期机械复数全吻合，无复发（F-3 为计划期陈旧文本非转录错误）。ISS-0045（探针钉）：6/7 已按追记 2 口径钉定，F-2 为新交付面缺口。ISS-0046–0051 与本期无交集（error-domain/example-slice/count-gate/payload-replay/log-slug 均未复发）。
- lessons 01–13：lesson 09/11/12 均按既有规则正常消费（F-1/F-2/F-3 分别是 lesson-11、ISS-0045 形、lesson-09 族的**新实例**而非既有记录复读）；无新 lesson 晋级（F-4 裁决）。

## 抽查文件锚（复核可复现）

- `modules/nop-wf/src/exec/exec.mbt` L62-150（transition）/L155-157+L163-167（vote_key/ledger）/L238-308（tally/complete）/L489-505（backoff_ms）/L518-526（@xlang eval）
- `modules/nop-tcc/src/exec/exec.mbt` L6-37（Store CAS trait）/L42+L323-347（首跳重试）/L49-71（可取消/可 confirm 闭集）/L216-239（begin_confirm）/L411-458（聚合）/L480-550（do_cancel/do_confirm）/L560-588（end_async 路由）
- `modules/nop-retry/moon.mod`（无 import 块）；`modules/nop-{job,batch,tcc}/moon.mod` + 各 `src/*/moon.pkg`（F-1 实测）；`docs/architecture/nop-moonbit-module-map.md` L126/L182-188（口径与本期行）
