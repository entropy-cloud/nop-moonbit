---
status: active
mission: porting-difficulties
work-item: M3-WI17
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1400-wi17-test-migration-plan 测试迁移：Vitest 向量 → moon test golden

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M3-WI17（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`（D5）、`docs/plans/porting-difficulties/2026-12-23-1340-wi16-expression-compiler-plan.md`（已交付：差分方法三类偏差裁决为本 WI 的直接输入）、`docs/moonbit-guide/03-engineering/testing.md`

## Current Baseline

- WI13–WI16 已交付（HEAD `9a29a84`）：WI16 交付的差分方法（静态向量抽取 + 表驱动双向比对 + 数值/字符串/错误三类偏差裁决）是本 WI 的直接输入。
- flux 盘点 D5「测试迁移」严重度=中：语料 982 个 `*.test.ts`、16 个 flux-formula 测试文件、259 flux-specs e2e、Vitest 布局（blackbox/whitebox 对应关系见 `docs/moonbit-guide/03-engineering/testing.md`）。
- `07-porting-difficulties/nop-chaos-flux/05-test-migration.md` 尚不存在（README WI17 行占位）。
- MoonBit 基线全绿；测试能力参考 worktree 实存 `docs/moonbit-guide/03-engineering/testing.md`（黑盒 `_test.mbt`/白盒 `_wbtest.mbt`/快照/文档测试）。
- flux 源码语料：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读；证据禁取 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/`）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/05-test-migration.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 测试面盘点：Vitest 测试的组织（`*.test.ts` 分布、inline test 块、describe/it 层次、mock/fixture 使用）、259 个 flux-specs e2e 的性质（浏览器驱动，MoonBit 侧不可承载）→ 迁移范围裁决表；(b) 向量迁移：Vitest 用例 → moon test golden 的映射规则（inline `test` 块、断言转换（expect/matchers → 断言函数）、golden/snapshot 语义对应）+ 三类偏差裁决（承袭 WI16：数值表示/字符串语义/错误分类）的落点；(c) 分层迁移策略：单测（可迁）→ golden（值向量）→ e2e（不可迁，保留 TS 侧作为 oracle）的三层策略与优先级；(d) oracle 策略：迁移期与迁移后如何防止双向漂移（TS 侧 golden 刷新规则 + MoonBit 侧对账清单，衔接 WI16 差分方法与 WI15 对账清单）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无测试迁移原型 WI——本 WI 以 §5 scratch 样例（[V]，抽样 Vitest 用例转 moon test golden 的最小可运行样例）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补，或论证推迟至 WI16 formula_differential 合流）。
- 同步更新：`nop-chaos-flux/README.md`（WI17 行实链 + 状态）、`07-porting-difficulties/index.md`（WI17 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不迁移全部 982 个测试文件（建立规则 + 抽样转换样例）。
- 不迁移 e2e/浏览器测试（裁决为 TS 侧保留）。
- 不修改 flux 仓库任何文件。
- 不处理 M4+ 难点。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`（D5 行）、`docs/moonbit-guide/03-engineering/testing.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/test-migration-scratch/`（gitignore、独立包、不并入根 workspace）。
- flux 语料只读取证；MoonBit 侧验证不依赖 flux 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 测试面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/05-test-migration.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的 Vitest 用例或断言调用点，如某 formula 测试文件的 expect 链。）

- [x] Add: 取证：`*.test.ts` 分布统计（按包）、Vitest 特性使用面（describe/it、expect matchers 种类、vi.mock/fixture/snapshot 使用点）、16 个 formula 测试文件的向量组织（承接 WI16 差分向量格式）、259 flux-specs e2e 的运行机制（浏览器依赖证据）、testing.md 的黑盒/白盒/快照/文档测试能力对照。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（含三类偏差裁决落点（承袭 WI16）；golden 可再生性：golden 刷新必须走显式命令而非静默更新；oracle 单向性：TS 侧为真值源，MoonBit 对账不反向修改 TS）、§3 候选方案 ≥3 个含否决理由（按 (a)–(d) 展开：全量迁移 vs 分层裁决 vs 仅 golden 值迁移；断言库：手写 assert 函数集 vs 依赖 mooncakes 断言包；golden 格式：内联 vs 独立文件；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含迁移裁决表：测试类别 → 去向（moon test golden / TS 侧保留 / 放弃）+ 断言映射表（每 Vitest matcher → MoonBit 断言函数））。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的用例/断言调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D5 一致；候选方案有否决理由；迁移裁决表 + 断言映射表完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `05-test-migration.md`（§5、§6）, `_tmp/test-migration-scratch/`, `nop-chaos-flux/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（抽样 Vitest 用例（如 formula 测试的 2–3 条真实向量）转 moon test golden 的黑盒测试 + 断言函数小集（eq/not_eq/throws 三件）+ 三类偏差标注示例 + 内联测试）。在 `_tmp/test-migration-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「断言映射表逐行有 scratch 对应」「三类偏差每类有标注示例」），并显式处理原型归置（双分支写死：建议 roadmap 增补测试迁移原型 WI 或论证推迟至 WI16 formula_differential 合流）。
- [x] Fix: `nop-chaos-flux/README.md` WI17 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI17 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI17 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi17-executor

## Draft Review Record

- dispatch review #review-20261223-wi17-test-migration-1-4f6a2d81 to wi17-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi17-test-migration-1-4f6a2d81
  - 无 blocking。P2 ×2 已采纳：继承计数须重数校准（今日实数 packages/ 下 980、flux-formula 18 个测试文件——与 D5 的 982/16 存在漂移，须重数并注明差异或更新盘点行）；快照盘点若为零则映射表行写「无存量 Vitest 快照用例，golden 语义仅对应 WI16 向量格式」，不得虚构映射。Nit ×2 已采纳：抽样向量优先取 WI16 差分向量覆盖的 compile/evaluate 文件以保持连续性；scratch 的 [V] 验证运行位置（scratch 目录内跑 + 根目录复跑）显式写明。

## Verification

- pass moon-check 20261223-1642 exit=0 payload=d70c4b3f4bc418e829dbaf81a23e3aad43dd78a874c7f7b8a41a8aeee0840f13
- pass moon-test 20261223-1642 exit=0 payload=d70c4b3f4bc418e829dbaf81a23e3aad43dd78a874c7f7b8a41a8aeee0840f13
- pass age-docs 20261223-1642 exit=0 payload=d70c4b3f4bc418e829dbaf81a23e3aad43dd78a874c7f7b8a41a8aeee0840f13
- payload d70c4b3f4bc418e829dbaf81a23e3aad43dd78a874c7f7b8a41a8aeee0840f13 base=9a29a844a00999b34a00122f7c2e4623f65a4c30 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/05-test-migration.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md","docs/plans/porting-difficulties/2026-12-23-1400-wi17-test-migration-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi17-test-migration-1-a7c3d5e1 to wi17-auditor
- accepted #audit-20261223-wi17-test-migration-1-a7c3d5e1 payload=d70c4b3f4bc418e829dbaf81a23e3aad43dd78a874c7f7b8a41a8aeee0840f13 ownership=whole-files
  - 结论：八节结构合规；迁移裁决表 8 行去向唯一 + 断言映射表（含 matcher 频次）+ 三层策略 + oracle 单向规则齐备；[V] 独立复跑成立（scratch 四后端 12/12，双运行位置已声明）；计数校准复现（packages 982/全仓 1087、flux-formula 18=16+2、e2e 259、快照 0）；证据行级引用复核（lexer.test.ts:8/:35、template-exec.test.ts:62-97、formula-compiler.test.ts:70-72、evaluator-characterisation.test.ts:55、launcher.ts:77/:136）；§6 双分支裁决写死；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI17 tick（digest 归一化收敛）；nit（既有 garbled Σ 债务）维持登记不动。M3 nop-chaos-flux 难点 5/5 全部完成。

## Deferred But Adjudicated
