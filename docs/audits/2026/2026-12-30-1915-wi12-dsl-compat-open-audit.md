# WI12 开放式审核报告 — nop-dsl-compat（冷启动独立对抗审查：WI1–WI11 全交付面）

- 日期：2026-12-30
- 审计者：dsl-wi12-open-auditor（冷启动独立子代理）。**身份排除证明**：本审为本次派发新建子代理，全仓 actor 名面（WI1–WI9 九计划 `## Independence Record`/`## Execution`/`## Closure` 提取的 ndsl1–ndsl5-* 与 dsl-wi6/7/8/9-* 五元组族、dsl-wi10-deep-auditor、dsl-wi10-closure-auditor、dsl-wi11-planner、dsl-wi11-plan-reviewer、dsl-wi11-executor、dsl-wi11-fix-auditor、dsl-wi12-planner、dsl-wi12-plan-reviewer、coordinator lead）与本审身份 **零匹配**；亦非 WI12 计划 executor（lead）或 draft reviewer。
- HEAD：`5a59d24`（工作树收口 `git status` 零变化，全程只读 + 即建即删探针；oracle 只读 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` @ `cc59fa9a` 实测一致）
- 工具链：moon 0.1.20261207 (454d7df 2026-12-07)；`NOP_PG_LIVE_TESTS` 未设
- 方法权威：`docs/skills/common/open-ended-audit-prompt.md` verbatim 遵循（六类隐藏问题 + 计划三扩展：隐藏语义漂移 / 宿主冒充 / 弱证明）
- Dedup 基线（已全量阅读）：WI10 报告 F-1（**已验证修复忠实——不重发现**：`model_file_type` 修复后 body 与 oracle `StringHelper.fileType` 三点算法逐行等价，`pos3 = lastIndexOf('.', pos2-1)` ⇔ `i < pos2` 末 dot 扫描；`a.orm.xml`→`orm.xml`、`x.a.b.xml`→`b.xml`、`d.x/f`→`""`、`.xdef`→`xdef`、`noext`→`""` 全部独立复算命中，13 向量入 `check_wi3_test.mbt:589-619` 实跑绿）、F-2（不重报）、WI11 计划 receipt 两项机械缺陷（base=`829921a0` 实测可解析——round-2 闭合实证）、ISS-0044/0045/0050/0052/0053/0054、lesson 09、WI27/WI29 族、九份计划 receipt findings。

## Verdict

**passes open-ended audit**（P0 = 0，P1 = 0；P2 2 + P3 2，carrier 全部 → WI13）。九键门禁冷启动独立实跑逐位合 WI11 基线；字节级冻结面三检全恒等；WI11 修复面本体忠实；xpl gen 通道 prolog/转义、xlang 拒绝面三错误码锚（:431/:473/:698 逐字实名命中）语义对读无漂移；宿主冒充扫描边界不泄漏、sibling 分工不越界。**但发现一处被冻结进 6+ 表面的错误语义声明**（WI11 评审「convert 首 dot 证伪」本身为假——convert 面实测即 oracle 两段语义）与一处 GenReverseMappings 生成面隐藏分歧——两者均为「探针声明未附可执行产物即冻结」复发模式，已列 lesson 晋级候选。

---

## Findings（按严重度）

### F-1（P2）WI11 冻结记录与多个 LIVE 表面携带**虚假的 convert 面「首 dot 语义」声明**——实际代码即 oracle 两段语义，「≥3 dot 分歧 residual risk」不存在；[x] 勾选的「行为探针…分歧实证」证明行不可复现

- **Anchor**：`modules/nop-record/src/convert/convert.mbt:18-21`（doc 注释「the remainder after the FIRST dot of the basename」+ 同款测试名 `convert_wbtest.mbt:22` "first-dot multi-segment suffix rule"）；对照 `convert.mbt:37-47` 实现体；冻结声明面：WI11 计划 ruling 3 / :109 对照表 / :115「`a.b.xml`（**分歧实证**）」/ :125 residual risk / :129「本已如实（首 dot）」、`docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md:8`、WI12 计划 Dedup Baseline（`2026-12-30-10300-…-open-audit-plan.md:22`）、`check_wi3_test.mbt:600` 注释「convert 首 dot 语义的 a.b.xml」。
- **Evidence**：实现在体（本审逐行精读）：`pos2` = 全 path **末** dot、`pos3` = `pos2` 之前**末** dot（`for i in 0..<pos2` 保留最后命中）→ `pos3` 有效时返回 `substring(pos3+1)` = 两段后缀——与 oracle `StringHelper.fileType` 三点算法**同语义**。独立执行探针（主 checkout 内临时测试，跑后即删，`moon test -p nop-record --target native`）：`convert_file_type("x.a.b.xml") == "b.xml"` **通过**、`a.orm.xml`→`orm.xml` 通过、`d.x/f`→`""` 通过、`.xdef`→`xdef` 通过（唯一失败行系本探针自设的单 dot 错误预期 `mapper.xml`→`mapper.xml`，oracle 同为 `xml`——恰证该函数与 oracle 行为恒等）。而 git 历史（`git log --follow convert.mbt` = 仅 WI9 `911ff8e` 一笔）证明该函数自 WI9 起从未改动：**WI10 报告原「正确两段 dot」标签本为真，WI11 评审 round-1 的「oracle 直读证伪」误读了 MoonBit 扫描方向（把「保留最后命中」读成「首 dot」），且该错误结论未附任何可执行探针产物即冻结进 6+ 表面**。实害：(a) LIVE 面 doc-vs-code 误归属在 convert 面现仍存在（正是 WI10 F-1 在 validate 面抓到的同族缺陷模式）；(b) WI11 :125 residual risk 声明「convert=首 dot vs validate=两段，若未来出现 ≥3 dot record-mappings 名需 reopen」——若 WI13 按此虚假口径「修复」convert 面为单 dot 语义，将**主动引入**真实分歧；(c) [x] 勾选的 Phase 1 Proof 行「行为探针——…全分支对照表」其判别行值与实测相反，证明行不可复现（弱证明/伪闭合）。
- **Severity**：P2 —— 零行为缺陷（代码反而正确），但冻结记录+LIVE 注释+测试名的虚假语义声明构成跨表面记录完整性缺口 + WI13 修复方向的错误路标 + lesson 09「同源标签须对读 body」族的新变体（这次是**证伪方**未对读 body）。
- **Why-new**：dedup 全对照——WI10 F-1 为 validate 面 `model_file_type` 单 dot 实现（已修复，本审验证忠实，不重发现）；F-2 为锚行漂移；WI11 receipt 两缺陷为 base/payload 机械面；ISS-0044/0045/0050/0052/0053/0054、WI27/WI29 族均不触及 convert 面语义声明真伪。WI11 计划 receipt 的「评审 round-1 证伪」本身即本条审计对象，先前无任何 actor 复核过其真伪。
- **Carrier**：WI13（修正 LIVE 面：convert.mbt docstring、convert_wbtest 测试名、check_wi3_test 注释；冻结面不改写——沿 ISS-0044/WI10 F-2 先例，在 WI13 交付记录内作 erratum 注记 WI11 证伪结论有误 + 关闭「convert reopen」residual risk 项）。
- Disposition: → WI13

### F-2（P2）convert 面 GenReverseMappings 反向名推导缺 oracle xlib 的 `split('_to_')` 长度==2 守卫——双分隔符 mapping 名会生成反向映射而 oracle 跳过（窄向量集隐藏的语义漂移）

- **Anchor**：`modules/nop-record/src/convert/record_model.mbt:320-341`（本地 `reverse_mapping_name`：首个 `_to_` 切分，仅守 `idx<=0 / idx+4>=len`）与 `record_model.mbt:134-149`（生成循环：`Some(rn)` 且名字未显式定义即 push 反向 mapping）；oracle：`record-mapping-gen.xlib`（nop-record-mapping target/classes 实读）inline JS `reverseMappingName`：`parts = name.split('_to_'); if (parts.length == 2) return parts[1]+'_'+…; return null` —— **长度≠2 显式返回 null 跳过**。
- **Evidence**：body 级对读：MoonBit 版对 `a_to_b_to_c` 返回 `Some("b_to_c_to_a")`（`to_part = substring(to_index+4)` 自身仍含 `_to_`，无 parts-count 检查）→ 生成通道会为该 mapping 追加反向映射；oracle xlib 对同名返回 null → 跳过。同文件显式名去重守卫（`!contains_str(names, rn)`）**已**忠实镜像 oracle `explicitNames` skip；单分隔符主形态（`Type1_to_Type2`→`Type2_to_Type1`）与冻结 4 向量全对齐。与同仓 `mapping_config.mbt:158` 的同名函数（忠实镜像 `StringHelper.reverseMappingName:4869` 的包前缀保留语义，锚 `MarkdownDslResourceLoader`）是**两个不同 oracle 锚的正确实现**——但同名异义构成维护混淆面。冻结 case 与 `convert_wbtest` 向量全为单分隔符名，故全绿。
- **Severity**：P2 —— 已交付 gen 通道面对 oracle 显式处理（且以守卫形式写明）的输入类产生确定性分歧，与 WI10 F-1 同为「冻结向量全单形态 → 窄验证侥幸通过」族；非现交付 case 触发。
- **Why-new**：WI10 六维复核仅覆盖 fileType/拒绝面/信封族，GenReverseMappings 反向名推导从未被 body 级对读过；WI10 报告 §3 冻结钉值复核含 record-mapping 双向但只对单分隔符向量。ISS-0053（sort）/WI27/WI29 族无关。
- **Carrier**：WI13（convert 面 `reverse_mapping_name` 补 `split=='_to_' 恰一次` 守卫（或等价计数）+ 双分隔符判别向量（`a_to_b_to_c` → 不生成）+ 函数改名或注释显式区分两个 oracle 锚）。
- Disposition: → WI13

### F-3（P3）WI11 交付 vs 计划 exit criterion 缺口：承诺的「与 convert_file_type 行为对齐断言」未交付——仅剩悬空注释占位；附带 bug-note「13 条回归向量」vs 实际新增 12 断言（计数转写族新实例）

- **Anchor**：WI11 计划 :78（exit criterion：「…与 `convert_file_type` 行为对齐断言」）；`check_wi3_test.mbt` WI11 diff（`560e056`）——注释「与 convert_file_type 语义巧合一致面（≤2 dot 基名；…按面值断言 = convert 冻结行为值）」之后**无任何断言**，直接接 validate-face 注释；bug note :16「13 条回归向量」vs diff 实计新增 12 条断言（`git show 560e056 | grep assert` = 12）。
- **Evidence**：diff 全文实读（见上）；[x] 已勾选该 exit criterion 行。计数差 1 可能源自把注释组当向量计，但属 lesson 09/ISS-0044「人工合成计数」族在 bug-note prose 上的新实例。
- **Severity**：P3 —— 计划承诺断言未落且被勾选（弱证明面），计数差属卫生族；均非行为缺陷。
- **Why-new**：WI11 receipt 两机械缺陷为 base/payload 面（已闭合）；「承诺断言缺失」无在案记录；计数实例为 ISS-0044 族新 occurrence（应作该 issue 追记输入而非新开载体）。
- **Carrier**：WI13（补齐对齐断言或显式裁决删除该 exit criterion 项；bug-note erratum 内一并更正向量计数；ISS-0044 追记引用）。
- Disposition: → WI13

### F-4（P3）`dsl:xpl` D-6b 错误分类以 `msg.contains("EBadCallTarget")` 调试串前缀为键——同域其它 PEval 消息若偶含该子串将误映射错误码（文档已披露、冻结 case 门控在，但属脆性窄分类）

- **Anchor**：`nop-compat/runner/driver_xpl.mbt:80-85`（`@parse.XplError::PEval(msg) if msg.contains("EBadCallTarget")`）；消息构造点 `modules/nop-xpl/src/exec/exec.mbt:29-30`（`"expression evaluation failed: " + e.to_string()`）。
- **Evidence**：映射正确性现态成立（冻结 case `render-undefined-function` 双向断言 + `EDivZero` 负例对照 `driver_xpl_tests.mbt:139`）；owner doc §11.4 D-6b 已如实披露「按该确定性前缀识别」。但分类键是错误 Display 文本约定而非类型：evaluator 消息措辞一改 → 冻结 case 会响亮失败（好），而任何同域 PEval 消息偶含 "EBadCallTarget" 子串 → 静默误映射 `scope-var-is-undefined`（坏）。类型化分类（如 `PEval` 携带 enum 原因）可消除。
- **Severity**：P3 —— 已披露 + 门控，脆弱面窄；记录在案防扩面时复发。
- **Why-new**：WI10 ③维已验证 D-6 映射「仅在对应失败类」，未评估分类键机制本身的脆性。
- **Carrier**：WI13（评估 exec/gen 错误面类型化改造；不动冻结 case 值）。
- Disposition: → WI13

---

## 复核证据（全量）

### 1. 门禁独立实跑（HEAD `5a59d24`，RAW 尾行原样粘贴——lesson 09 规则 1）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` | exit 0（7 tasks） |
| `moon check --deny-warn --target all` | exit 0（18 tasks 增量） |
| `moon fmt --check` | exit 0 |
| `moon test --target all` | exit 0；RAW 尾行：wasm `Total tests: 2474, passed: 2474, failed: 0.` · wasm-gc `Total tests: 2417, passed: 2413, failed: 0, unsupported: 4.` · js `Total tests: 2419, passed: 2419, failed: 0.` · native `Total tests: 2479, passed: 2477, failed: 0, unsupported: 2.` —— 与 WI11 基线逐位一致 |
| `check-test-counts.mjs 2474,2417,2419,2479` | exit 0，四行逐位复现 |
| `digest-consistency` | exit 0（all digest/pin/branch references consistent） |
| `report-cli` 再生 | exit 0；再生 latest.json 与 tracked 版 sha256 **字节恒等**，零 checkout 恢复 |
| `check-support-matrix`（三实参形） | exit 0（suite v1.1.0，**232** registry cases，moonbit coverage complete） |
| age-docs 三检 | references / timeliness / garbled --blocking 全 exit 0 |
| `plan-status --check`（WI12 计划） | exit 0（receipt PASS；delivery-ready 未达 = 执行前正常态） |

### 2. 字节级冻结面复核（ruling 10 结构化 Proof）

- `check-digest-consistency.mjs` exit 0（镜像零改动）；`check-support-matrix.mjs` exit 0、232 coverage 实测输出；`moon run nop-compat/report-cli` 再生后 `sha256sum` 与再生前**逐字节一致**（diff 空），工作树保持 clean。

### 3. 隐藏语义漂移抽查（≥3 个「同源/上游投影」face，oracle body 级）

| face | 对读结论 |
| --- | --- |
| convert face `fileType` | **漂移不在代码在记录**——实现体实测与 oracle `StringHelper.fileType`（:2811 三点算法）恒等（探针 4/4 判别行通过）；「首 dot」doc/测试名/冻结记录为虚假标签 → F-1 |
| xpl gen 通道 prolog/输出模式 | `XML_PROLOG` 与 oracle `XNode.saveToWriter:2241-2245` 逐字节恒等（`<?xml version="1.0" encoding="UTF-8" ?>\n`，UTF-8 缺省）；element 根一次前置、文本根无 prolog 与 [V] 探针口径一致，无漂移 |
| xlang 拒绝面错误码映射 | 三 [S] 锚独立重验全命中：`XLangErrors.java:431` not-allow-output、:473 not-allow-unknown-tag、:698 scope-var-is-undefined；D-6 逐 case 映射「仅在真实失败类」+ EDivZero 负例在案；但分类键机制脆性 → F-4 |
| convert GenReverseMappings 反向名 | oracle xlib inline JS（非 StringHelper）body 对读发现缺 `parts.length==2` 守卫 → F-2；显式名 skip 已忠实镜像 |

### 4. 宿主冒充扫描（②扩展）

- 断言面 grep 内部 API（`Expr::`/`GTemplate`/`PUnsupportedTag`/`EBadCallTarget`/`@parse.`/`@ast.`/`XNode`）：runner **expected 断言面零命中**；命中全部位于 driver adapter 实现层（类型化错误→外部信封映射，契约允许位）与 corpus 镜像文本——不泄漏入断言。
- sibling 分工：matrix 全文仅 `nop-db-schema-compat` 引用（5 处，归该 roadmap WI3/WI13 口径），`nop-engine-compat`/`nop-model-compat`/`nop-service-runtime` 零越界认引；roadmap Cross-Cutting L75 与 matrix notes 同口径。
- channel-gap：`not-run(missing-capability)` 2 处、xlang evaluate / orm·xbiz validate `[OK]` 冻结拒绝形态 / xlsx / `.xrun` / XT·XPath 均按 ISS-0054 登记口径如实呈现，零伪装。

### 5. 弱证明抽样（≥3 份计划 pass 行独立复跑）

- WI11 计划九键 payload/base 面：base `829921a0` `git cat-file -t` = commit 实名可解析（round-1 机械缺陷修复实证）；成员级复跑：`nop-compat/runner` native **187/187**、`nop-xdefs` native **84/84** 全绿（合在案声明）。
- WI7 GenReverseMappings「generation face 生成自解析输入」声明：**核实为真但覆盖窄**——`gen_reverse_field` 全字段取自 `raw_prop(解析后节点)`，零硬编码字面量；然反向名守卫缺失（F-2）证其向量集窄。
- WI11 修复面本体（evidence-only，零编辑）：`model_file_type` 逐行镜像忠实（见 Dedup 节）；`d.x/f→x/f` 旧缺陷描述与旧实现体推演吻合；WI12 计划 Baseline「13 回归向量」转写同样 12 实际（F-3 附带项）。
- 反例（本审抓获的弱证明）：WI11 Phase 1「行为探针…分歧实证」[x] 行判别值与实测相反（F-1）——「探针声明未附可重放产物」为本次核心复发模式。

## Residual unknowns

1. `record_model.mbt` 与 `mapping_config.mbt` 两个同名 `reverse_mapping_name` 异锚实现（F-2 附带）——任何未来「统一 helper」重构必须先分清两个 oracle 锚（StringHelper vs xlib inline JS），否则会引入反向漂移。
2. driver adapter 层类型化→信封映射的其余行（D-6a/c）同样依赖 enum 形态匹配，形态收敛（如 `GenError` variant 重排）时 runner 与 module 需同轮演进——现无跨包契约测试钉住该耦合。
3. WI11 计划 :125 residual risk 项在本审裁定为**虚假前提**（F-1）——WI13 消费时须显式关闭而非按其 reopen。
4. `/tmp/wi12-probe` 遗有未编译成功的 scratch 副本（registry deps 缺失，未执行任何代码），无仓库影响。

## 结论

WI1–WI11 交付在门禁、冻结钉值、语义对读、宿主冒充、弱证明五维上成立；4 findings（P2×2 + P3×2）均非阻塞，carrier 单指针 → WI13。报告冻结。
