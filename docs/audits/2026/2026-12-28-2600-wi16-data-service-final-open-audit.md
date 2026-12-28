# WI16 独立开放式审核报告（最终） — nop-data-service（冷启动独立，对抗式终态审查）

- 日期：2026-12-28（Asia/Shanghai，2600 档）
- 审计者：wi16ds-open-auditor（冷启动独立；非 wi14ds-deep-auditor/wi5ds-deep-auditor/wi7ds-open-auditor/wi13ds-reconciler，非本 roadmap 任一 wi*ds-executor/reverifier/closure-auditor，非 lead，非前 roadmap 任一审计者）
- HEAD：`fb02a3b`（工作树 clean）
- 工具链：`export PATH="$HOME/.moon/bin:$PATH"`；`NOP_PG_LIVE_TESTS` 全程 unset
- 方法：`docs/skills/common/open-ended-audit-prompt.md` verbatim；对抗式角度按委托面（ISS-0044 家族端态 / 弱证明 / 脆性路径 / owner-doc 缺口 / 重复失败模式 / WI18 就绪度）
- Dedup 基线：docs/audits/2026/ 全部 32 份（尤其 2200-wi5 深审、2300-wi7 开审、2400-wi13 对账、2500-wi14 深审）、docs/issues/ ISS-0001..0049（含 ISS-0044 追记 1/2/5、ISS-0045 追记 2、ISS-0048/0049）、docs/lessons/ 01–10、roadmap Deep Audit Record 叙事行（M2 区 L27–L36）

## Verdict

**passes open-ended audit**（P0 = 0，P1 = 0；P2 4 + P3 3；全部 findings carrier = WI17 或 docs/issues/ 追记，均不阻塞行为面）。全量计数门禁独立实跑逐位合 WI14 基线（**wasm 1326 / wasm-gc 1287=1283+4 / js 1289 / native 1331=1329+2**，`node tools/check-test-counts.mjs 1326,1287,1289,1331` exit 0——该脚本实测会实跑 `moon test` 抓 tail 行，非纯对账）；8 plans `plan-status --check` 全 delivery-ready；module map §6.3–§6.4 与 WI13 两处 deps 修复（nop-biz `nop-ioc`、nop-rpc serialization/biz 措辞）在 HEAD 一致；lesson 10 已把 payload-renewal 定点流持久化（委托问询答案：**在 docs/lessons/10，非 chat 专属**）。

---

## Findings

### F-1（P2）roadmap `## Deep Audit Record` 节为死节——WI14 回执从未落入，勾选与提交说明却声称已记

- **Anchor**：`docs/roadmaps/nop-data-service-roadmap.md` L103 `## Deep Audit Record` 标题之后到文件尾（L104）**零内容**；WI5/WI7/WI13 的回执索引/叙事实际位于 M2 工作项区（L27–L36），从未出现在该标题下。
- **Evidence**：WI14 行的验收要件明文含「回执记入本 roadmap `## Deep Audit Record`」；WI14/WI15 已 `[x]`，HEAD 提交 `fb02a3b` 说明自称 "WI14 final deep audit record"——但 roadmap diff 只有 checkbox 翻转（4 行），DAR 节零增行；WI14 报告 L32 观察称「`## Deep Audit Record` 现态：WI5/WI7/WI13 三行索引+叙事在案，非空置」——**锚点失准**（三行在 M2 区，标题下为空），且其尾注 paste-ready 行只存在于审计者→lead 的 chat 回执，未落任何文件。唯一在案的 DAR 行是 WI14 交付时**计划在内**的 future 动作。
- **Severity**：P2——ticked WI 的显式交付要件未满足 + 提交说明/报告观察与文件实态双向失配（ISS-0044 追记 1「声称已修未 grep 验证」家族新实例）；非行为缺陷。
- **Why-new**：WI7 F-1 只覆盖「DAR 空置」一轮且其修复（WI8）把索引行落在 M2 区而非标题下——问题形态（死节头）实际未被修复，仅被绕过；WI14 F-1 只覆盖 WI13 日志节；无任何前审覆盖 WI14 回执自身的落地完备性。
- **Carrier**：WI17（lead 落 WI14 回执行——置于 M2 索引区与既有四行同列，或真正回填 DAR 标题下并迁移全部索引行，二选一后删除死节头/或在节下注明「索引见 M2 区」单点口径；同时订正 WI14 报告 L32 观察的锚点失准注记）。

### F-2（P2）module map §6 intro 状态图例被坏替换损坏成自指乱句——已入已交付提交且连续 4 轮本面审核零检出

- **Anchor**：`docs/architecture/nop-moonbit-module-map.md` L124 尾段：状态图例被替换为 「`已提升为正式 module modules/nop-xdefs（WI13）` = 05 文档**已已**提升为正式 module modules/nop-xdefs（WI13）可移植核心、尚无方案/原型」——被替换词与替换值叠写、语义自指（本应类似「`已提升为正式 module` = 05 文档所述能力已可移植核心落地」）。
- **Evidence**：`git log -S` 钉定引入提交为 `154619c`（**kernel-runtime** WI13 tick 的 owner-doc 同步，非本 roadmap 交付引入）；但该行位于本 roadmap 的 owner 权威面（§6 intro 图例），WI5 F-1/F-2、WI6、WI13 F-1/F-2、WI14 四轮审核全部只锚 §6.3–§6.4 行，intro 图例零覆盖；`check-docs-garbled --blocking` 只查编码乱码，语义叠写不拦。
- **Severity**：P2——owner-doc 权威面图例乱句长期在案；ISS-0044 家族「静默替换滑损直接落交付提交」的又一实锤（追记 2/5 之后的第 3 个落地实例），且暴露 §6 intro 为多 roadmap 共写面的审核盲区。
- **Why-new**：所有前审（含 WI14 观察项）均未扫 §6 intro；ISS-0044 各追记未登记本实例。
- **Carrier**：WI17（本 roadmap 触碰 module map 时顺手修复图例句，grep 验证「已已」清零）；并按 ISS-0044 追记格式补追记（引入提交 154619c、四审零检出事实）。

### F-3（P2）payload 定点在交付后不可重放——两例抽样全部失配/失败，lesson 10 的「重放必须逐位一致」只在交付时刻成立

- **Anchor**：抽样 2 份已交付 plan 在 HEAD `fb02a3b` 重算 snapshot：
  - WI1（`2026-12-29-0600-wi1-nop-dao-plan.md`，payload `f49e9abf…`）：**硬失败**——`commit-plan.mjs --snapshot` 报 `git cat-file failed: path 'modules/nop-eql/src/driver.mbt' does not exist`；其 paths=[17] 含交付时被删除的文件，snapshot 工具对删除路径无豁免/容错，此后任何 HEAD 永久无法重放。
  - WI12（`2026-12-29-1300-wi12-nop-service-plan.md`，payload `c04a7e12…`）：重算得 `21f29bfd…` ≠ 存储值——paths 含 `docs/logs/2026/12-28.md` 与 `docs/issues/ISS-0048…`，被本 roadmap 后续 WI14/WI15 合法交付改写。
- **Evidence**：`plan-status --check` 8/8 恒显 "Git payload check still required"——即全部 8 个交付的 payload 门在交付后处于**永久不可结清**状态；端到端可验证性完全依赖交付时刻各 actor 的回执主张（而 ISS-0044 追记 5 已证明该主张链可出假）。lesson 10 只覆盖「执行后再编辑→提交前收敛」，未登记交付后重放衰减。
- **Severity**：P2——证据体系脆性：快照对「自交付起任何后续合法编辑/文件删除」零容忍且无重锚机制；不是本次交付的转写错误（抽样两份回执内哈希 64-hex 全形、pass 行间零不一致——ISS-0044 端态抽查通过）。
- **Why-new**：lesson 10、ISS-0044 全部追记、WI13/WI14 报告均未登记「交付后重放不可行/工具对删除路径硬失败」；无先例审核跑过交付后重算。
- **Carrier**：`docs/issues/` 新记录（tools backlog：commit-plan snapshot 支持 base-commit 重算或对已删路径豁免 + plan-status 区分「交付时已验」/「当前可重放」两态）；WI18 可顺势消费为 lesson 候选。

### F-4（P2）日志日期组失序第 3 例复发——2026-12-29 节埋在 12-28 组中部

- **Anchor**：`docs/logs/2026/12-28.md` L194 `### 2026-12-29 — WI5 阶段 1 深度审核 + WI6 修复（补记 WI8 F-2）` 夹在多条 12-28 节之间（L190–L192 为 kernel WI14kr 交付叙事）；12-29 组的正确位置在文件顶部 L1–L35（WI12→WI11→WI10→WI9→WI1 已按 WI7 F-5 修复归位）。
- **Evidence**：guide 规则在案（`docs/age-guides/log-writing.md` L21「append new `### YYYY-MM-DD` sections at the top (reverse chronological)」）——规则已写、执行三度失序（WI28 F-2 家族 / 本 roadmap WI7 F-5 / 本次）；按 AGENTS 规则 9，三振应晋级 check 脚本，目前 lessons/ 无对应 lesson、tools/ 无日志序检查脚本。
- **Severity**：P2——重复失败模式未按规则 9 晋级；非行为缺陷。
- **Why-new**：WI7 F-5 只修 WI1 一节；WI15 F-1 修 WI13/WI14 节归位（本节恰是其同批遗漏——WI15 复审只查了新补的两节）；WI14 报告 L33 复证「WI1 归位」时未扫全文件其余 12-29 节。
- **Carrier**：WI17（该节移入顶部 12-29 组末位）；WI18 lesson 候选 + tools 候选（check-log-order：按节头日期分组单调性校验）。

### F-5（P3）两份 Evidence owner 文档零交付指针——query-rpc-dto.md / persistence-and-orm.md 未记录端口落地

- **Anchor**：`docs/moonbit-guide/05-nop-platform/query-rpc-dto.md` 全文零 `nop-query`/`nop-rpc`/`modules/` 命中；`persistence-and-orm.md` 零交付指针（仅上游 Java 语料统计 L172 等）。
- **Evidence**：两者是 roadmap WI2/WI3/WI4/WI11 行的 Evidence 权威面；姊妹文件先例在案（nop-ai-toolchain WI13 F-4 曾给 05-nop-platform 三文件头部加「已交付 modules/nop-*」指针行）——本 roadmap 四个引用面未同步同款指针，读者从 Evidence 文档无法发现端口已落地。
- **Why-new**：WI7 F-4 修的是 Current Baseline 时态；WI13at 指针模式未覆盖 data-service 面两文件；WI14 证据口径节未查 Evidence 文档反向指针。
- **Carrier**：WI17（两文件头部各加一行交付指针，权威状态仍单点在 module map §6.3–§6.4，one-fact-one-surface 不破）。

### F-6（P3）`project-context.md` live 测试行计数过时——"12 live tests" 不含 examples/nop-service live smoke

- **Anchor**：`docs/context/project-context.md` L53「run the 12 live-database tests (pg_crud 9 + graphql_exec 3)」；HEAD 另有 `examples/nop-service/src/pg/live_wbtest.mbt` 1 个 live 测试（`NOP_PG_LIVE_TESTS=1` 门），行内未计。
- **Why-new**：ISS-0048 登记的是 CI 缺口；WI14 后端矩阵只复证 skip 路径；无前审对 project-context 计数行做端态对账。
- **Carrier**：WI17（一行计数订正）。**残留未知**：全仓无任何 `NOP_PG_LIVE_TESTS=1` 实跑记录（docs/logs/ 全 grep 零命中）——nop-service 的「集成」证明目前全部为离线路径，live pg 冒烟从未绿过任何一次记录在案；披露诚实（README/ISS-0048 双披露），列为本审 residual watch。

### F-7（P3）日志面归属与 guide 正文歧义——roadmap 交付写共享日文件而非 slug 文件

- **Anchor**：guide L21「roadmap-scoped work appends to its slug-suffixed file…When in doubt, use the slug file」；本 roadmap WI1–WI15 全部日志节落在共享 `docs/logs/2026/12-28.md`，`12-28-nop-data-service.md` 不存在。
- **Evidence**：交付在主 checkout 直做（非独立 worktree），共享文件字面合规性存歧义；但同文件被 8 个 roadmap 并写正是 F-3（payload 路径集共享文件漂移）与 F-4（组序失序）的温床。
- **Why-new**：ISS-0036 为旧日志纪律问题；本实例为 guide 文句与多 roadmap 共写实践的结构性张力，前审未登记。
- **Carrier**：`docs/issues/` 记录或 guide 澄清一行（主 checkout roadmap 交付是否豁免 slug 文件规则），随 WI17/lead 裁决。

---

## 对委托问询面的直接回答（非 findings）

- **ISS-0044 端态**：抽样 WI1/WI12 两份交付回执——pass 行间哈希全形一致、无计数/哈希转写滑损；本 roadmap 8 交付**零新实例**。但发现两例家族变体落在他处：F-2（图例坏替换，154619c 已入提交）与 F-1（声称已记 DAR 实未记）。
- **ISS-0049 仍 open、无新载体**：`tools/check-test-counts.mjs` 仍不在 `.github/workflows/` 与 pre-commit（grep 零命中）；无参默认基线仍 `1031,992,994,1036`（L4/L9），现真值 1326,1287,1289,1331——继续由 ISS-0049 追踪，本审不另立载体。附注：该脚本实测会实跑 `moon test` 抓 tail（本次 exit 0 逐位合基线），手动调用时是真实门。
- **弱证明扫描**：三处 stub-only 面的降级表**诚实**——dbtool `DbProbe` priv trait + FixedProbe stub（README L48「JdbcMetaDiscovery=宿主降级」）；rpc invoker 注册表 + 「目标端 op 注册解析=宿主」（README L21）；WI12 live 门缺省 skip + ISS-0048 双披露。未发现虚称 live/集成已验的表述；live 路径零实跑记录列 residual（F-6 附注）。
- **脆性路径**：lesson 10 已把 payload-renewal 定点流**持久化在 docs/lessons/10-receipt-fixed-point-renewal-flow.md**（豁免面钉定 + converge-then-commit 判定规则 + 相关文件指针）——非 chat 专属；但其覆盖面止于交付前，交付后重放衰减见 F-3。
- **deps-cell 措辞三振**：lesson **未晋级**——WI14 报告已列 lesson 候选①，仍处候选态（WI18 carrier），本审复证三例（WI5 F-3 两行→WI13 F-1/F-2）事实成立、晋级条件满足。
- **module map §6.3–§6.4 行端态**：与 WI13 两处修复（L173 nop-biz、L176 nop-rpc）及 WI5/WI6/WI8 修复态逐句一致；§2 注/L40 Driver 迁出裁决行一致；全仓 stale「Driver 在 nop-eql」grep 复证零命中（WI14 结论维持）。

## WI18 就绪度复证与新增候选

- **既有候选全部复证在位**：wbtest fixture 重复 `chk`×4（orm-model model/ddl、dbtool meta/sync）；`g`×2 + `default_query`×2（nop-query model/exec）；`probe_fixed` stub（`modules/nop-dbtool/src/meta/probe.mbt`）；lesson 候选 4 条旧（方案 b 抽取裁决/上游面误记订正/isUselessDiff 证据简化/WI2 基线误跑对账）+ WI14 新增 2 条（deps 措辞实测先 / sync-vs-async 桥函数形）。
- **本审新增**：③日志日期组失序三振 → lesson + tools 候选（check-log-order 脚本，F-4）；④payload 交付后重放衰减 → 与 F-3 issue 同源的方法面候选；⑤多 roadmap 共写 owner-doc intro 图例的坏替换（F-2）→ 喂 ISS-0044 追记 + 「替换后 grep-verify」规则既有表述的再强化。

## 复核证据（独立实跑，HEAD fb02a3b）

| 项 | 结果 |
| --- | --- |
| `node tools/check-test-counts.mjs 1326,1287,1289,1331` | exit 0（脚本实跑 moon test 四 target，tail 行逐位合 WI14 基线） |
| `plan-status --check` ×8 | 全 delivery-ready（"Git payload check still required" 恒显 → F-3 证据） |
| `commit-plan.mjs --snapshot` WI1 重算 | 硬失败：`modules/nop-eql/src/driver.mbt` 不存在于 HEAD（F-3） |
| `commit-plan.mjs --snapshot` WI12 重算 | `21f29bfd…` ≠ 存储值 `c04a7e12…`（共享文件后续合法改写，F-3） |
| roadmap/日志 grep | DAR 节空（F-1）；L194 12-29 节错位（F-4）；`12-28-nop-data-service.md` 不存在（F-7） |
| module map L124 | 图例叠写乱句在案，`git log -S` → 154619c（F-2） |
| Evidence 文档 grep | query-rpc-dto.md / persistence-and-orm.md 零交付指针（F-5） |
| `NOP_PG_LIVE_TESTS=1` 实跑记录 grep | docs/logs/ 全零命中（F-6 residual） |

## 结论

端态行为面（计数/依赖边/契约/披露）经独立实跑成立；发现的 4+3 项全部为流程/文档面缺口，均已有明确 carrier（WI17 / docs/issues/ / WI18），不阻塞。报告冻结。

*(paste-ready Deep Audit Record 行见审计者交付 lead 的回执；注意 F-1——回执必须真正落盘，勿重演「声称已记」。)*
