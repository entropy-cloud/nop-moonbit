# WI29 最终开放式审核报告 — nop-kernel-runtime（冷启动独立，对抗式）

- 日期：2026-12-28
- 审计者：wi29-open-auditor（冷启动独立；非 lead、非 wi27-deep-auditor、非 wi9/wi11/wi17/wi19/wi26 任一前审者、非任何 wi*kr actor）
- HEAD：`5443b19`（工作树 clean）
- 方法：`docs/skills/common/open-ended-audit-prompt.md` 原文执行；对抗角度 = ISS-0044 族晋级链、WI31 清单完备性、端态跨模块契约漂移、examples/nop-kernel 脆性、回执/日志卫生、lesson 捕获缺口
- Dedup 基线：docs/audits/2026/ 全部 23 份报告（重点 wi9/wi11/wi17/wi19/wi26/wi27）、docs/issues/ ISS-0001..0047、docs/lessons/ 01–09、roadmap Deep Audit Record / M2 叙事条目

## Verdict

**passes open-ended audit**（P0 = 0，P1 = 0；P2 3 + P3 4，均有 carrier，不阻塞；全部 findings 落 WI30/WI31/既有 issue，无新独立载体需求）。全量门禁独立实跑逐位合基线；WI28 四项修复落地核验一致；新发现集中在**流程晋级链停滞**（ISS-0044 族第 6–8 次复发面）与 **WI31 待办清单不完备**，均属收尾 WI 应消费面，非交付缺陷。

---

## Findings

### F-1（P2）ISS-0044 晋级链仍未闭合——复发证据已充分，本次应立项 check script

- **Anchor**：`tools/` 目录（无 `check-test-counts.mjs`，实测 `ls tools/` 13 个脚本零计数对账）；`docs/lessons/09-test-counts-and-receipt-hygiene.md` 晋级路径行「check 脚本……**待复发面收敛后立项**」。
- **Evidence**：lesson 09 落地（WI20）之后同族又复发至少 3 次：① WI27 F-1（module map ioc 计数 24≠20）；② WI28 第一轮复审抓获 F-3 替换静默 no-op（roadmap L28 自记「ISS-0044 追记 1 同款」）；③ 本审新抓：commit `4b8feb7` 提交说明声称「tick roadmap WI27/**WI28**」，实际 diff 只勾 WI27，WI28 checkbox 至今 `[ ]`（plan-status 实测 27/31 done，remaining 含 WI28）——「声称已做而实未做」第 3 次出现（WI12 初稿、WI28 F-3 之后）。「待复发面收敛」的缓期前提已被证伪：复发面未收敛，反在 lesson 之后再增 3 例。
- **Severity**：P2 —— 非”新违规“而是既有 issue 的升级触发条件已满足但无人执行；每次人工审核都在重复支付同一对账成本（WI27 全量 16-module 计数对账即此成本实例）。
- **Why-new**：dedup ISS-0044（open）+ lesson 09；前五审中仅 WI19 F-2 提过升级缺位（当时按 lesson 09 缓期裁决）。本条不重复登记 issue，而是以新复发证据（lesson 后 3 例）主张缓期条件失效、晋级应即刻执行。
- **Carrier**：WI30（落 `tools/check-test-counts.mjs` 或等效门禁：实跑四 target 抓 tail 原始行 + module map 计数列机械对账；同时 ISS-0044 追记 3 注记本审证据链）。

### F-2（P2）roadmap `## Deep Audit Record` 仍为 `(empty)`——WI27 交付承诺「回执记入 Deep Audit Record」未兑现

- **Anchor**：`docs/roadmaps/nop-kernel-runtime-roadmap.md` L119–121（`## Deep Audit Record` + `(empty)`）。
- **Evidence**：WI27 工作项定义明文「回执记入本 roadmap `## Deep Audit Record`」（L67），WI27 已勾 `[x]`；`4b8feb7` 只在 M2 下加了叙事条目（L27），Record 节未落行。先例成立：`nop-first-batch-roadmap.md` 的 Deep Audit Record 已有完整 dispatch/accepted 行对（wi20/wi22 两轮在案）。另注意本审委托与 WI28 叙事均把「两轮 re-review token」写在 M2 叙事里，而 Record 节仍空——同一事实两个候选面并存，恰是规则 6 反模式的前兆。
- **Severity**：P2 —— 已勾工作项的字面 Deliverable 部分缺失；审计链终点无统一回执面。
- **Why-new**：WI27 报告 §7 自记「Deep Audit Record 空待本审回执（由 coordinator 落行）」——即已知待办，但 WI28 只修了报告列出的 4 条 finding，未消费此待办；本审首次将其升级为 finding。
- **Carrier**：WI30（lead/wi27-deep-auditor 交付的 paste-ready 行落 Record 节；本审行一并落入）。

### F-3（P2）WI31 清理候选清单不完备——跨包重复远超 substring_from×5/char_at×2

- **Anchor**：WI27 报告「WI31 预扫候选」节 + roadmap L28（均只记 substring_from×5、char_at×2）。
- **Evidence**：本审 `grep '^fn \|^pub fn ' modules/*/src`（去 `_test`）机械对账，同签名跨包私有重复新增 5 族（WI27 记录之外）：
  - `chars_of(s)->Array[Char]` ×5：nop-codegen/src/render/render.mbt:58、nop-codegen/src/task/task.mbt:221、nop-xdefs/src/parse/parse.mbt:293、nop-xdefs/src/check/check.mbt:808、**nop-timeseries-query/src/bucket.mbt:8**（roadmap 外 module）；
  - `find_char(s,Char)->Int32` ×5（另有 xpl parse 同名异签名变体 1）：nop-config source:244、enhance:464、nop-xdefs parse:302、model:476、check:843；
  - `trim_str` ×5：codegen render:76、config enhance:478、xdefs parse:337、xpl parse/helpers:22（+config source 内变体）；
  - `substring(s,start,end)` ×2：xdefs parse:324、check:830；`split_csv` ×2：xdefs parse:360、check:855。
  合计与已录候选相加，跨包重复私有 util 约 7 族 24 处；且 `nop-timeseries-query` 的实例归属另一 roadmap 清理范围，需要跨 roadmap 协调而非单边收敛。
- **Severity**：P2 —— WI31 的清理验收以「行为保持去重」为 Deliverable，清单缺半则该 WI 无法按完整清单收口，复发审核成本照付。
- **Why-new**：WI27 只录 2 族 7 处；本审为首次全 16+module 私有函数名对账。
- **Carrier**：WI31（按本清单扩展候选；包边界权衡〔共享 util 包 vs 维持包私有〕与 timeseries-query 归属由 WI31 一并裁决）。

### F-4（P3）WI28 状态面三分裂：checkbox 未勾 + 叙事已宣结清 + commit message 假称已勾

- **Anchor**：roadmap L68（`- [ ] WI28`）vs L28（「WI28 载体结清……终审 pass 全 4 findings 关闭」）vs `4b8feb7` 提交说明「tick roadmap WI27/WI28」。
- **Evidence**：git show 实测该 commit 仅勾 WI27；plan-status 实测 remaining 含 WI28。WI29（本审，`deps: WI28`）在 WI28 未勾状态下即被派发，流程顺序面亦与之冲突（accept-then-tick 纪律在 WI25/WI24 用「post-acceptance, payload-excluded」显式处理，此处无对应注记）。
- **Severity**：P3 —— 状态权威面（checkbox）与叙事/提交说明漂移；不涉交付实质。
- **Why-new**：dedup ISS-0044 族（声称已做实未做第 3 例，F-1 已并案主张脚本化）；checkbox/派发顺序面为 WI27 报告之后新事实。
- **Carrier**：WI30（勾 WI28 或补「验收后勾选」注记；与 F-1/F-2 同批落地）。

### F-5（P3）examples/nop-kernel 零 CI 覆盖 + up-tree 路径脆性无失效说明 + owner-doc 无户口

- **Anchor**：`.github/workflows/check.yml`（全部步骤运行根 workspace；无任何 examples/nop-kernel 步）；`examples/nop-kernel/moon.work`（10 member 全部 `../../modules/...` up-tree 相对路径，注释只说明形态不说明失效模式）；`docs/context/codebase-map.md`、module map 均 grep 零命中该样例。
- **Evidence**：实测成员级四后端 224/224 绿（本审复跑），但 CI 永远不跑它：任何 module 改名/移动/删除使 `../../modules/nop-*` 断链、或依赖 module API 变更使样例编译失败，根 CI 保持全绿，样例静默腐烂。失效模式（member 路径断裂时 moon 报错形态）与「改名时需同步嵌套 moon.work」无任何文档承载；plan §4.3 钉形与 README 注释覆盖「为什么嵌套」，未覆盖「何时会坏」。样例作为 M6 验收交付物，在 codebase-map（入口/变更路由 owner）中无行。
- **Severity**：P3 —— 端态腐化风险，非当前缺陷（当前实测绿）。
- **Why-new**：WI26/WI27 均以「独立嵌套形、根计数零变化」为口径正面记录，未审其持续可维护性；ISS-0024（CI never runs）/ISS-0042（first CI run 未验）为根 workspace 面，不覆盖样例。
- **Carrier**：WI30 或 WI31（最小修法三选一：CI 加成员级步 / packaging §4.3 或样例 README 补失效与同步说明 / codebase-map 增行；裁决权 WI30）。

### F-6（P3）WI27/WI28 交付无 docs/logs 节；且 WI27 F-2 的「先例」断言与现档不符

- **Anchor**：`docs/logs/2026/12-28.md` 全部 22 个 `###` 节（实测清单：WI1–WI8/WI13–WI16/WI21–WI25 落地节 + WI26 补记节；**无 WI9–WI12、WI17–WI20、WI27、WI28 任何节**）。
- **Evidence**：规则 7「Log after significant changes」——WI27 审计记录 + WI28 四项修复（module map/roadmap/ISS-0045/log 四文件）属显著文档变更。WI27 F-2 依据「WI17/WI18、WI19/WI20 修复均有日志节」的先例断言判 WI26 缺节，但本审实测该先例断言在现档中无对应节——F-2 的结论（WI26 应补记）仍成立，其论据面有误；冻结报告不回改，注记于此。
- **Severity**：P3 —— 日志链在审核/修复类交付上系统性缺口 + 冻结报告论据面瑕疵。
- **Why-new**：dedup ISS-0036（log discipline 族）新实例；先例断言纠偏为本审首次。
- **Carrier**：WI30（补 WI27/WI28 追溯日志节，注明补记；修复类是否强制日志由该批一并定口径）。

### F-7（P3）三条经验模式未进 lesson 候选清单——WI31 的「经验沉淀」面输入不全

- **Anchor**：`docs/lessons/`（01–09 均无以下三模式）。
- **Evidence**：① **嵌套 workspace §4.3 钉形**：未发布 module 经嵌套 moon.work up-tree member 消费、根 import 会破坏 registry 解析、moon.work 支持 up-tree member 等工具链事实散落 WI25 plan/log，未提炼；② **回执定点续期流**：post-exec 计划面再编辑致 snapshot payload 漂移、closure 时以终态路径集重算定点——WI1/WI13/WI15/WI21/WI25 五处回执反复出现同一处理句式，属可脚本化/可成文模式；③ **计数口径精度**：L91「moon.work 26 members」实为 27 个 member 条目（26 module + `.`）——26 的口径（不含根）无注解，同一句子两读，ISS-0044 家族的精度病在订正文案自身再现。
- **Severity**：P3 —— WI31 Deliverable 前半（经验提炼）的输入清单缺项。
- **Why-new**：lesson 09 只覆盖计数/回执卫生；三条均未登记（grep docs/lessons 零命中）。
- **Carrier**：WI31（纳入提炼清单；③可并入 F-1 的脚本化对账面）。

---

## 复核证据（独立实跑，HEAD 5443b19）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` / `moon fmt --check` / `--target all` | 全 exit 0 |
| `moon test --target all` | wasm 1031 / wasm-gc 992（988+4）/ js 994 / native 1036（1034+2）——与 WI27 基线逐位一致 |
| examples/nop-kernel 成员级 `moon test --target all` | 224/224 × 4 后端 |
| age-docs 三检 + check-doc-timeliness + garbled --blocking | exit 0 |
| check-plan-receipt-format | 125 plans / 123 record / 0 malformed |
| plan-status --roadmap | 27/31 done；remaining = WI28/29/30/31（F-4） |
| WI28 修复落地核验 | F-1 module map L149 ioc「20 测试」在案；F-2 日志 WI26 补记节 L69 在案；F-3 roadmap L87/L91「审核时点」限定在案；F-4 ISS-0045 追记 2 在案——四项与 WI28 叙事一致 |
|WI28 复审 token 形 | `#reverify-wi27-deep-auditor-{1,2}-<8hex>` 与既有 token 形一致 |

## 残余观察项（非 finding）

- 嵌套 moon.work member 路径断裂时的 moon 报错形态未实测（F-5 修法落地时顺带钉定即可）。
- `nop-timeseries-query` 重复 util 的清理归属跨 roadmap，WI31 需与 lead 裁决而非单边改。

## 结论

交付端态（16 module + 样例 + 文档链）在门禁与契约面成立；本审 P2 三条全部指向**收尾流程面**（ISS-0044 晋级、Deep Audit Record 落行、WI31 清单扩展），恰好都是 WI30/WI31 的职责面——按 carrier 落位后 roadmap 可正常收口。报告冻结。

*(paste-ready Deep Audit Record 行见审计者交付 lead 的回执)*
