# WI11 最终开放式审核报告 — nop-ai-toolchain（冷启动独立，对抗式）

- 日期：2026-12-28（Asia/Shanghai）
- 审计者：wi11at-open-auditor（冷启动独立；非 wi9at-deep-auditor、非本 roadmap 任一 WI 执行者/前审者、非 wi8-recon、非任何 wi*at/wi*kr 执行/复审 actor、非 lead）
- 方法：`docs/skills/common/open-ended-audit-prompt.md` 逐字执行（对抗式找未知未知，不限标准清单）
- HEAD：`f3388a9`（实跑门禁前后 `git status` 均 clean——含 `moon info` 重生成后零 diff）
- 工具链：`export PATH="$HOME/.moon/bin:$PATH"`；`NOP_PG_LIVE_TESTS` 全程 unset；门禁为本审实跑（非引用回执）
- 范围：本 roadmap 6 module（`modules/{nop-codec,nop-http,nop-duckdb,nop-jq,nop-code,nop-ai}`）+ `examples/nop-ai-toolchain` + 文档/回执面
- Dedup 基线：docs/audits/2026/ 全部 26 份（重点 wi8-recon、wi9-final、WI29 链先例）、docs/issues/ ISS-0044..0048（含 addenda）、docs/lessons/ 01–10、各 roadmap Deep Audit Record（尤其 nop-kernel-runtime WI29 F-1/F-2/F-3/F-5 及其 WI30/WI31 处置先例）

## Verdict

**passes open-ended audit**（P0 = 0，P1 = 0；P2 3 + P3 2，均有 carrier，不阻塞）。门禁独立实跑逐位合基线；行为面未发现缺陷。发现集中在**状态面/记录面完整性**（ISS-0044 族与 Deep Audit Record 面的跨 roadmap 复发）与 **WI13 清理输入清单不完整**——均为 WI12/WI13 可闭合项，无交付缺陷残留。

---

## Findings

### F-1（P2）ISS-0044 记录碎裂：同一 issue ID 两个文件，「追记 5」以 3 行孤片落盘，缺 issue 结构且 3/4 号追记不可检索

- **Anchor**：`docs/issues/ISS-0044-test-count-transcription-recurrence.md`（主文件，含 状态/问题/影响/建议/载体/追记(WI12)/追记2(WI14)）与 `docs/issues/ISS-0044-count-transcription-recurrence.md`（3 行孤片：仅「## 追记 5（2026-12-28 WI2 nop-http）」正文，无标题/状态/问题结构）。
- **Evidence**：`git log --follow` 实证 `af78bdc`（"ISS-0044 addendum 5"）将追记 5 写成**新文件**而非追加到主文件；全仓 `grep '追记 3\|追记 4' docs/issues/` 零命中——追记编号 5 与主文件现存 1/2 号之间链条断裂（3/4 或从未成文、或在编号口径上指「第 3/4 例」——两种解释都无法从仓内面自证）。未来任何 WI 消费 ISS-0044 追加新例时，落点二选一必错一半；`check-doc-references` 不拦（孤片无引用、无坏链）。
- **Severity**：P2 —— issue 权威记录面碎裂 + ID 碰撞（one-fact-one-surface 违形）；ISS-0044 自身的失败模式（静默分裂、编号漂移、检索断链）再次发生在这份记录 ISS-0044 的文件上。
- **Why-new**：dedup WI29 F-1（kernel 面：晋级链滞留→已落 lesson 09+脚本）与 ISS-0044 各追记——**文件碎裂/ID 碰撞/追记链断**均无任何前审或追记提及；wi8-recon、wi9-final 亦未覆盖（二者只引主文件）。新实例，非重复登记。
- **Carrier**：WI12（lead 将孤片 3 行并入主文件 `ISS-0044-test-count-transcription-recurrence.md` 追记序列并核验 3/4 号口径，删除孤片文件；追记后按 ISS-0044 追记 2 规则 grep 验证主文件已含合并文本）。
- Disposition: → WI12

### F-2（P2）本 roadmap `## Deep Audit Record` 仍为 `(empty)`——WI8/WI9/WI10 三条回执全部落在 Work Item Status 列表内，WI29 F-2 同族精确复发

- **Anchor**：`docs/roadmaps/nop-ai-toolchain-roadmap.md` L81-83（`## Deep Audit Record` `(empty)`）vs L30-32（WI9/WI10/WI8 回执行追加在 M3 Work Item Status 下）。
- **Evidence**：WI9 的 WI 定义本身即「回执记入本 roadmap `## Deep Audit Record`」；先例完全同形——nop-kernel-runtime WI29 F-2（「roadmap Deep Audit Record 仍 empty、WI27 回执未落」）由 WI30 以「Deep Audit Record 索引面填充（7 条），(empty) 消除」关闭。本 roadmap 交付链未消费该先例。
- **Severity**：P2 —— 审计记录的权威检索面缺失：按文档地图从 Deep Audit Record 进入的读者得到 `(empty)`，与三份冻结报告+回执的实态矛盾；跨 roadmap 第二实例。
- **Why-new**：dedup WI29 F-2——同族新实例（不同 roadmap 文件，且本 roadmap 的回执是在 WI9/WI10 修复链中新增的）；wi9-final 未覆盖自身回执的落点面。
- **Carrier**：WI12（按 WI30 先例把 Deep Audit Record 填成索引面：wi8-recon / wi9-final / wi11（本报告）三条 + 各自 verdict/findings 摘要；Work Item Status 内回执行保留为时间线叙事或按 WI30 处置形态收敛，二选一需单一事实面）。
- Disposition: → WI12

### F-3（P2）WI13 清理输入清单不完整：跨包私有重复 helper 至少 3 族在 WI9 preview 之外——hex/base64 族、sorted_keys×2、bytes_of/bytes_eq 测试四连

- **Anchor**：
  - `modules/nop-http/src/transfer/checksum.mbt`（`is_hex_digit`/`is_hex`/`base64_decode`，且 `normalize_hex` 已消费 `@prims.hex_encode` 却同文件重写 hex 判定/解码）vs `modules/nop-codec/src/prims/hex.mbt`（`hex_encode`/`hex_val`/`hex_decode`）；
  - `modules/nop-ai/src/gateway/metrics.mbt:182` `sorted_keys(Map[String,String])`（插入排序+`key_less`）vs `modules/nop-jq/src/eval/eval.mbt:182` `sorted_keys(Map[String,@value.Value])`（插入排序+`str_cmp`）——同名同算法跨 module 双实现+两个字符串比较器；
  - `bytes_of`/`bytes_eq` 在 4 个测试文件各写一份（codec prims_wbtest、http transfer_wbtest、http model_wbtest、codec frames contract_wbtest）。
- **Evidence**：跨 6 module+示例全 src `fn` 名机械去重实测（`Parser`/`MetricsProjection` 等同名 struct 为各域类型非重复 helper，已排除）。WI9 报告 §WI13 preview 仅列 4 项（get_header_ignore_case 双包装、SqlValue/CsvValue、codec 常量双处复述、jq builtins 单文件拆分），**未含上述 3 族**——WI13 若以 WI9 preview 为唯一输入，将复刻 WI27→WI31 链的「清理候选缺失后补」模式（WI29 F-3 曾为此单立 finding）。
- **Severity**：P2 —— 非 behavior 缺陷，但 WI13 是清理 WI，其输入清单缺失直接造成清理不完整或返工；substring_from×5 先例已证明该模式成本。
- **Why-new**：dedup WI29 F-3/WI31（kernel 面 5 族 24 处，已消费；**本 roadmap 面**的 3 族无任何前审列出）与 WI9 preview（互补缺口）。
- **Carrier**：WI13（并入清理候选清单；注意 WI31 先例裁决——跨包私有重复 pub 化/新包均超清理授权时按「零代码 diff+登记」处置，勿在行为保持清理中夹带；`hex_val` 返回 `Result[..,CodecError]` vs http `Bool` 语义分歧属「split_csv 语义分歧禁合并」同形，需预裁决而非现场发现）。
- Disposition: → WI13

### F-4（P3）`tools/check-test-counts.mjs` 本身无任何 gate 覆盖——不在 CI check.yml，无 pre-commit；计数门禁仍纯手工触发

- **Anchor**：`.github/workflows/check.yml`（moonbit job：check/fmt-diff/test/package-list；age-docs job：三检）——无 check-test-counts 步骤。
- **Evidence**：`grep -rn check-test-counts .github docs/context` 零命中（仅脚本自身 usage 注释含默认值 `1031,992,994,1036`——**默认期望值已过时**，本 roadmap 后真值为 1200,1161,1163,1205，无参调用将误报/依赖调用者记得传参）。谁重跑它：各 WI 执行者/审计者手动；无自动化兜底。ISS-0048 只覆盖示例切片 CI；ISS-0044 载体行「脚本化进入工具面 backlog」已部分兑现（脚本存在）但接线未兑现。ISS-0042/0042 族先例（CI 面 gap 两次立 issue）。
- **Severity**：P3 —— ISS-0044 族的根因（人工转写无门禁拦）只解决了一半：对账工具存在但自身不受门禁调度，衰减风险同 manual-run 族先例。
- **Why-new**：dedup ISS-0048（示例覆盖）、WI29 F-1/WI30（脚本落地，未涉接线）、ISS-0044（载体行只到「脚本化」）。脚本默认基线过时 + CI 接线缺口为新实例。
- **Carrier**：`docs/issues/` 记录（ISS-0048 同族 sibling 或 ISS-0044 追记：CI 步骤候选 + 默认基线参数更新为当前真值或改为必传）；亦可由 WI13 的「复跑全量验证与适用的发布门禁」顺手把默认值修正，但 CI 接线归 issue 载体。
- Disposition: → docs/issues/

### F-5（P3）本 roadmap 两条可复用失败模式未晋升 lessons/guide：裸 `-p` 前缀匹配陷阱、struct 名遮蔽内建 `Unit` 类型

- **Anchor**：`docs/plans/nop-ai-toolchain/2026-12-29-0300-wi6-nop-ai-plan.md:148`（复审回执括注「裸 `-p contract` 前缀命中 nop-cache/contract 报 42——包级计数以全名 -p 验证」）与 `docs/logs/2026/12-28.md` WI5 节「struct 命名与内建类型 `Unit` 冲突（同包声明遮蔽内建 void 型致级联类型错）」「`raise A | B` 解析错」。仅存在于 plan/log 单次叙事面。
- **Evidence**：`grep` docs/lessons/ 与 docs/moonbit-guide/（含 02-language、03-engineering/packages-and-build、testing）——`-p` 前缀陷阱零命中；`Unit` 遮蔽陷阱零命中（types-and-patterns.md 仅列内建类型表，nobreak 已有）。两条均满足 lesson 晋级判据：跨会话可复发（任何包级 `-p` 计数、任何取名为 `Unit`/`Parser` 的 struct——`Parser`×19 同名共存证明这是高频命名）、且已被迫形成 workaround 规则（全名 -p）。
- **Severity**：P3 —— lesson 09 已覆盖计数回执卫生，但 `-p` 陷阱是其补集（计数**方法**陷阱而非转写陷阱）；Unit 遮蔽属 moonbit-guide 02-language 主题缺口。
- **Why-new**：dedup lesson 05/09（通用 quirk 与计数回执面，均不含此两条）与 WI31 Part A（kernel 面三主题，不同集）。本审提出的正是委派方预判清单中的两项，实测确认为真缺口。
- **Carrier**：WI13 Part A（`-p` 陷阱 → moonbit-guide 03-engineering/testing.md 或 packages-and-build.md 计数口径节；Unit 遮蔽 → 02-language/types-and-patterns.md 命名节；去重后写入）。
- Disposition: → WI13

---

## 观察项（非 findings，登记以免重复发现）

- **根 moon.work 计数复核**：WI10 修复行写「moon.work 33 members」——实测 members 数组含 `.` 共 33 项，逐位一致（WI9 报告口径 31 为 codec/http 落地时点旧值，无矛盾）。示例嵌套 workspace 14 member（含 `.`）与 README/ISS-0048 追记一致。
- **README 披露收敛 4 处**（http L26-31 / code L41 / ai L23-30 / duckdb L65-67）仍为复述形——WI8 §3 裁决「留后续文档轮」，roadmap WI10 行已挂 WI13 候选，dedup 在案，不另立 finding。
- **ISS-0048 第二实例披露在案**：`examples/nop-ai-toolchain/README.mbt.md:80` 显式指 ISS-0048；ISS-0048 追记已载两实例。示例嵌套 up-tree 路径脆性（`../../modules/`）与 nop-kernel 先例同形同披露，dedup ISS-0048。
- **evidence/survey 指南面**：`docs/moonbit-guide/05-nop-platform/{ai-and-tooling,network-and-protocols,remaining-modules}.md` 仍为上游 Java 侧研究基线（现时态「适合 MoonBit 移植」），零指向已交付 `modules/nop-*`。按文档地图其角色即上游证据面、状态权威在 module map §6.7（已同步）——不构成漂移；WI13 经验写入「对应主题」时建议顺手在 05-nop-platform 加交付指针，观察项不设 carrier。
- **WI9 preview 的 get_header_ignore_case / SqlValue-CsvValue / codec 常量双处 / jq builtins 拆分**四候选维持有效，F-3 是补集不是替代。

## 逐维度审计结论（对抗面）

### ① 门禁独立实跑（全 exit 0，逐位合基线）

`moon check --deny-warn` / `--target all` / `moon fmt --check` exit 0；`moon test --target all` **wasm 1200/1200、wasm-gc 1161（1157+4 unsupported）、js 1163/1163、native 1205（1203+2 unsupported）**——与 wi9-final 基线逐位一致；`node tools/check-test-counts.mjs 1200,1161,1163,1205` exit 0 四行逐位；`examples/nop-ai-toolchain` 成员级 **383×4 全绿**；`moon info`（nop-ai）重生成后 `git status` 零 diff——无生成面污染。

### ② ISS-0044 族新实例扫描（本 roadmap 6 交付）

- 计数面：回执/报告/日志四元组（1200/1161=1157+4/1163/1205=1203+2）交叉算术闭合（WI2 +22→…→WI6 +45 链各节尾行与终态一致）；本审实跑复证。**未发现新计数 slip**。
- 静默 no-op 面：module map §6.7 六行 deps 列逐行直检——codec「声明未消费」标注、http/duckdb/code/ai 标注、jq 双边，与 wi8-recon 实测边表逐边一致；F-1（wi9）修复段在位且含 13 测试计数与常量名。**无静默 no-op 残留**。
- 假称面：WI10 行自称「33 members」实测真、示例 14 member 真、13/22/29/45/15/45 六行计数与 wi9 实测一致。**唯一残留在案的记录面缺陷即 F-1/F-2（记录碎裂与 (empty) 面），均登记**。
- 门禁对门禁的覆盖缺口（谁 rerun check-test-counts）：F-4。

### ③ WI13 清理就绪度

候选清单缺口 3 族（F-3）+ 披露收敛 4 处 + WI9 preview 4 项 + F-5 两条 lesson 候选；死代码轻扫：6 module+示例 pub 面均有消费或测试行使（codec prims prefix u16/u32 读写对在 frames 契约与示例消费），未发现零引用 pub 出口。jq `builtins.mbt` 700+ 行拆分、`key_less`/`str_cmp` 收敛随 F-3 一并裁决。

### ④ 跨模块契约终态

module map §6.7 六行状态段全部「已提升为正式 module」齐备（含 codec 行 WI10 修复）；roadmap Current Baseline 已按时点限定+现时态括注（L50/L52/L54/L56 实检）；roadmap 与指南面无其它与交付态矛盾的现时态陈述（survey 指南面为上游证据角色，见观察项）。

### ⑤ plan/回执卫生

7 份 plan `plan-status --check` 逐份 exit 0（receipt integrity PASS，delivery-ready 挂 Git payload 前提，与全仓 127 active 口径一致——本仓 active 为常态非缺陷）；roadmap checkbox WI1–WI10 与 git 提交链一致；独立 actor 三方（执行/复审/收口审计）在回执链可辨。

## Provenance

- 门禁实跑：本文 ① 全部命令（HEAD f3388a9，`NOP_PG_LIVE_TESTS` unset）；对账/去重为机械 grep 与逐文件直检；`plan-status --check` 7 份实跑。
- 本报告为冻结记录；disposition 只活在各 finding 的 carrier，不回写本报告。

## Paste-ready 载体记录（Deep Audit Record，供 coordinator 核签）

`- dispatch audit #audit-2026-12-28-wi11-open-audit-1 to wi11at-open-auditor`
`- accepted #audit-2026-12-28-wi11-open-audit-1 findings=items: P2 3（F-1 ISS-0044 记录碎裂——同 ID 双文件、「追记 5」3 行孤片缺 issue 结构、追记 3/4 不可检索（af78bdc 实证）→ WI12；F-2 本 roadmap Deep Audit Record 仍 (empty)、WI8/WI9/WI10 回执全落 Work Item Status，WI29 F-2 同族跨 roadmap 复发 → WI12；F-3 WI13 清理输入清单缺 3 族跨包重复——hex/base64 族（http/transfer/checksum.mbt vs codec/prims/hex.mbt）、sorted_keys×2（ai/metrics vs jq/eval）、bytes_of/bytes_eq 测试四连 → WI13）+ P3 2（F-4 tools/check-test-counts.mjs 零 gate 覆盖——不在 CI check.yml、默认基线 1031,… 过时 → docs/issues/；F-5 裸 -p 前缀匹配陷阱与 struct 遮蔽内建 Unit 未晋升 lessons/guide，plan/log 单次叙事面 → WI13 Part A）；verdict passes open-ended audit（P0 0 / P1 0），报告冻结；WI11 按 accept-then-tick 勾选`
`  > Provenance: docs/audits/2026/2026-12-28-2100-wi11-ai-toolchain-final-open-audit.md（wi11at-open-auditor 冷启动独立，非 wi9at-deep-auditor/任一前审/lead）。门禁独立实跑 exit 0 逐位合基线（wasm 1200 / wasm-gc 1161=1157+4 / js 1163 / native 1205=1203+2；check-test-counts 1200,1161,1163,1205 pass；示例成员级 383×4；moon info 零 diff）；ISS-0044 族对抗扫描——计数链/静默 no-op/假称面零新行为缺陷，唯一新实例为记录面（F-1/F-2）；根 moon.work 33 members 与示例 14 member 实测核真；§6.7 六行与 Current Baseline 订正面终态复核在位；WI13 清理候选补集 3 族 + lesson 候选 2 条交付。`
