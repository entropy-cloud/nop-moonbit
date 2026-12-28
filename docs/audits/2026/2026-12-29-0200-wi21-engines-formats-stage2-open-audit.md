# WI21 独立开放式审核（阶段 2：平台复用/数据 7 module + 审计链 WI19/WI20）— nop-engines-formats

- 审计者：nef21-open-auditor（冷启动独立；非 nef19-deep-auditor、非 nef1–nef18 任一角色、非其它 roadmap 审计者、非 lead）
- 日期：2026-12-29（Asia/Shanghai）· HEAD `d68f986`（与预期一致）· 按 `docs/skills/common/open-ended-audit-prompt.md` 逐字执行
- 范围：`nop-sys`/`nop-dyn`/`nop-metadata`/`nop-stream`/`nop-datav`/`nop-file`/`nop-credential`（WI12–WI18）+ 审计链 WI19/WI20 + 8 份 plan（wi12–wi18 + wi15/wi17/wi18 面）+ module map §6.5–§6.6 + guide survey 文档 + roadmap/log 证据口径；跨会话污染专项（git 4e6d43e..HEAD 全量）
- 结论：**needs revision（P1 ×1、P2 ×3、P3 ×1；无 P0）**

## 为什么是新的审计（why-new 总述）

WI19 深审（2026-12-29-0100）是清单式复核 + 跨模块契约面；本审计按 open-ended prompt 主动找未知未知：跨会话污染、弱证明（手写 SHA-256/手写 JSON/去重投影/credential 闭面裁剪）、WI20 修复落地质、复盘 carry-over 载体真实性。未复用任何既有报告结论；对 `docs/audits/2026/`（含 WI8/WI10 阶段 1 + WI19 阶段 2）、`docs/issues/`（ISS-0044..0053）、`docs/lessons/`（01–13）逐项去重（见各 finding why-new）。并发 compat 会话内容（8 份 compat roadmap + user 裁决）不在本审范围、未触碰其面。

## 门禁实测（本审计实跑 RAW，HEAD d68f986，NOP_PG_LIVE_TESTS unset）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` / `moon fmt --check` | 均 exit 0（增量 "no work to do"，与 WI19 同口径） |
| `moon test --target all` | wasm **1672**/1672 · wasm-gc **1633**（1629+4 unsupported）· js **1635**/1635 · native **1677**（1675+2）——与 WI19 基线逐位一致，零失败零回退 |
| `check-test-counts.mjs 1672,1633,1635,1677` | exit 0 |
| age-docs 三检（references/timeliness/garbled --blocking） | 全 exit 0 |
| `check-log-order.mjs` | exit 0（日期组单调连续） |
| `check-plan-receipt-format.mjs docs/plans/nop-engines-formats` | exit 0 |
| `plan-status.mjs --check`（wi12–wi18 七份逐份） | 全部 delivery-ready |
| 机械触碰面对账（git 4e6d43e..HEAD） | 92 文件 = 7 个新 module 树 + moon.work +6 member 行 + 声明文档面（map/roadmap/log/plan/ISS-0053/WI19 报告）——**零 compat 家族文件、零越面编辑**（见 F-0） |

---

## Findings（按严重度，每条单一 carrier）

### P0

无。

### P1

**F-1 WI20 回执声明了不存在于树中的修复：「F-3→datav 降级表登记注记」——d68f986 实际只改 map §6.5 nop-sys 行 + WI19 报告 + roadmap，`modules/nop-datav/README.mbt.md`（及其它任何面）零 NaN/fail-silent 登记注记落地。**

- 事实（实跑实读）：
  - `git show --stat d68f986`：仅 3 文件（module map、WI19 报告、roadmap），无 datav README。
  - `grep -rn "NaN" modules/nop-datav/` → 零命中；`grep "NaN\|fail-silent\|禁注\|非有限\|程序化"` 在 `modules/nop-datav/README.mbt.md`、wi16 plan、module map、`docs/logs/2026/12-28.md` 全部零命中。
  - roadmap L27（WI20 回执行）原文：「F-2/F-3/F-4 按报告 carrier 登记（F-2→WI31 裁决、**F-3→datav 降级表登记注记**、F-4 登记不修）」——F-2（WI31 延后裁决）与 F-4（登记不修）确为「登记于回执/报告」的合法处置，唯 F-3 声明的是**对交付物的注记编辑**，且该编辑不存在。
- 影响：回执与树不符——hard rule 8「nothing is reported green that was not run」的同族违反；WI19 F-3（NaN fail-silent 观察项）的登记载体实际悬空，且 WI22 消费本阶段报告时若信回执会漏掉它。WI10 P1-1 先例（「门禁复跑 exit 0」回执证伪）证明这类不实回执正是流程最贵的失败模式。
- Carrier：本 roadmap WI22——①把 F-3 注记实际补进 `modules/nop-datav/README.mbt.md` 降级表（或显式改判 F-3 为「登记不修」并在 roadmap 回执行勘误）；②回执行 F-3 段勘误注记（不重写历史，追加 erratum）。
- Why-new：WI19 报告 F-3 只提出观察项与建议载体，未执行也未验证落地；WI20 回执为本审首次对落地性实查——prior 报告/issue/lesson 均无此面。

### P2

**F-2 nop-credential「错误码闭面」声明与上游实态不符 + W11 创建路径归属裁定被切宿主的裁决理由与本 module 自身注入模式自相矛盾——访问控制证据面被静默削弱。**

- 事实（上游探针亲读 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca…`，merge-base 祖先关系沿 plan 钉定）：
  - 上游 `crypto/CredentialErrors.java` 实测含 `ERR_CREDENTIAL_ADMIN_REQUIRED`（L208）与 `ERR_CREDENTIAL_OWNER_NOT_ALLOWED`（L222），均由 `NopCredentialBizModel.saveCredential` **同一创建路径 W11 块**（约 L215-260）抛出：user 级创建无登录态→OWNER_REQUIRED、admin 代建缺 ownerId→OWNER_REQUIRED、system 级带 ownerId→OWNER_NOT_ALLOWED、system 级登录非 admin→ADMIN_REQUIRED、普通用户 user 级→ownerId 强制=当前登录用户。
  - 本 module `errors.mbt` 只镜像十变体（无 EOwnerNotAllowed/EAdminRequired），且 `EOwnerRequired`/`EOwnershipImmutable` 在包内**零 producer**（仅测试匹配）；`validate.mbt` 五序在 scope 归一后即止，`SavePlan.owner_id` 未做任何归属裁定透传。README 降级表仅登记「OWNER_REQUIRED 规则本体=宿主编排」「OWNERSHIP_IMMUTABLE 比对=宿主」两行。
  - 裁决矛盾：该 W11 块是纯判定（`IUserContext.get()`/`isAdmin`/null 检查）——本 module 的 `can_see`/`write_denial_reason`/`check_grantable`/`check_single_access_visible` 全部以**注入 UserContext+admin-roles** 承载同构判定并入了保真面；独独创建路径归属裁定被推给「宿主编排」，无能力差异理由。同时 README/plan（(c) 裁决）宣称错误面为「码闭面/十变体镜像」，与上游错误码实态（≥12 码）不符。
- 影响：15-vs-18 字段闭面裁决本身有据（README 关键发现③登记，本审不翻案）；被削弱的是**授权判定证据**——「save 纯校验面」声称镜像 `saveCredential`，实际漏掉创建路径的全部归属强制规则，宿主侧若按 README 组装会拿到一个接受任意 owner_id 的校验面；错误闭面声明失真使后续 compat/consumer 对错误域对账（WI32 族）时再次踩坑。
- Carrier：本 roadmap WI22——三选一显式裁决并回写：①W11 创建路径归属裁定按 (b) 面同形补入 `validate_save_credential`（注入 has_login/is_admin，纯判定，加测试）；②或 README 降级表把 OWNER_NOT_ALLOWED/ADMIN_REQUIRED 两码与 W11 五规则逐条登记为宿主面并说明与 (b) 面的口径差异；③错误面声明改「裁决 (c) 十变体」并注明非上游全集。不双记。
- Why-new：WI18 plan/README 关键发现③只登记字段面 18-vs-15，未对创建路径规则本体与错误码全集做过清点；WI19 深审 credential 面 spot 仅确认「归属判定注入参数化」在位，未对照 saveCredential 创建路径；ISS/lesson 无此面。

**F-3 nop-datav 手写 JSON 解析器静默错值路径未登记未测试：代理对不合并、指数 Int32 累加溢出可致亿级循环挂起、接受上游会拒绝的非法 JSON——与 README「显式失败，无静默降级」头版声明相抵。**

- 事实（`modules/nop-datav/src/model/json.mbt` 全文亲读 + `datav_wbtest.mbt` 唯一 JSON 测试 L669 只锁 happy path）：
  - `parse_string` `\uXXXX`：`Int32::unsafe_to_char(code)` 直接写码元——`\uD834\uDD1E`（星面字符，标准 JSON 转义形）不做代理对合并，产出两个孤立代理码元组成非法 String，静默错值非报错。
  - `num_from_token` 指数按 `Int32` `exponent*10+d` 累加——`1e99999999999` 静默回绕；回绕到负值时 `abs_int`（`-v`）对 `Int32::MIN` 仍为负，`for _k in 0..<abs_int(exponent)` 的行为/`exp10` 亿级乘法循环构成对单条 snapshotContent 的潜在挂起/垃圾值路径，无守卫无测试。
  - 接受面 diverge：前导零（`01`）、字符串内未转义控制字符均被接受——上游 JsonTool（fastjson 族）拒绝；即本解析器**接受上游拒绝的输入**且无差异登记。
- 影响：解析面是 ScreenLayout 快照内容的唯一入口（宿主可注任意文本）；与 README L46「ScreenLayoutParser 显式失败，无静默降级」的契约口径直接冲突（布局校验显式失败，解析层却可静默错值/挂起）；WI19 F-3 只覆盖 NaN 比较器面，解析器面未被任何报告触及。
- Carrier：本 roadmap WI22——①最小修复：`\u` 高位代理对合并（低半跟随校验）+ 指数解析 clamp/上限显式 `EInvalidScreenLayout` + 前导零/控制字符拒绝（或逐项登记 README 降级表「接受面 diverge + \u 星面/指数溢出=宿主禁注」）；②每个修复点补一个负例测试；③ISS-0053 族（Int32 静默算术回绕）新增实例记入该 issue 待办面。
- Why-new：WI16 plan/README 只登记「数字手写累加投影」与 2^53 精度降级；WI19 F-3 只锁 alert NaN；ISS-0053 只登记 sort/移位两实例。解析接受面/溢出面为全新未登记面。

**F-4 lesson-11 族「三振晋 WI31 checklist 硬行」的载体只存在于审计记录散文里——WI31 工作项文本（roadmap L71）与任何 checklist 权威面均无该硬行；冷启动 WI31 执行者按合同读 roadmap/owner doc 时不可见。**

- 事实：WI19 报告 F-4 与 WI20 回执（roadmap L26/L27）两次以散文声明「sibling-parity/交付窗口 map 行同步晋 WI31 checklist 硬行」；实查 roadmap L71 WI31 行原文仍只有「报表竖切片集成示例…deps: WI1, WI23, WI25, WI30」，无 checklist 字样；`docs/lessons/`、`docs/skills/common/`、module map 均无承载面。同族散落还有：WI9 回执「复盘候选（同级 README 结构 parity 检查）留 roadmap 复盘 WI」、WI11 回执「复盘候选：子代理触碰面显式枚举+git log -S 扫描（WI复盘 承接）」——三处 carry-over 候选均无单一权威清单面，WI37（复盘 WI）文本也未含收集指令。
- 影响：假闭环风险——三振裁定在记录上完成、在载体上缺失；WI31/WI37 冷启动执行者只按工作项文本工作，硬行不会被执行；lesson-11 族第四实例（见 F-5）已经发生，防线的缺失正被证实。
- Carrier：本 roadmap WI22——把「交付 WI 必须在交付窗口内同步 map 行 + README/plan/日志三面计数（sibling-parity 硬行，lesson-11 族）」补进 roadmap WI31 工作项文本（或 WI37 若裁决改挂复盘）；WI9/WI11 两条复盘候选并入 WI37 文本或单一登记面（`docs/issues/` 记录亦可），二选一不双记。
- Why-new：WI10 报告 F-3/F-4 消费的是「复选框未勾/文档勘误」，未审 carry-over 载体真实性；WI19 F-4 提出晋级建议但未审其落点。非既有 finding 复读。

### P3

**F-5 WI20 修复本身制造 lesson-11 族第四实例：map §6.5 nop-sys 行补齐了交付 cell 与「声明未消费」标记，但缺六个同侪行（WI13–WI18）全部携带的「；nop-engines-formats WIxx」收尾标记，且形态用「已交付（」而非同侪「盘点；\*\*已交付\*\* `modules/…`（…）；…WIxx」形。**

- 事实：`docs/architecture/nop-moonbit-module-map.md` L189 nop-sys 行结尾为「…锁 lease/fencing 双条件）」，无 WI 标记；L190–196 六行均以「；nop-engines-formats WIxx」收尾（grep `nop-engines-formats WI12` 全文件零命中）。WI20 回执自称「同侪形」。
- 影响：弱——语义无失真，但恰是刚裁定为「checklist 硬行」的同族形态缺口在修复 commit 内复现，佐证 F-4 的防线缺口。
- Carrier：并入 WI22 F-4 同一修复面（补 WI12 标记一行即可，不另立项）。
- Why-new：WI19 F-1 的清点对象是行缺位本身，d68f986 修复后的形态 parity 未被复核；lesson-11 族判例「措辞/形态与实态不符即 finding」适用。

### F-0（对账确认，非 finding）

**跨会话污染专项：零污染。** `git log 4e6d43e..HEAD` 13 commit 逐个 `--stat` 核对：7 个 feature commit 各只触自身 module 树 + moon.work 一行 + 本 roadmap 声明面（map 行/plan/log）；WI15 commit 额外携带 ISS-0053（nop-stream 规避形的 issue 登记，属该 WI 声明面）；d68f986 只触 map/报告/roadmap。92 个变更文件中零 compat 家族文件、零其它 roadmap 文档、零上游 worktree 改动。八个 compat roadmap 的并存系用户裁决的并发会话内容，未进入本窗口任何提交。

---

## 弱证明角专项裁决（adversarial angles 逐项回答）

- **nop-stream SHA-256 无 constant-time/侧信道声明**：**in-contract，不立案**。消费面=GraphIRFingerprint（结构配置指纹）与 nop-file `compute_file_hash`（完整性元数据），输入均非机密、无 HMAC/MAC 用途；constant-time 不在上游 `MessageDigest` 契约内。两处 README 均只声明「byte-stable/lowercase hex」契约，无安全声明即无不实。残余 watchfulness：若后续 WI 将该哈希复用为任何密钥派生/凭证面（credential module 已在库），须显式换密码学实现并登记。
- **nop-file 去重投影无 store**：**诚实**。README 降级表显式「fileHash→fileId 去重索引上游不存在——本面不建模」「refcount query=host」；`refcount_reverify` 四态决策纯函数 + 注入 refs 参数，无 store 冒充。与 roadmap「宿主边界」口径一致。
- **nop-credential 18-vs-15**：字段闭面裁决本身有据（scope/ownerId 判定面参数承载已登记）；**但见 F-2**——被削弱的是创建路径归属规则与错误闭面，非字段面。
- **nop-datav JSON 解析器**：**见 F-3**（divergence 未登记未测试，实锤）。
- **nop-metadata tokenizer**：词法面（单引号字符串+'' 转义、`--` 行注释、其余单字符 token 产出）对闭集外方言（反引号标识符/`/* */`/`>=` 复合运算符）走 fail-closed `EUnparseable`/显式错误路径，README 降级表 L83 登记「WITH RECURSIVE/复杂方言/多语句/非 SELECT/UNION=显式错误」；未发现静默错血缘路径，**不立案**（watchfulness：`>=` 类复合运算符被拆为双 token 后解析结果未做负例测试，建议 WI22 顺手补 1 个负例，随 F-3 载体零成本）。
- **复盘 readiness**：盘点面（无 dead code、无 TODO 残留、lesson 候选 dedup 状态）WI19 F-4 已实扫，本审抽验成立；**但 carry-over 载体面见 F-4**——readiness 清单本身缺单一权威面，是本阶段真正的复盘风险。

## Dedup（why-new 汇总）

- WI8 阶段 1 深审（M1 七 module）/WI10 阶段 1 开放审（P1×2 越面残留+回执不实、P2×2、P3×2）：对象均为阶段 1 面与 ISS-0052 事件；本期七 module/审计链不重叠。F-1 与 WI10 P1-1 同族（回执不实）但为**新实例**（新 commit、新声明面），不构成复读。
- WI19 阶段 2 深审 F-1..F-4：F-1（nop-sys 行缺位）已修——本审 F-5 审的是**修复形 parity**，非复读；F-2（guide 指针不对称，carrier WI31）dedup 不再立案（实查 reusable-modules/stream-engine 仍无指针行，与其「延后裁决」状态一致）；F-3（NaN 比较器）dedup——本审 F-1 审其**落地性**、F-3 审**解析器新面**；F-4 复盘裁决消费面成立，carry-over 载体面为本审 F-4 新面。
- ISS-0044（计数转录）：14 module 机械计数与 map/plan 声明抽验吻合（rule25/wf28/task34/job13/batch35/retry13/tcc27/sys32/dyn18/metadata32/stream41/datav14/file12/credential22=346），未复发。ISS-0045：本期 7 README 钉节均在位。ISS-0050（payload 漂移）：wi12–wi18 七 plan `plan-status --check` 全 delivery-ready，未复发。ISS-0051（日志 slug）：本期日志落 `12-28.md`（主 worktree 落位），`check-log-order` exit 0。ISS-0052/0053：无未授权面触碰；ISS-0053 规避形在位（nop-file sha256 含 `shift >= 32` 守卫 L44，UInt32 移位面干净）——F-3 指数溢出为其**新实例候选**（Int32 算术回绕族），已挂 carrier。
- lessons 01–13：lesson-11 族第四实例 = F-5（新实例非复读）；lesson-10（payload 续期）无复发事由；lesson-13（日志日期组）exit 0。

## 残余 watchfulness（不立案，留观察）

1. SHA-256 双实现的密码学复用风险（见上裁决）。
2. datav `json_int` floor 投影对 `-0.0`/超大整数边界（已限 Int32 域，风险低）。
3. metadata tokenizer 复合运算符负例覆盖（随 WI22 顺手补）。
4. WI15 normalize 1702 行单文件为全 roadmap 最大单文件，WI37 清理窗口可评估拆分（纯布局，无行为面）。

## 抽查文件锚（复核可复现）

- `modules/nop-datav/src/model/json.mbt` L143-198（parse_string `\u`）/L355-365（num_from_token 指数累加）/L345-352（abs_int）/L107-135（parse_number 接受面）；`datav_wbtest.mbt` L669-718（唯一 JSON 测试）
- `modules/nop-credential/src/model/validate.mbt` L49-87（五序止于 scope 归一）/`errors.mbt` L17-28（十变体，EOwnerRequired/EOwnershipImmutable 零 producer）；上游 `NopCredentialBizModel.java` L215-260（W11 块）、`CredentialErrors.java` L208/L222
- `docs/roadmaps/nop-engines-formats-roadmap.md` L26-27（WI19/WI20 回执行）/L71（WI31 文本）；`docs/architecture/nop-moonbit-module-map.md` L189（nop-sys 行无 WI 标记）vs L190-196（六同侪行带标记）
- `git show --stat d68f986`（3 文件，无 datav README）；`grep -rn NaN modules/nop-datav/`（零命中）
