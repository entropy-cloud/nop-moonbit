# Lesson 10: 回执 fixed-point 续期流——执行后再编辑计划面须收敛后提交

> Date: 2026-12-28
> Severity: low（流程卫生；WI1/WI13/WI15/WI21/WI25 五处回执重复同一处理句式，WI29 F-7② 登记）

## 场景 / Scenario

计划回执（`- pass <key> <runId> exit=<n> payload=<hash>` 行）携带对计划文件与其交付路径集的快照哈希。执行后对计划面（Execution 叙事、阶段勾选、验证行补录）做任何再编辑，都会使已写下的 payload 失配——哈希写进哈希所覆盖的文件自身，形成自指。

## 根因 / Root Cause

- payload 行在文件内自指：先算哈希再落行，落行又改变哈希输入。
- 收敛条件不明确时，执行者反复「改文 → 重算 → 再改」却不知道哪次算数。

## 正确做法 / Correct Practice

1. **豁免面是机器钉定的**：`tools/commit-plan.mjs` 的 snapshot 对计划文件做豁免行剔除后再归一化——`- pass ...` / `- payload ...` 行、Closure 的 `- dispatch audit ...` / `- accepted ...` 行均在豁免集内。写回执时先确认落点行属于豁免面（回执的合法落点：计划 Verification 节的 pass/payload 行 + Closure 的 dispatch/accepted 行），豁免面内编辑不改变哈希。
2. **converge-then-commit 环**：全部内容编辑（含叙事与勾选）先写完 → 再跑 snapshot 计算哈希 → 只把哈希写进豁免行 → `plan-status --check` + `commit-plan` 复算验证一致。哈希永远最后写；任何豁免面之外的回补编辑都要重跑整环。
3. **复审快照同理**：reverifier 复算 snapshot 时按同一豁免口径对账；payload 失配先查「豁免面之外的编辑」，再查路径集差异，不要先怀疑哈希算法。

## 替换轮卫生（2026-12-30 WI14 增补，WI9/WI16 malformed-token 残留族）

4. **每轮替换后 64 字符逐条核验**：多轮文本替换写哈希 token 时，每完成一轮替换即对本轮产物逐条核验 `[0-9a-f]{64}`（`grep -cE '[0-9a-f]{64}'` + 非法残留 grep 双向），防 doubled suffix、中间收敛值残留、截断形混入。
5. **snapshot 前被替换旧 hash inventory 扫描**：写 payload 前对全部交付路径做一次被替换旧 hash 的全文件 inventory 扫描（旧值 grep 应零命中），并核验 empty-hash wipe（空串替换吞掉合法 token）风险——旧 hash 残留即回执失真，必须在收敛前清零。

## 日志 prose 零字面 hash（2026-12-31 WI12 增补，WI11 closure F-1 先例）

6. **slug 日志/叙述 prose 禁引字面哈希值**：日志（及一切叙述性 prose）写下游长哈希字面量即「写入即变自指」——该值是对包含日志自身在内的路径集快照，落笔瞬间即失配（WI11 复审 F-1：slug log Phase 4 条目引字面 hash 自指矛盾，WI11 计划 `## Closure Findings` 复审 F-1 行在案）。日志表述一律用指称形（「payload 不动点双跑逐位一致」「不动点值以计划 ## Verification proof line 为权威」），权威值只落计划豁免面 proof line 一处；lesson 10 顶部「场景」节所述自指问题在日志面同样成立，且日志无豁免行机制、无法收敛。

## 判定规则 / Decision Rule

**回执哈希是终态描述不是过程记录：先收敛内容，后写哈希；重放（重算 snapshot）必须逐位一致。重放不一致时，第一步永远是 diff 出豁免面之外的变更。**

## payload 不动点作未提交收敛工作的灾难复原完整性证明（2026-12-31 WI14 增补，WI13 收口事故先例）

上述规则承载的是写入侧纪律（哈希最后写、豁免面外编辑重收敛）。本条增补的是**恢复侧用法**：当工作树内一批未提交交付物被事故性破坏（如门禁复跑中误执行工作树破坏性 git 命令回滚已跟踪脏文件）时，payload 不动点双跑可作**复原完整性的字节级证明**——从事会话逐字捕获 diffs 复原后，对同一 canonical 路径集重算 snapshot 两次逐位一致，即证明复原态与事故前已审态字节等同，全部已完成的审计结果保持有效，无需重审。先例：WI13 复审者门禁复跑误回滚 25 个已跟踪脏文件（未跟踪文件幸存、无已提交副本），复原经不动点双跑字节级证明收口（WI13 计划 `## Closure Findings` 事故记入行在案）。

**判定规则补充**：复原证明成立的三个前提——①复原源是逐字捕获的 diffs（非记忆重写）；②路径集与事故前 canonical snapshot 路径集恰等；③双跑复现且与事故前已写下的 payload 值一致（或与已审计 pass 行对账一致）。任一前提缺失，复原态视为未证明，审计重跑不可省。本条不改变写入侧纪律：不动点是证明工具，不是免收敛许可。

## 相关文件 / Related Files

`tools/commit-plan.mjs`（snapshot/payloadText/exemptIndexes）、`docs/lessons/09-test-counts-and-receipt-hygiene.md`（回执机器语法与计数卫生）、WI1/WI13/WI15/WI21/WI25 计划回执（同一 converge-then-commit 句式的五处先例）。

## 交付后重放衰减（post-delivery replay decay）

上述「重放必须逐位一致」只在**交付时刻**成立。交付后两类合法变更都会使已写下的 payload 永久不可重放（WI16 F-3，两例抽样实测）：①paths 集内共享文件（如共享日文件）被后续 WI 合法改写 → 重算哈希漂移；②paths 集含交付时被删除的文件 → `commit-plan.mjs --snapshot` 对删除路径硬失败，此后任何 HEAD 均无法重算。

**判定规则补充**：`plan-status --check` 恒显 "Git payload check still required" 是交付后衰减的常态而非回执造假信号；交付后重放失配，第一步先 diff paths 集共享文件的后续变更与已删路径，再谈哈希。工具面修复（base-commit 重算 / 删除路径豁免 / plan-status 两态区分）见 `docs/issues/ISS-0050-payload-post-delivery-replay-decay.md`，不在本 lesson 重复。
