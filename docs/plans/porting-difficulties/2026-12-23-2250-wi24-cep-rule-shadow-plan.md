---
status: active
mission: porting-difficulties
work-item: M5-WI24
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2250-wi24-cep-rule-shadow-plan IoT CEP、规则引擎与设备影子移植方案

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M5-WI24（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D3，高severity，已盘点）、已交付 WI22（TelemetryEvent 出口）/WI23（时间窗口消费面 CepRuleEvaluator:272-304）

## Current Baseline

- WI22、WI23 已交付（HEAD `ee01bca`）：TelemetryEvent 统一出口与时间窗口消费面已锚定（`CepRuleEvaluator.java` 753 行）。
- IoT 盘点 D3「CEP/规则链/设备影子」严重度=高：已知锚点（`/Users/abc/app/nop-app-iot`）：`module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/CepRuleEvaluator.java`（753 行：CEP 头 + 三模式 + Sliding/TumblingEventTimeWindows）、`module-device/iot-dev-service/.../shadow/DeviceShadowService.java`（237 行：条纹锁 64 + expectedVersion 冲突 `ERR_DEV_SHADOW_VERSION_CONFLICT`）、规则链 Groovy 脚本动作（动态编译，MoonBit 侧无对应物——盘点关键发现）、nop-stream 进程内引擎（平台层）。告警（N4）、OTA（N2）、导出（N3）、数字孪生（N5）等 N1–N5 待立项项不在本 WI。
- `07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md` 尚不存在（README WI24 行占位）。
- MoonBit 基线全绿；流处理参考 worktree 实存 `docs/moonbit-guide/03-engineering/async-and-concurrency.md`（worktree 无 `05-nop-platform/` 目录，禁止引用）。
- IoT 源码语料：`/Users/abc/app/nop-app-iot`（只读；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/`——各 module `src/main/resources/_vfs/` 原件除外）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) CEP 承载：`CepRuleEvaluator` 的模式语义（头事件 + 三模式 + Sliding/TumblingEventTimeWindows）→ MoonBit 窗口/模式匹配纯函数（事件时间语义、窗口边界对齐 WI23 分桶）与 nop-stream 依赖的替代（进程内引擎子集 vs 事件溯源重放裁决）；(b) 规则链动作：Groovy 脚本动作动态编译（MoonBit 无对应物）→ 替代裁决（动作声明化：内置动作枚举 + 参数表 vs 保留 Groovy 归 host vs 表达式子集接 WI16 求值器）；(c) 设备影子：`DeviceShadowService` 的条纹锁 64 + expectedVersion 乐观并发 → MoonBit 影子状态纯变换 + 版本冲突语义（接 WI14 观察者注入与 WI13 INV-4）；(d) 三者编排：CEP 输出 → 规则动作 → 影子更新的管线拓扑与背压（接 WI23 BoundedWriteQueue 范式）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无 CEP/影子原型 WI——本 WI 以 §5 scratch 样例（[V]，窗口聚合纯函数 + 影子版本冲突语义的最小可运行样例）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补 cep_shadow 原型 WI，或论证推迟理由，双分支写死）。
- 同步更新：`nop-app-iot/README.md`（WI24 行实链 + 状态）、`07-porting-difficulties/index.md`（WI24 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不移植 nop-stream 全引擎（仅窗口/模式子集语义）。
- 不实现 Groovy 解释器（裁决替代方案）。
- 不处理告警（N4）、OTA（N2）、导出（N3）等 N1–N5 待立项项。
- 不处理 WI25+ 难点。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D3 行）、`docs/moonbit-guide/03-engineering/async-and-concurrency.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/cep-shadow-scratch/`（gitignore、独立包、不并入根 workspace）。
- IoT 语料只读取证；MoonBit 侧验证不依赖 IoT 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — CEP/规则/影子面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的窗口/模式/影子并发调用点（如 `CepRuleEvaluator.java` 的窗口构建处或 `DeviceShadowService.java` 的条纹锁取得处）。）

- [x] Add: 取证：`CepRuleEvaluator.java` 的模式语义全文（CEP 头定义、三模式类型、Sliding/Tumbling 窗口参数与时间语义、触发输出）、规则链结构（规则定义模型、条件/动作编排、Groovy 动作的脚本来源与执行点）、`DeviceShadowService.java` 的并发模型（条纹锁分布、expectedVersion 校验、冲突错误路径）、影子状态模型（期望值 vs 报告值 vs 合并）、nop-stream 依赖点。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（窗口边界确定性（对齐 WI23 分桶纪元）；影子版本冲突可观测（不静默覆盖）；Groovy 替代不得引入图灵完备脚本面（除非裁决归 host）；事件语义等价：同一事件序列 → 同一窗口触发序列）、§3 候选方案 ≥3 个含否决理由（按 (a)–(c) 展开：窗口语义自研子集 vs nop-stream 移植 vs 事件溯源重放；动作声明化 vs Groovy 留 host vs 表达式子集；影子：纯变换 + 显式版本 vs 条纹锁直译（否决：无线程）；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含窗口/动作/影子的 MoonBit 语义规格 + 三者编排拓扑）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的窗口/并发调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D3 一致；候选方案有否决理由；编排拓扑完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `03-cep-rule-shadow.md`（§5、§6）, `_tmp/cep-shadow-scratch/`, `nop-app-iot/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（滑动/滚动窗口聚合纯函数（事件时间边界对齐 WI23 分桶）+ 设备影子版本冲突语义（expectedVersion 校验 + 冲突错误 + 观察者通知接 WI14）+ 内联测试：窗口边界、乱序事件、版本冲突、影子合并）。在 `_tmp/cep-shadow-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「窗口边界有正反例」「版本冲突有测试」「动作声明化覆盖语料全部动作类型或登记例外」），并显式处理原型归置（双分支写死：建议 roadmap 增补 cep_shadow 原型 WI 或论证推迟至 WI23 formula/时序原型合流；无 as-needed 残留）。
- [x] Fix: `nop-app-iot/README.md` WI24 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI24 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI24 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi24-executor

## Draft Review Record

- dispatch review #review-20261223-wi24-cep-rule-shadow-1-c46a9d02 to wi24-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi24-cep-rule-shadow-1-c46a9d02
  - 无 blocking。P2 ×1 已采纳：N 标签勘误——排除集更正为「告警=N4、OTA=N2、导出=N3、数字孪生=N5（N1–N5）」（原 N4/N5 引用错位）。Nit ×1 已采纳：基线行自指措辞重写（实存 `async-and-concurrency.md`；worktree 无 `05-nop-platform/` 禁止引用）。评审实证锚点：CEP Pattern 头 CepRuleEvaluator.java:299-304、窗口 :272-273、SHADOW_LOCK_STRIPES=64 :51、ERR_DEV_SHADOW_VERSION_CONFLICT :71、GroovyChainScriptAction 实存、nop-stream imports :22-40。

## Verification

- pass moon-check 20261223-2257 exit=0 payload=789037bc1167a402dcfdd591e26e0413103ba90b62e99cecbbd6d13e81dba10c
- pass moon-test 20261223-2257 exit=0 payload=789037bc1167a402dcfdd591e26e0413103ba90b62e99cecbbd6d13e81dba10c
- pass age-docs 20261223-2257 exit=0 payload=789037bc1167a402dcfdd591e26e0413103ba90b62e99cecbbd6d13e81dba10c
- payload 789037bc1167a402dcfdd591e26e0413103ba90b62e99cecbbd6d13e81dba10c base=ee01bca1682161651a9485e5e4ec00ecfa12a77c paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md","docs/plans/porting-difficulties/2026-12-23-2250-wi24-cep-rule-shadow-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi24-cep-rule-shadow-1-e2f508a1 to wi24-auditor
- accepted #audit-20261223-wi24-cep-rule-shadow-1-e2f508a1 payload=789037bc1167a402dcfdd591e26e0413103ba90b62e99cecbbd6d13e81dba10c ownership=whole-files
  - 结论：八节结构合规；CEP 三模式 + 整数除法窗口纯函数子集（window_start/covering_windows/aggregate_window 对齐 WI23 分桶纪元；超子集装载期拒绝）+ 动作声明化（ActionMark 封闭枚举七值、SCRIPT 登记宿主例外）+ 影子纯变换 + 显式版本冲突（ErrVersionConflict 双版本 + WI13 INV-4/WI14 观察者注入）+ 有界队列批评估管线；[V] 独立复跑成立（scratch 四后端 7/7，与根隔离证明成立——根计数与 WI23 基线一致）；证据行级复核（CepRuleEvaluator :271-273/:292-304/:86/:89、DeviceShadowService :69-72/:51-60、IotDevErrors:48-50、RuleChainExecutor:444-455、_app.orm.xml:52-61 七值字典）；§6 双分支写死（cep_shadow WI 推荐、推迟 WI32 显式否决——交付面零重叠）；N 标签全文一致；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI24 tick（digest 归一化收敛）；nit（§5 moon 缓存状态措辞差异）不处置；既有 garbled 债务维持登记不动。

## Deferred But Adjudicated
