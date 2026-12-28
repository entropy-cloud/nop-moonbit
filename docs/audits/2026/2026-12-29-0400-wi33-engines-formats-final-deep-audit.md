# WI33 Final Deep Audit — nop-engines-formats（全量 22 module + 竖切片）

- Auditor: nef33-deep-auditor（冷启动独立；非 nef1–nef32 任一角色、非其它 roadmap 审计者、非 lead）
- Date: 2026-12-29 04:00 (+08:00)
- HEAD: `9448c41b4fe29dca27a238e24b78b046b8fe9601`（亲验 `git rev-parse`）；工作树在审计探测后恢复零改动（`git status` clean 复核）
- Scope: 本 roadmap 交付的 22 个 module、`examples/nop-report` 竖切片、测试与文档链；Nop 引擎/格式语义保真、宿主边界、跨模块契约、四后端矩阵与证据口径
- Dedup basis: docs/audits/2026/（WI8 stage1 / WI10 open / WI19 stage2 / WI21 open / WI32 reconciliation）、docs/issues/ ISS-0044..0053、docs/lessons/（01–13）、两份既有 Deep Audit Record——findings 已逐条对账，无重复登记

## Verdict

**pass-with-findings** — P2 ×1（F-1 nop-datav JSON 负指数静默错值，登记面断言被证伪）、P3 ×2（F-2 guide 指针残差 / F-3 README 钉节措辞两形）。全量门禁实跑全绿；机械计数 22/22 逐条吻合；语义深抽（record-codec framing / markdown-ext math / report expand dispatch / rule matrix）逐面 pass；无 dead code 发现。F-1 按 carrier 落 WI34 修复 + datav README 分歧表新行；不阻塞本报告冻结。

## 1. Full gates（全部实跑，NOP_PG_LIVE_TESTS unset）

| Gate | 结果 |
| --- | --- |
| `moon check --deny-warn`（root） | exit 0 |
| `moon check --deny-warn --target all` | exit 0 |
| `moon fmt --check`（root + examples/nop-report） | exit 0 ×2 |
| `moon test --target all`（root） | exit 0；wasm **1828**/1828 pass · wasm-gc **1789**（1785+4 unsupported）· js **1791** · native **1833**（1831+2 unsupported）——与预期 1828/1789/1791/1833 逐位吻合 |
| `node tools/check-test-counts.mjs 1828,1789,1791,1833` | exit 0，四行原始计数打印（Lesson 09 形） |
| nested `examples/nop-report`：check/fmt/test ×4 target | 全 exit 0；**143×4** 全 pass |
| age-docs trio（check-doc-timeliness / check-docs-garbled / check-doc-references） | exit 0 ×3 |
| `check-log-order` | exit 0 |
| `check-plan-receipt-format` | 165 plans 扫描、163 with Draft Review Record、0 malformed |
| `plan-status --roadmap nop-engines-formats` | 32/37 done；remaining = WI33–WI37（恰为本审及后续 WI）；docs/plans/nop-engines-formats/ 23 份 plan 全部 delivery-ready（`--list` 逐行复核） |

注：`check-test-counts.mjs` 不带参默认基线为 kernel-runtime 旧口径（1031/992/994/1036），须显式传参——工具自身口径即如此设计（Usage 行），非缺陷。

## 2. Mechanical per-module counts（grep `^\s*test "` 于 modules/*/src，逐条对 roadmap map/plan 声明）

rule 25 / wf 28 / task 34 / job 13 / batch 35 / retry 13 / tcc 27 / sys 32 / dyn 18 / metadata 32 / stream 41 / datav 14 / file 12 / credential 22 / record 15 / record-codec 19 / ooxml 11 / excel 12 / pdf 19 / svg 36 / markdown-ext 11 / report 33 —— **22/22 与交付声明逐条吻合**；竖切片 `examples/nop-report/src/slice` 12 测试吻合。合计 22 module = 502（任务简报中「= 469」为简报算术误差，仓内无任何文档声称 469，非 repo 缺陷）。WI24 module 名为 ISS-0022 改名后 `nop-record-codec`（roadmap/map 行保留 `nop-record-netty` 原名+命名注记，口径一致）。

## 3. Semantics spot-sample（deep）

- **nop-record-codec framing**（指令指定深抽）：`frame.mbt` determine_packet_length 判定链（不足 endOffset→NoEnoughData / raw<0→Negative / +adjustment+endOffset<endOffset→TooSmall / max>0 超→TooLarge / strip 超→TooSmall）与上游 ModelBasedPacketCodec `determinePacketLength :96-161` 逐步对齐；encode_frame 长度字段回填（truncate→write→truncate）镜像 encodeToBuf writerIndex 语义，宽度内低 N 位截断保守（3 字节 medium & 0xFFFFFF、4 字节 u32 reinterpret）；strip≠0 构造期 ATTRIBUTE_NOT_IMPLEMENTED 与 length_field_length∈{1,2,3,4,8} 闭域均上验。**pass**
- **nop-markdown-ext math pairing**：is_math_fence_open/close（skip_dollar count==2 && trimmed_is "$$"）、try_start indent≥4 EFenceOverIndent、normalize_math_node 配对环（open-$→探测 close→无配对保留 `$`+run，upstream fix L180/L188），测试矩阵含 `$$$`/`x$$`/空串负例。**pass**
- **nop-report expand dispatch**：TableExpander::get_cell_expander r→CellRow / c→CellCol / else CellNull 三分派；run_expand_expr0（expandExpr 注入 action→field→ds 降级链→singleton）、expandMax 截断/expandMin 补 null、clearCell 按 expand_type 选 col/row descendants。**pass**
- **nop-datav JSON**（指令指定深抽）：三分歧（代理对不合并 / Int32 指数回绕 / 前导零+裸控制字符）登记在案——但深抽发现**第四分歧未登记且为静默错值**，见 F-1。
- **其余 spot**：rule matrix（multiMatch 笛卡尔积行优先、缺格/空 outputs→NULL_ACTION、8 聚合默认 last）、pdf TOC face（toc_detect_all/backfill）、credential/sys 闭面标记——pass，与前序 WI19/WI21/WI32 结论一致。

## 4. Documentation chain

- module map §6.5（15 行）/§6.6（7 行）共 22 行：每行均有已交付 cell（「**已交付**」/「**已提升为正式 module**」/ISS-0022 改名注记三形并存但实质一致）+ declared-unconsumed 标记（14 处）+ WI 收尾标记。**pass**
- guide survey 指针：reusable-modules / stream-engine / remaining-modules / data-formats-and-records 四文档 header「已交付实现」指针行齐（WI31 硬行③口径内达标）；**残差**：rule-engine.md / workflow-engine.md（nop-rule/nop-wf 的 Evidence 文档）无同形指针（rule-engine 零 `modules/nop-rule` 交付指针；workflow-engine 仅 L83 散文一提）→ F-2。
- examples/nop-report README：五步竖切片叙事与 src 消费面（rule execute_tree / record apply_fields / report TableExpander / excel parse_cell_ref·serial date / pdf Rectangle·toc）一致；嵌套 moon.work 声明与实态一致。**pass**
- WI31 checklist 硬行四条：计划 `2026-12-28-5100-wi31-nop-report-vertical-plan.md` Execution 节对账表逐条有证据行（①22 行 parity ②README parity ③四文档指针 ④carry-over 三候选合并裁决），roadmap WI31 行为硬行文本载体。**pass（F-2 为③口径外的残差，非回执不实）**

## 5. Findings

### F-1 — P2 — nop-datav JSON 数字解析负指数符号丢弃：静默错值（分歧登记面断言被证伪）

- 现象：`modules/nop-datav/src/model/json.mbt` parse_number（L295 附近）接受指数符号 `+`/`-`，但 num_from_token（L329-343）读出 esign 后 `ignore(esign)`，指数恒按正处理：`1e-2` → **100.0**（应为 0.01），`2E-3` → 2000.0。审计者在 /tmp 复制模块以探针测试实测复现（`num_from_token("1e-2")` = 100）。
- 影响面：JNum→`json_num`→AlertRule thresholdValue 等 Double 配置值走此解析器——负指数阈值/量纲静默放大，属 **fail-silent 值错误**。
- 证伪点：README.mbt.md L85 分歧登记表称三分歧「全部为接受面放宽，无 fail-silent 值错误」——负指数不在三行内且恰为值错误，该断言按现文被证伪。
- Dedup：WI19 F-3（NaN fail-silent）、WI21 F-3（三分歧）均未覆盖负指数；ISS-0044..0053 无涉。**新发现**。
- Carrier：WI34 修复（num_from_token 应用 esign 或 parse 阶段编码符号）+ datav README 分歧表新增第四行（负指数）+ 正/负指数测试（含 1e-2 精确断言）；README「无 fail-silent 值错误」表述随修复一并订正。

### F-2 — P3 — guide survey 交付指针残差：rule-engine.md / workflow-engine.md

- WI31 硬行③口径钉四文档（reusable/stream/remaining/data-formats）并已落地；但本 roadmap Evidence 文档共 6 份，`rule-engine.md` 无任何 `modules/nop-rule` 交付指针、`workflow-engine.md` 仅 L83 散文提及、均无 remaining-modules 先例形 header 行——指针对称性在 roadmap 全集口径下仍不对称。
- Carrier：WI34 顺带补两行（或按 carrier 规则落 WI37 文档清扫）；不修须登记。

### F-3 — P3（登记不修）— README 钉节措辞两形并存

- M1 七 module 用 `## 契约来源（…ISS-0045）` heading 形；stage-2 起 module 用 `**探针锚（path@commit，ISS-0045 形）**` bold 形。实质内容（pin 祖先亲验 + path@commit）parity 在，字面两形。WI37 代码/文档清理候选，本审登记不修。

## 6. 复盘 preview（WI37 prep）候选清单（去重后登记，本审不落 owner）

1. **declared-unconsumed 模式**：14 处「声明未消费」标记同侪形成型（lesson-11 族）——可提炼为 MoonBit port 模式条目（已声明边×实测消费面对账先例），owner `docs/lessons/` 或 moonbit-guide。
2. **fixed-point discipline**：lesson-10（回执 payload 自指）五处重复句式（WI1/WI13/WI15/WI21/WI29 F-7②）；WI24 偏差④教训在案——WI37 应将「执行后再编辑计划面须收敛」升 reusable prompt 候选。
3. **ISS-0053（Array::sort）纪律**：合同面全量守规——nop-stream sortutil、nop-jq sorted_keys、nop-orm-model stable_sort_by_rank 均包内插入排序；残余 `.sort()` 仅非合同面（nop-serialization registered_tags 错误信息/测试断言、nop-code SCC 成员展示序、nop-rpc 测试）——WI37 可决定是否统一收敛；最小复现沉淀仍开放（ISS-0053 待办原样）。
4. **lesson-10 payload drift 频率**：五处同型，晋级条件已满足过（F-7② 登记）——WI37 复盘应裁决 prompt 化或 check 脚本化。
5. **sibling-parity 硬行**：已落地（WI31 四条硬行+计划对账表）——本审实证 22 README 均有 ISS-0045 钉节与降级/关键发现面（F-3 字面两形残留，实质达标）。
6. 代码 cleanliness：grep TODO/FIXME/死代码扫描（rule/wf/report/record-codec）零命中；mbti 导出面（report 122 / record-codec 40）与 README 声明闭面一致，无孤儿 pub 面。**无 dead code finding**。

## 7. Evidence / commands log

- `export PATH="$HOME/.moon/bin:$PATH"`；`git rev-parse HEAD` = 9448c41…；全部门禁命令与输出见 §1 表（实跑，非转抄）。
- F-1 探针：/tmp/probe-datav（仓模块副本改名+去 import，wbtest 内调包私有 num_from_token，inspect 输出 `100`）；仓库工作树探测后已恢复 clean（`git status --short` 空）。
- 报告落位：本文件；回执落 roadmap `## Deep Audit Record`；WI33 checkbox 由本审勾选（先例 WI8/WI19 形）。
