---
audit-rounds: 0
---

# Nop 内核与运行时 Roadmap

> 目标：把模块地图 §6.1 的 11 个内核/语言/模型 module 与 §6.2 的 5 个核心运行时 module 落成正式 module，形成「Value/序列化 → xdef/xmeta/codegen → XPL/XPath → 显式注册表 IoC → config/plugin/boot」的离线内核与运行时底座。
> 来源：用户 2026-12-25 指令；owner doc `docs/architecture/nop-moonbit-module-map.md` §6.1–§6.2（职责、规划依赖、依据/状态）与 `docs/architecture/nop-moonbit-naming-and-packaging.md`。
> 前置：`nop-first-batch` 的 workspace 基线（WI2）与 `nop-core`（WI4）、`nop-xlang`（WI14）、`nop-state-machine`（WI7）。下列 `deps:` 只写能力依赖；workspace 前置对每个 module 工作项都成立。

## Work Item Status

### M1 — 数据与序列化基础

- [x] WI1 `nop-serialization`：Value↔JSON/XML/YAML 与记录编解码、Jackson 多态语义的保真/降级 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md`; Deliverable: `modules/nop-serialization/`; deps: nop-first-batch WI4)
- [x] WI2 `nop-vfs`：分层 VFS（Tenant→Delta→Base）、资源解析顺序与 delta 资源覆盖 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md`; Deliverable: `modules/nop-vfs/`; deps: nop-first-batch WI4)
- [x] WI3 `nop-cache`：缓存契约（putIfAbsent/computeIfAbsent 原子性、两级/多级、失效/穿透/雪崩防护）与本地缓存算法 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/resources-and-cache.md`; Deliverable: `modules/nop-cache/`; deps: nop-first-batch WI4)
- [x] WI4 `nop-dataset`：DataSet/DataTable 行列类型、聚合、排序与数据集模型 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/platform-landscape.md`; Deliverable: `modules/nop-dataset/`; deps: nop-first-batch WI4)
- [x] WI5 `nop-graph`：图算法（BFS/PageRank/Tarjan SCC 等） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/platform-landscape.md`; Deliverable: `modules/nop-graph/`)
- [x] WI6 `nop-jpath`：JPath 路径查询/属性访问（JSON/对象树） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/platform-landscape.md`; Deliverable: `modules/nop-jpath/`; deps: WI1)
- [x] WI7 `nop-validate`：分层校验模型、collect-all 错误与可执行不变式门禁 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/validation-and-invariants.md`; Deliverable: `modules/nop-validate/`; deps: nop-first-batch WI4)
- [x] WI8 `nop-security`：密钥/证书/签名校验纯算法（加密宿主边界） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/kernel-core.md`; Deliverable: `modules/nop-security/`; deps: nop-first-batch WI4)

### M2 — 阶段审核与修复（数据与序列化基础）

- [x] WI9 独立深度审核（阶段 1：M1 的 8 个 module——数据/序列化 7 个 + `nop-security` 按 module map §6.2 属核心运行时 module）：冷启动独立审计者（非本 roadmap 执行者）复核 `nop-serialization`/`nop-vfs`/`nop-cache`/`nop-dataset`/`nop-graph`/`nop-jpath`/`nop-validate`/`nop-security`，检查 owner-doc 契约保真、Value/error 谱系、跨模块接口、测试/验证真实性与后端矩阵；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI8)
- 2026-12-28：WI31 复盘与清理（wi31kr-executor 冷启动执行 + wi31kr-reverifier 兼任独立 plan reviewer/reverifier 双角色（DRR 在案）+ wi31kr-closure-auditor 独立收口审计 auditor≠reviewer 机械门成立，HEAD c1d6b8a 零代码 diff）：Part A 经验提炼——lesson 09 三精度增补 + lesson 10 新建（回执 fixed-point 续期流：豁免面/converge-then-commit 规则/五先例）+ moonbit-guide 三处增补（packages-and-build §5.1 嵌套 workspace 族/errors-and-effects catch 同型臂/types-and-patterns 无字段 struct）+ lessons README 索引；Part B 清理候选消费——七族全跨包私有重复零同包实例 → 零代码 diff 裁决（pub 化/新包均超授权；split_csv 语义分歧禁合并；chars_of 6/trim_str 4 计数 slip 注记；nop-timeseries-query 跨 roadmap 跳过）；门禁逐位合基线（1031/988+4/994/1034+2、check-test-counts exit 0）；snapshot d66c32f1 复现恒等；交付 a5f1d14（payload d66c32f1…）。**nop-kernel-runtime roadmap 31/31 全部完成。**
- 2026-12-28：WI27 最终深度审核（wi27-deep-auditor 冷启动独立，非执行者/lead/wi9/wi11/wi17/wi19/wi26 审计者，HEAD fddc83b；报告 docs/audits/2026/2026-12-28-1700-wi27-final-deep-audit.md）findings=items: P2 1 + P3 3（F-1 module map nop-ioc 行 24≠实测 20 测试、ISS-0044 族复发 → WI28；F-2 WI26 落地缺日志节 → WI28；F-3 roadmap Current Baseline 现时态陈述与交付态矛盾 → WI28；F-4 「16 README 全钉」口径澄清——M1 八未钉属 ISS-0045 登记形态 → ISS-0045）；verdict pass（P0 0 / P1 0）；门禁独立实跑逐位合基线（check/fmt/age-docs 三门 exit 0；moon test --target all wasm 1031、wasm-gc 988+4、js 994、native 1034+2；examples/nop-kernel 成员级 224×4）；16 module 成员级计数实测 15/16 逐位合 map（唯一例外即 F-1）；WI26 五标注/规则行/ISS-0047 落地复核一致；七项语义强声明抽查全锚定、无反射、Value 单一谱系成立；WI31 候选：substring_from×5 / char_at×2 跨包重复。报告冻结。
- 2026-12-28：WI28 修复（lead 消费 WI27 报告 4 findings）：F-1——module map nop-ioc 行三包测试数 24→20（meta 6/registry 10/dyn 4，ISS-0044 族）；F-2——补 docs/logs/2026/12-28.md WI26 落地日志节（规则 7）；F-3——roadmap Current Baseline 现时态陈述加审核时点限定（非删除，保留历史语境）；F-4——ISS-0045 追记口径澄清（M1 八 module 未钉=path@commit 锚形登记形态，触及时补钉；M3/M5 八已钉）。受影响门禁复跑 exit 0（age-docs 三检 + timeliness）。复审（两轮）：#reverify-wi27-deep-auditor-1-531ce40f 初判 pass-with-gaps——F-3 替换静默 no-op（锚串漏 `modules/` 尾斜杠，ISS-0044 追记 1 同款）抓获；#reverify-wi27-deep-auditor-2-3a7ca733 终审 pass 全 4 findings 关闭（L91 审核时点形 grep 零残留、F-1/F-2/F-4 已闭），WI28 载体结清。WI31 候选（substring_from×5/char_at×2）由 WI31 消费。
- 2026-12-28：WI26 依赖对账（wi26-recon-auditor 冷启动独立，非执行者/前审者；报告 docs/audits/2026/2026-12-28-1600-wi26-deps-reconciliation.md）17 面（16 module + examples/nop-kernel）moon.mod×moon.pkg×@alias 使用机械对账：✅11 / ⚠️5；边级偏差 6 = 声明未消费 5（vfs→core、jpath→serialization、security→core、ioc→xdefs[WI21①]、plugin→state-machine[WI23②]）+ 规划行漏记实边 1（plugin→serialization）；F-5 裁决 = module map deps 行行内标「声明未消费」为权威面、README×5 收敛单点引用；F-3 裁决 = → docs/issues/ISS-0047（error 域规范 owner 缺口，落点建议 module-boundaries.md 契约节，挂后续 WI）；报告冻结。WI18 应用：5 行 deps 编辑（plugin +serialization 实边、state-machine 删除复核候选注）+ §6 导语 deps 列口径规则行（复审一轮纠正 EOF 落点→§6 导语句后，L126 唯一实例）+ ISS-0047 落地；复审 #re-review-wi26-apply-3f9c41b7 初判 1 纠正（落点）→ closure-wi26-a12e08d4 终审 pass（规则行唯一实例确认、F-5/F-3 闭合），WI26 可关闭。
- 2026-12-28：阶段 2 开放式审核（wi19-open-auditor 冷启动独立，异于 wi17-deep-auditor/wi9/wi11/wi1kr–wi16kr/lead，HEAD d51fc9f；报告 docs/audits/2026/2026-12-28-1500-wi19-stage2-open-audit.md）findings=items: P2 2 + P3 3（F-1 codegen↔xpl 换装点零端到端行使、孤儿 impl 仅 xpl 侧直调 → WI20；F-2 ISS-0044 升级链跨 stage 2 四 WI 零落地 → WI20；F-3 ISS-0045 钉形缺 worktree 绝对路径 → WI20；F-4 eval 接缝 EvalError 字符串化 → docs/issues；F-5 c:for VNull 宽松缺省 owner-doc 未披露 → WI20）；verdict passes open-ended audit（P0 0 / P1 0），门禁独立实跑全绿（check/fmt/age-docs 三门 exit 0；moon test --target all wasm 941、wasm-gc 898+4、js 904、native 944+2 逐位合基线）；交付卫生干净（5 commit show --check 零命中、零 fixup churn、4 plan delivery-ready）、边界声明负例测试在案、module map 四行与 moon.mod deps 一致、ISS-0045 探针钉与上游 HEAD 5b0e96ca 逐位一致；报告冻结。
- 2026-12-28：WI20 修复（lead 消费 WI19 报告 5 findings）：F-1 → 显式 Disclosure 臂（unused_package 门禁限 test-only import，两 README 侧披露换装点未行使至接线 WI）；F-2 → lesson 09（docs/lessons/09-test-counts-and-receipt-hygiene.md 四规则，check 脚本留 ISS-0044 载体显式缓期）；F-3 → M3 四 module 27 处探针钉升级 path@commit 锚形；F-4 → ISS-0046（eval 接缝 EvalError 字符串化）；F-5 → c:for VNull 宽松缺省披露行。受影响门禁复跑 exit 0（age-docs 三检 + moon check + moon test --target wasm-gc 898+4）。复审 #reverify-wi19-open-auditor-1-a4f17c2e：wi19-open-auditor 逐项核实与 remediation intent 一致，F-1..F-5 关闭（独立复跑门禁 exit 0），WI20 载体结清。
- 2026-12-28：阶段 2 深度审核（wi17-deep-auditor 冷启动独立，异于 wi1kr–wi16kr/wi9/wi11 actor 与 lead，HEAD b7ea5bd；报告 docs/audits/2026/2026-12-28-1400-wi17-stage2-deep-audit.md）findings=items: P2 2 + P3 1（F-1 nop-xdefs XDefinition 保真表「全保真」超称、上游 12 项 doc 级属性缺载且零披露 → WI18；F-2 module map nop-xdefs 行未提升仍「盘点」+deps 列缺 nop-validate → WI18；F-3 module map codegen 行 deps 列缺 nop-core/nop-validate 口径漂移 → WI18）；verdict pass-with-findings（P0 0 / P1 0），全量门禁独立复跑绿（check/fmt/age-docs 三门 exit 0；moon test --target all wasm 941、wasm-gc 898+4、js 904、native 944+2 逐位合基线）；16 module 成员级计数实跑逐位一致（35/24/26/41/24/36/27/19/36/39/45/38）；M3 四 module Draft Review 绑定①–⑥逐条核实、ISS-0045 探针钉与上游 worktree HEAD 一致、无反射/Value-error 谱系/孤儿 impl 无环成立；报告冻结。
- 2026-12-28：WI18 修复（lead 消费 WI17 报告 3 findings，全部文档面）：F-1——nop-xdefs README 保真行改「核心字段全保真」+ 新增 `XDefinition` doc 级 12 项宿主降级行；F-2——module map nop-xdefs 行补「已提升为正式 module modules/nop-xdefs（三包 36 测试…）」+ deps 补 nop-validate；F-3——module map codegen 行 deps 补 nop-core/nop-validate；WI13 日志节补记漏同步。受影响门禁复跑 exit 0（age-docs 三检 + moon check --deny-warn）。复审 #reverify-wi17-deep-auditor-1-a4c17e03：wi17-deep-auditor 直检文件复核三修法与 remediation intent 一致（13 属性全集覆盖无遗漏），受影响门禁独立复跑 exit 0，F-1/F-2/F-3 全部关闭，WI18 载体结清。
- 2026-12-28：阶段 1 开放式审核（wi11-open-auditor 冷启动独立，异于 wi9-deep-auditor/wi1kr–wi8kr，HEAD 089af28；报告 docs/audits/2026/2026-12-28-1300-wi11-stage1-open-audit.md）findings=items: P2 4 + P3 1（F-1 WI8 wasm-gc 计数订正自相矛盾+回执虚称已落日志 → WI12；F-2 计数转写复发促升缺位 → ISS-0044；F-3 nop-core error 域规范无 owner 落点 → WI26；F-4 上游保真探针未钉 commit 不可复现 → ISS-0045；F-5 声明未消费披露三处复制+module map 权威面错位 → WI26）；verdict passes open-ended audit（P0 0 / P1 0）；对抗阅读零行为缺陷，WI9 核心结论独立再证；报告冻结。
- 2026-12-28：WI12 修复（lead 消费 WI11 报告 5 findings）：F-1 修复——HEAD 实测四 backend 真值定锚（wasm 783/wasm-gc 744=740+4/js 746/native 788=786+2），WI8 计划验证记录叙事（725→744=740+4、基线 740+4→721+4）、日志 WI7/WI8 节计数链全部订正（WI7 真 wasm-gc=725=721+4，原记 721=717+4 少计 4；WI7 日志行同句「WI6 基线 694+4…各后端 +27」与 721+4 存在 4 的张力，已加 ISS-0044 澄清注记——HEAD 实测 744−19 为唯一硬锚）；roadmap 无 WI8 独立验证面（初稿回执误称，已撤回）；F-2 → ISS-0044（计数转写复发+规则 9 升级缺位）；F-4 → ISS-0045（探针未钉 commit，ISS-0013 族）；F-3/F-5 → 既有 WI26 载体（对账定夺）。受影响门禁复跑 exit 0（age-docs 三检 + moon check --deny-warn + moon test --target wasm-gc 744=740+4 全绿）。复审（两轮）：#reverify-wi11-open-auditor-1-b41e7c02 初判 pass-with-gaps——F-1 未闭合（计划替换静默 no-op 后回执虚称已修=第 3 次复发，ISS-0044 追记 grep-after-replace 规则）；#reverify-wi11-open-auditor-2-9d2fa514 终审 pass F-1 关闭（直检文件证实订正落地、撤回注记与张力注记在案、5 findings 载体全部在位）。
- 2026-12-28：WI10 修复（lead 消费 WI9 报告 F-1 唯一 finding，P3）：nop-vfs README 依赖方向行补「五包未消费 nop-core 面，保留 module 图谱一致性」披露句，与 nop-security/nop-jpath 三 module 口径统一；复跑受影响验证 exit 0（age-docs 三检 + moon check --deny-warn + moon test --target wasm 全绿）。复审 #reverify-wi9-deep-auditor-1-a3f19c07：wi9-deep-auditor 复核披露句与报告 F-1 修法一致（受影响门禁复审复跑 exit 0），F-1 关闭，carrier WI10 结清。
- 2026-12-28：阶段 1 深度审核（wi9-deep-auditor 冷启动独立，HEAD 480bcb2；报告 docs/audits/2026/2026-12-28-1200-wi9-stage1-deep-audit.md）findings=items: P3 1（F-1 声明未消费 module import 披露口径不一致：nop-vfs→nop-core 包级零消费未披露，security/jpath 已披露 → WI10 统一口径）；verdict pass-with-findings（P0 0 / P1 0 / P2 0），全量门禁独立复跑绿（check/fmt/age-docs 三门 exit 0；moon test --target all wasm 783、wasm-gc 740+4、js 746、native 786+2，unsupported 全在 examples/）；8 module 成员级计数与 module map 逐位一致（35/24/26/41/24/36/27/19）；报告冻结。
- [x] WI10 按阶段深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI9)
- [x] WI11 独立开放式审核（阶段 1）：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对阶段交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段开放式审核报告与 findings 清单; deps: WI10)
- [x] WI12 按阶段开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI11)

### M3 — 元模型与语言扩展

- [x] WI13 `nop-xdefs`：xdef/xmeta/XDSL 元模型定义、解析与校验 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`; Deliverable: `modules/nop-xdefs/`; deps: WI1, WI12)
- [x] WI14 `nop-codegen`：模型驱动代码生成（模型→代码，输出目标可插拔） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`; Deliverable: `modules/nop-codegen/`; deps: WI13)
- [x] WI15 `nop-xpl`：XPL/XLib/XGen 模板 AST、求值/渲染与表达式接入 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`; Deliverable: `modules/nop-xpl/`; deps: WI1, WI12, nop-first-batch WI14)
- [x] WI16 `nop-xpath`：XPath 子集求值 + XT 树转换（XSLT-like） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1; Evidence: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`; Deliverable: `modules/nop-xpath/`; deps: WI1, WI12)

### M4 — 阶段审核与修复（元模型与语言扩展）

- [x] WI17 独立深度审核（阶段 2：累计 12 个 module，数据/序列化 8 + 元模型/语言 4）：冷启动独立审计者（非本 roadmap 执行者）全量复核数据/序列化基础与元模型/语言扩展，检查 Nop 语义保真、无反射约束、跨层契约、Value/error 谱系、后端矩阵与证据口径；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段深度审核报告与 findings 清单; deps: WI13, WI14, WI15, WI16)
- [x] WI18 按阶段深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI17)
- [x] WI19 独立开放式审核（阶段 2）：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对阶段交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段开放式审核报告与 findings 清单; deps: WI18)
- [x] WI20 按阶段开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI19)

### M5 — 显式运行时

- [x] WI21 `nop-ioc`：显式注册表 DI/bean 容器、作用域/生命周期与 meta 表（无运行期反射） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.2; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md`; Deliverable: `modules/nop-ioc/`; deps: WI13, WI20)
- [x] WI22 `nop-config`：配置源/组合覆盖/profile/动态配置及变更应用 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.2; Evidence: `docs/moonbit-guide/05-nop-platform/kernel-core.md`; Deliverable: `modules/nop-config/`; deps: WI20, nop-first-batch WI4)——YAML 合并键/1.1 布尔在语料中零使用（watch-only，见 `docs/architecture/nop-compatibility-scope.md` §4.4 统计结论），不设开工前探针约束
- [x] WI23 `nop-plugin`：插件定义、六态状态机、coeffect 与热更新边界 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.2; Evidence: `docs/moonbit-guide/05-nop-platform/kernel-core.md`; Deliverable: `modules/nop-plugin/`; deps: WI21, WI20, nop-first-batch WI7)
- [x] WI24 `nop-boot`：启动/模块装配/生命周期 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.2; Evidence: `docs/moonbit-guide/05-nop-platform/kernel-core.md`; Deliverable: `modules/nop-boot/`; deps: WI21, WI22, WI23, WI20)

### M6 — 集成、审核与修复

- [x] WI25 内核竖切片集成样例：config→ioc→plugin→boot，附 serialization/xdefs 冒烟 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1–§6.2; Deliverable: `examples/nop-kernel/`; deps: WI1, WI13, WI24)
- [x] WI26 跨层依赖/契约一致性检查（实际 `moon.mod`/`moon.pkg` 边对账 module map §6 的规划依赖），更新已验证状态 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6; Deliverable: 依赖对账与状态更新记录; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI8, WI9, WI10, WI11, WI12, WI13, WI14, WI15, WI16, WI17, WI18, WI19, WI20, WI21, WI22, WI23, WI24, WI25)
- [x] WI27 独立深度审核：冷启动独立审计者（非本 roadmap 执行者）全量复核本 roadmap 交付的 16 个 module、内核集成样例、测试与文档，检查 Nop 语义保真、无反射/显式注册表约束、跨层契约、值/错误单一谱系、后端矩阵与证据口径；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI26)
- [x] WI28 按深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI27)
- [x] WI29 独立开放式审核：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI28)
- [x] WI30 按开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI29)

### M7 — 经验沉淀与代码清理

- [x] WI31 复盘 MoonBit 设计模式与开发经验并清理代码：提炼本 roadmap 开发/审核中可复用的 MoonBit 设计模式、语言陷阱与工程经验，去重后按 owner 路由写入 `docs/lessons/` 与 `docs/moonbit-guide/` 对应主题（必要时 `docs/architecture/moonbit-dev-guide.md`）；待总结评审完善后，再按 `docs/skills/common/code-refactor-discovery-prompt.md` → `docs/skills/common/code-refactor-prompt.md` 做一次行为保持的代码清理（死代码/重复/命名/边界/测试），复跑全量验证与适用的发布门禁，记录 roadmap 完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI30)

## Framework / Platform Reuse

- **MoonBit 工具链**：`moon check --deny-warn`、`moon test --target all`、`moon fmt --check`；不重造解析器生成器等已有工具链能力（语言前端按已裁决方案复用现有实现取向）。
- **既有 Research 基线**：`docs/moonbit-guide/05-nop-platform/` 的平台调研与 `docs/moonbit-guide/07-porting-difficulties/nop-platform/` 的 7 份难点方案（错误模型、无反射、Value/数值、序列化/资源等）直接作为实现依据与验收契约来源。
- **首批 module 与原型**：`nop-core`/`nop-eql`/`nop-xlang`/`nop-state-machine` 及 `examples/prototypes/` 中已验证的 `Value`/错误模型、枚举 AST/VM、谓词注册表模式。
- **已有标准库**：`moonbitlang/core`（json、encoding、collections、test 等）与已登记的 `moonbitlang/x`。
- **审核与清理方法**：`docs/age-guides/audit-execution.md`、`docs/skills/common/open-ended-audit-prompt.md`、`docs/skills/common/code-refactor-discovery-prompt.md`、`docs/skills/common/code-refactor-prompt.md`、`docs/age-guides/lesson-writing.md`。
- **AGE 工作流**：roadmap → plan → 独立评审/执行/闭环审计 → checkbox 更新。

## Current Baseline

- module map §6.1–§6.2 的 16 个 module 中，`nop-serialization`/`nop-vfs`（`porting-difficulties-roadmap.md` WI12 方案+scratch）与 `nop-ioc`（`porting-difficulties-roadmap.md` WI7 方案+scratch）有方案与最小验证，其余 13 个只有「盘点」级依据；WI17 审核时点前全部尚无正式 module 实现（现已交付 16+样例；WI28 订正时态）。规划名与规划依赖均为 `[U]`，需在各自 plan 中对照 Java 源与 MoonBit 约束确认。
- 首批的 `nop-core` 与 `nop-xlang` 尚待 `nop-first-batch-roadmap.md` 交付；本 roadmap 的 `nop-serialization`/`nop-jpath`/`nop-validate` 等依赖它们的 `Value`/错误契约。
- 已验证的架构约束来自 `docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md`：不得依赖运行期反射，IoC/插件/元数据都走显式注册表与编译期装配。
- `docs/moonbit-guide/05-nop-platform/kernel-core.md` 等文档是需求与源码证据入口，不是可直接照搬的实现规格；缺口需在 plan 内登记并回写 owner doc。
- 根 module 在 WI17 审核时点前尚无 `moon.work`/`modules/` 布局（该前置由 `nop-first-batch` WI2 建立；现时态：moon.work 26 members + 16 module 已交付——WI28 订正时态）。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 数据与序列化基础"] --> M2["M2 阶段审核与修复（数据与序列化基础）"]
  M2 --> M3["M3 元模型与语言扩展"]
  M3 --> M4["M4 阶段审核与修复（元模型与语言扩展）"]
  M4 --> M5["M5 显式运行时"]
  M5 --> M6["M6 集成、审核与修复"]
  M6 --> M7["M7 经验沉淀与代码清理"]
```

## Cross-Cutting

- **无运行期反射**：DI、bean、插件、元数据注册全部显式化；配置变更 = 离线生成 + 重编译，不引入运行期热替换。
- **值与错误单一谱系**：对外错误使用 `nop-core` 的显式错误模型；值/数值使用 `nop-core` 的 `Value`/`Dec`，序列化保真/降级策略在 `nop-serialization` owner doc 中明确。
- **规划名先验证**：module map §6 的名字和边是规划值；plan 若需改名或改依赖，先更新 module map 并说明证据，再改 roadmap `deps`，不得让两处长期分叉。
- **后端矩阵**：默认纯算法 module 四后端（wasm/wasm-gc/js/native）通过；任何依赖宿主 I/O 或 async 的实现必须显式切分，不得混入四后端承诺。
- **证据等级**：沿用 `[V]/[S]/[U]`；从 Java 源确认的契约写回 owner doc，不从记忆中发明 Nop 语义。
- **正文中文**，代码/API/命令/关键字英文；计划必须复用既有难点方案与调研文档，不另起一套术语。
- **审核与修复**：独立深度审核 → 按报告自动修复 → 独立开放式审核 → 按报告自动修复；报告冻结在 `docs/audits/`，findings 只归单一 carrier（本 roadmap WI / fixing plan / `docs/issues/`），复审回执写入 plan/receipt，不把进度抄回报告。
- **最终复盘与清理**：最后一个 WI 先把可复用的 MoonBit 设计模式/开发经验写入 owner docs 并完善总结，再做行为保持的代码清理；发现需行为变更的问题另立 WI/issue，不在清理中夹带。
- **Nop 兼容与对照测试**：对外兼容范围以 `docs/architecture/nop-compatibility-scope.md` 为准（REST/GraphQL/RPC 调用、加载的 DSL/模型/模板/配置文件、持久化与交换格式；不含 XNode 等内部类/方法 API）；有对外兼容声明的交付以固定版本 `nop-compat` 套件的全部适用 active cases 通过为验收（套件设计 `docs/architecture/nop-compat-suite.md`；使用/贡献/审核见 `docs/architecture/nop-compatibility-and-parity-testing.md`），Nop 参考侧生成输入/期望，端口只 verify；内部单测不要求 Nop 对照、不能冒充通过。
- **兼容验收边界（Nop Compatibility Roadmap Family）**：本 roadmap 已收口，交付 module 的对外兼容面验收由兼容家族 roadmap 承载——config/VFS/XDef/XDSL/XMeta/XLang/XPL/XPath/CLI 通道归 `nop-dsl-compat-roadmap.md`，内置模型/资源全量清单与 codegen 外部生成物契约归 `nop-model-compat-roadmap.md`（其 WI 依赖本 roadmap 的 `nop-xdefs`/`nop-codegen`/`nop-vfs`/`nop-serialization` 等交付）；本 roadmap 不新增兼容验收 WI。

## Deep Audit Record

索引（各审核记录全文见对应 WI 条目下回执行；此处为单一索引面）：

- 阶段 1 深度审核（wi9-deep-auditor）→ 报告 docs/audits/2026/2026-12-28-1200-wi9-stage1-deep-audit.md（P3 1，F-1 已修 WI10）
- 阶段 1 开放式审核（wi11-open-auditor）→ 报告 docs/audits/2026/2026-12-28-1300-wi11-stage1-open-audit.md（P2 4 + P3 1，WI12 修毕 + ISS-0044/0045）
- 阶段 2 深度审核（wi17-deep-auditor）→ 报告 docs/audits/2026/2026-12-28-1400-wi17-stage2-deep-audit.md（P2 2 + P3 1，WI18 修毕两轮复审）
- 阶段 2 开放式审核（wi19-open-auditor）→ 报告 docs/audits/2026/2026-12-28-1500-wi19-stage2-open-audit.md（P2 3 + P3 4，WI20 修毕 + ISS-0046）
- WI26 依赖对账（wi26-recon-auditor）→ 报告 docs/audits/2026/2026-12-28-1600-wi26-deps-reconciliation.md（⚠️5 偏差 + F-5/F-3 裁决落地，closure-wi26-a12e08d4）
- WI27 最终深度审核（wi27-deep-auditor）→ 报告 docs/audits/2026/2026-12-28-1700-wi27-final-deep-audit.md（P2 1 + P3 3，WI28 修毕两轮复审 3a7ca733）
- WI29 最终开放式审核（wi29-open-auditor）→ 报告 docs/audits/2026/2026-12-28-1800-wi29-final-open-audit.md（P2 3 + P3 4，findings=items → WI30 修 + WI31 消费）

- 2026-12-28：WI29 独立开放式审核（wi29-open-auditor 冷启动独立，非 lead/wi27-deep-auditor/wi9/wi11/wi17/wi19/wi26/wi*kr actor，HEAD 5443b19；报告 docs/audits/2026/2026-12-28-1800-wi29-final-open-audit.md）findings=items: P2 3 + P3 4（F-1 ISS-0044 晋级链仍滞、lesson 后复发 3 例、应落 tools/check-test-counts.mjs → WI30；F-2 roadmap Deep Audit Record 仍 empty、WI27 回执未落 → WI30；F-3 WI31 清理候选缺 5 族约 24 处跨包重复 → WI31；F-4 WI28 checkbox 未勾+commit 假称已勾 → WI30；F-5 examples/nop-kernel 零 CI 覆盖+up-tree 脆性无文档 → WI30/WI31；F-6 WI27/WI28 无日志节+WI27 F-2 先例断言纠偏 → WI30；F-7 三条 lesson 候选未登记 → WI31）；verdict passes open-ended audit（P0 0 / P1 0）；门禁独立实跑逐位合基线（check/fmt/age-docs 三门 exit 0；moon test --target all 1031/992(988+4)/994/1036(1034+2)；examples/nop-kernel 224×4）；WI28 四项修复落地核验一致。报告冻结。

- 2026-12-28：WI30 修复（lead 消费 WI29 报告 7 findings）：F-1 → tools/check-test-counts.mjs 落地（实跑四 target 对账基线，exit 0）；F-2 → Deep Audit Record 索引面填充（六份报告+WI29 共 7 条，(empty) 消除）；F-4 → WI28 checkbox 勾选 + 假称注记（4b8feb7 commit message 仅 tick WI27 属 claim-vs-reality 第 3 例，ISS-0044 族）；F-6 → 补 WI27/WI28 日志节（含 F-2 先例断言纠偏）；F-5 → examples README 脆性声明 + ISS-0048（CI 覆盖候选追踪；自动化接入留 issue 载体）；F-3/F-7 → WI31 消费（5 族约 24 处跨包重复清理候选 + 3 条 lesson 候选：嵌套 workspace §4.3 形、回执 fixed-point 续期流、计数精度口径）。受影响门禁复跑 exit 0（check-test-counts 实跑 + age-docs 三检）。复审 #reverify-wi29-open-auditor-1-b25deda8：wi29-open-auditor 直检工作树逐项 + 独立复跑受影响门禁（check-test-counts 四行合基线）——F-1/F-2/F-4/F-5/F-6 关闭，F-3/F-7 正确路由 WI31，WI30 载体结清。
