# WI7 阶段 1 开放式审核报告 — nop-data-service（冷启动独立对抗式审查）

- 日期：2026-12-28（Asia/Shanghai）
- 审计者：wi7ds-open-auditor（冷启动独立；非 wi5ds-deep-auditor、非任一 wi*ds 执行/复审 actor、非前 roadmap 任一审计者（wi9/wi11/wi17/wi19/wi26/wi27/wi29/wi8-at/wi9-at/wi11-at）、非 lead）
- HEAD：`7e25fd7`（工作树 clean，仅本报告新增）
- 方法：`docs/skills/common/open-ended-audit-prompt.md` 逐字执行——按项目失败史偏置扫描（ISS-0044 家族复发、WI18 清理就绪、跨模块契约漂移端态、nop-eql 抽取风险、回执卫生、lesson 沉淀），另做未登记假设/弱证明/脆性路径的自由搜索
- Dedup 基线：docs/audits/2026/ 全部 29 份（含 2026-12-28-2200-wi5-data-service-stage1-deep-audit.md）、docs/issues/ ISS-0001..0049（含追记）、docs/lessons/ 01–10、各 roadmap Deep Audit Record
- 门禁：本审独立实跑（NOP_PG_LIVE_TESTS unset；`export PATH="$HOME/.moon/bin:$PATH"`），见 §复核证据

## Verdict

**passes open-ended audit**（P0 = 0，P1 = 0；P2 4 + P3 1，carrier 全部 = 本 roadmap WI8 或 lead 即时动作，均不阻塞）。

对抗式扫描的核心结论：**代码与门禁面无新缺陷**——ISS-0044 家族在本 roadmap 四 module 交付面零新实例（全部计数实跑逐位复证）；WI18 预扫清单完整且经本审独立复证无遗漏；nop-eql 抽取后四面（mbti/README/moon.mod/module map §2 行+注）一致、无消费方破坏、无 stale「Driver 在 nop-eql」引用残留（唯一残留在本 roadmap 自己的 Current Baseline——F-4）。全部实质缺陷集中在**回执/权威状态面文档卫生**（Deep Audit Record 空置、日志两节缺失、幻影 WI9 载体指针、Current Baseline 过时现时态），与项目史上一贯的「状态面漂移」失败模式同族但均为本 roadmap 面首例。

---

## Findings

### F-1（P2）roadmap `## Deep Audit Record` 仍为 `(empty)`——WI5 已勾但回执面未落，违反 WI5 自身交付定义

- **Anchor**：`docs/roadmaps/nop-data-service-roadmap.md` `## Deep Audit Record` 节（文件尾部）——内容仅 `(empty)`。
- **Evidence**：WI5 行明文「回执记入本 roadmap `## Deep Audit Record`」；WI5 已 `[x]` 且审核/修复链（wi5ds-deep-auditor 报告 + WI6 两轮复审结清）已完整落进 Work Item Status 的 M2 叙事行与 `docs/audits/2026/2026-12-28-2200-…deep-audit.md`，但 Record 节零行。WI5 报告观察项自陈「预期态，paste-ready 行由 lead 落入（wi29 F-2/wi11at F-2 先例：勿重演 Record 空置到链尾）」——该即时动作至今未发生。先例对照：nop-ai-toolchain Deep Audit Record 已成索引面（WI8/WI9 两行）、nop-kernel-runtime 同形成面，本 roadmap 是当前唯一 Record 空置且审核链已闭环的 roadmap。
- **Severity**：P2 —— 回执面缺失（弱证明/回执卫生）：Record 是 roadmap 声明的权威回执面，空置使 WI5 的「回执记入」交付定义字面不满足；非行为缺陷，但属 audit-execution「findings/carrier 落位=格式法」家族的面级缺口。
- **Why-new**：wi29 F-2（kernel Record 面覆盖缺口）与 wi11at F-2（ai-toolchain 同族）均为彼 roadmap 面；本 roadmap 面首例。WI5 深审仅登记为观察项并显式期待 lead 落入，未立 finding——lead 侧动作缺口未被任何 carrier 承接。
- **Carrier**：lead 即时动作（把 WI5 报告尾注的 paste-ready 行落入 Record，ai-toolchain 索引形先例；可与 F-2/F-3/F-4 同一编辑窗随 WI8 落地）。**此条建议 WI7 勾选前先结清**。
- Disposition: → lead / WI8

### F-2（P2）WI5 阶段审核与 WI6 修复无日志节——规则 7 缺两节（WI28 F-2 家族新实例）

- **Anchor**：`docs/logs/2026/12-28.md`——`^###` 节清单实测含 nop-data-service WI1/WI2/WI3/WI4 四节（L1/L8/L15/L151），**无 WI5 深度审核节、无 WI6 修复节**。
- **Evidence**：grep `wi5ds-deep-auditor|WI6 修复` 于该文件零命中；两环节均为主干显著变更（HEAD 7e25fd7 提交体=审核记录+三处 owner-doc 修复+roadmap 勾选）且有独立复审 actor（#reverify-wi5ds-deep-auditor-1-3b7e04c1 / -2-94ac6fd2）——按 AGENTS 规则 7「log after significant changes」应有日志节。kernel 先例：WI28 F-2「WI26 落地缺日志节 → 补日志节（规则 7）」同族。
- **Severity**：P2 —— 日志纪律缺口：审核链的独立 actor/复审回执/结清证据目前只活在 roadmap 叙事行，日志面断链；非行为缺陷。
- **Why-new**：WI28 F-2 为 kernel roadmap 面；本 roadmap 面首例（WI5 深审六节证据面未覆盖日志完备性）。
- **Carrier**：WI8（补两节：WI5 深审 + WI6 修复，actor/复审 token/HEAD/报告路径齐备，kernel WI26 补节先例形）。
- Disposition: → WI8

### F-3（P2）「WI9 nop-orm 域」幻影载体指针——被排除的 ORM session 运行时域指向不存在的 work item，与 ISS-0009 裁决面双 owner 矛盾

- **Anchor**：`modules/nop-dao/README.mbt.md` L22（「**WI9 nop-orm 域边界**（评审裁决③ Non-Goal…）」）、`modules/nop-dao/src/session/session.mbt` L5–6 头注（「WI9 `with_tx`」/「WI9 nop-orm 域」）、`modules/nop-dao/src/session/README.mbt.md` L3、`modules/nop-orm-model/README.mbt.md` L74（「WI9 nop-orm 域」）、`docs/plans/nop-data-service/2026-12-29-0600-wi1-nop-dao-plan.md` L16/L23/L114（「WI9 域」）。
- **Evidence**：全 roadmaps grep `nop-orm`（排除 `nop-orm-model`）零命中——**没有任何 roadmap 定义「nop-orm」WI**；nop-data-service 的 WI9 = `nop-biz`（服务层），nop-first-batch/porting-difficulties 的 WI9 亦非 ORM 运行时。ORM 运行时（session/状态机/字节码增强）的权威归宿按 ISS-0009 取代链 = moonorm 采纳裁决（`docs/architecture/nop-moonbit-module-map.md` §6.3 注 L167 + `docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md` §4.2）。即：排除域**边界本身有文档**（lead 问询答案：已文档化、以 Non-Goal 表+INV 注承载），但其**载体指针为幻影**——同一排除域在 module map §6.3 注名为 moonorm，在 nop-dao/orm-model README+INV 注名为「WI9 nop-orm」，两处互斥且后者不可解析（one-fact-one-surface 张力）。INV-S1/S4/S5 引用（05-persistence-boundary.md）中裸「WI9」指 porting-difficulties WI9 事务语义表，属另一语境， README 内未加限定加剧混淆。
- **Severity**：P2 —— owner-doc 缺口（未登记假设落地成了错误指针）：WI9/M3 阶段实现 nop-biz 时，读者按 README 指针将把 ORM session 完整语义误路由进 nop-biz；与 ISS-0009 取代链冲突。
- **Why-new**：WI5 深审 §2 验证了 INV-S2/排除钉定的存在性，但未对排除域的**载体指针可解析性**做对账；ISS-0009/ISS-0047 均非此面。
- **Carrier**：WI8（三处 README/INV 注改「ISS-0009 取代链：moonorm（08-web-frameworks/04 §4.2）」形，或「后续 ORM 运行时 WI（未立项）」+ module map §6.3 注互指；plans 为冻结历史面不改）。
- Disposition: → WI8

### F-4（P2）roadmap `## Current Baseline` 五条现时态陈述全部与已交付态矛盾、无审核时点限定——wi27 F-3 / wi9at F-2 家族本 roadmap 新实例

- **Anchor**：`docs/roadmaps/nop-data-service-roadmap.md` `## Current Baseline` 节（L59–65 邻近）。
- **Evidence**：五条实测矛盾——「`nop-dao` 有方案+scratch…其余 6 个只有「盘点」级依据；**全部尚无正式 module 实现**」（M1 四 module 已交付）；「`nop-dao` 的 `Driver`/`MockDriver` 契约样例**目前**在 `nop-eql`（首批）中」（五面已迁出，nop-eql 10 测试态）；「仓库尚无 `moon.work`/`modules/` 布局」（37 member 在位）。「真实 DB 验证…」「首批已验证…即将提供」两条部分失效。WI5 深审证据面 §6 只对账了「勾选面」，未覆盖 Current Baseline 节。
- **Severity**：P2 —— 权威状态面漂移（ISS-0044 状态面家族的叙事变形）：立项语境句以无时点限定的现时态呈现，读者据之会误判 Driver 仍在 nop-eql、module 未落地。全仓 stale「Driver 在 nop-eql」扫描唯一残留即此处（docs/moonbit-guide、module README、moon.mod description 均已正确）。
- **Why-new**：wi27 F-3（kernel roadmap Current Baseline）与 wi9at F-2（ai-toolchain）均为彼 roadmap 面；本 roadmap 面首例，WI5 未覆盖。
- **Carrier**：WI8（按 WI27 F-3 修复先例：加审核时点限定括注（「WI1–WI6 交付后实态见 Work Item Status」形），不删历史语境）。
- Disposition: → WI8

### F-5（P3）日志时序/日期标注失序——WI1 节标 `2026-12-29` 却插在 12-28 条目中部，逆向时序破坏

- **Anchor**：`docs/logs/2026/12-28.md` L151（「### 2026-12-29 — M1-WI1 nop-dao module 落地…」）位于 L146（12-28 WI15-xpl）与 L157（12-28 WI15-xpl 验证）之间。
- **Evidence**：规则 7 = 逆向时序、append-only；文件顶部为 12-28 的 WI4/WI3/WI2（晚于 WI1 交付），WI1（最早交付）反而标 12-29 且沉在中部——同一 roadmap 内 WI1 日期晚于 WI2–WI4 自相矛盾（推测为补记时 prepend 错位 + 日期误标；plan 文件名亦用 2026-12-29 而验证节实跑日期同写 12-29，属同一命名口径选择，不另立）。
- **Severity**：P3 —— 纯记录卫生，无行为影响。
- **Why-new**：ISS-0036（log discipline）为 guide/格式层通用问题；本条为其在具体文件面的实例化，未在既往报告登记。
- **Carrier**：WI8（顺带把日期归位/排序修正；append-only 允许最小编辑订正标注）。
- Disposition: → WI8

---

## 观察项（非 findings，登记以免重复发现）

- **ISS-0044 家族复发扫描：零新实例**。四 module 全部计数本审独立实跑逐位复证（dao 12=query…见 §复核证据；全树 1269/1230=1226+4/1232/1274=1272+2 与 WI5 基线逐位一致）；module map §6.3/§6.4 行计数段（WI6 修复后）与实态一致（dbtool 12=4+8、query 28=12+16、orm-model 20=10+10、dao 12=4+8）；无静默 no-op/哈希转写/落点缺陷新形态。`tools/check-test-counts.mjs` **仍无 CI 接线、无参默认基线仍过时**（头注默认 `(1031,992,994,1036)`）——ISS-0049（open）在案证据的持续，不另立载体；本审实测该 issue 文件尚无新真值追记，WI8 触及时可顺手追记现真值。
- **WI18 清理就绪（复证 WI5 预扫完整，无新增候选）**：wbtest fixture 重复实数 chk×4（orm-model model/ddl、dbtool meta/sync）+ g×2 + default_query×2（query model/exec）；生产 `fn` 跨包同签名重复扫描零命中（仅 type 构造子同名，非重复面）；TODO/FIXME/XXX 零命中；`probe_fixed` stub 仍在 `modules/nop-dbtool/src/meta/probe.mbt:37`（pub 面，WI4 偏差①已登记）——WI18 复评清单就此封闭。
- **nop-eql 抽取后端态四面一致**：mbti 无 Driver 族残留（grep 零）、README L19/L34（迁出声明+13→10 口径）、moon.mod description（"driver contract migrated to nop-dao"）、module map §2 行 2 + §2 注 L40（方案 b 裁决登记）互证；消费方零破坏（postgres/timeseries-query 只消费 SqlDesc/Dialect/gen_sql；eql 10 测试随全树绿）。§2 行「迁出后 10 测试」实测 parser 3+contract 7=10 ✓。
- **ISS-0045 探针钉定**：4 plan Current Baseline 均 pin `5b0e96ca…` 全形（WI5 已核 4/4），本审抽查 dbtool/orm-model 两 plan 在位。
- **Plan 回执卫生**：4 plan status `active`（项目先例形态——kernel-runtime 全部同形，非漂移）；`check-plan-receipt-format`（nop-data-service）= 4 plans / 4 DRR / 0 malformed。
- **lesson 沉淀候选（carrier = WI18 自然承接，非缺陷）**：①首例跨模块抽取的「方案 b 所有权移转 + 破坏性变更文档化」裁决模式（WI1）；②上游面探针名误记的订正模式（dbtool InMemoryDbMeta→DataBaseMeta 复用裁决，plan「关键事实修正」先例）；③isUselessDiff 证据简化模式（comment-only=有用差的逐句对读）；④WI2 基线误跑的 dispatch-vs-实测对账模式。四者均在 plan/报告内有完整记录，WI18 提炼时按 lesson-writing 去重路由。
- **ISS-0048**：本 roadmap 暂无示例集成面（WI12 未来），无实例可追记。

## 复核证据（独立实跑，HEAD 7e25fd7）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` | exit 0 |
| `moon fmt --check` | exit 0 |
| `moon test --target all` | exit 0；wasm 1269 / wasm-gc 1230（1226+4）/ js 1232 / native 1274（1272+2）——与 WI5 基线逐位一致 |
| `node tools/check-test-counts.mjs 1269,1230,1232,1274` | exit 0，四行逐位一致 |
| `check-docs-garbled --blocking` | exit 0 |
| `node tools/check-doc-references.mjs` / `check-doc-timeliness.mjs` | 两脚本不接受 `--blocking`（usage 实测 unknown option）；无参形复跑：references exit 0（167 active docs / 1453 分类行）、timeliness exit 0（64 docs，0 findings） |
| `check-plan-receipt-format`（nop-data-service） | 4 plans / 4 DRR / 0 malformed |
| 包级计数 | `grep -c '^test'` 逐包机械复数：dao driver 4+session 8、query model 12+exec 16、orm-model model 10+ddl 10、dbtool meta 4+sync 8、eql parser 3+contract 7=10——与三面回执/module map 行一致 |

## 结论

M1 四 module 交付在门禁、契约、谱系、抽取端态、清理就绪面上经对抗式扫描**无新行为缺陷**；五条文档/回执面 findings（P2×4 + P3×1）全部有单一 carrier（lead 即时动作 ×1 + WI8 ×4），建议 lead 先结清 F-1 再勾 WI7。报告冻结。

*(paste-ready Deep Audit Record 行见审计者交付 lead 的回执)*
