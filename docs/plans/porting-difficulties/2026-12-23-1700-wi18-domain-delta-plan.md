---
status: active
mission: porting-difficulties
work-item: M4-WI18
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1700-wi18-domain-delta-plan ERP 域模型、Delta 定制与 codegen 映射

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M4-WI18（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`（D1，高severity，已盘点）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/`（WI7 no-reflection / WI10 persistence 方案可复用）、`docs/plans/porting-difficulties/2026-12-23-1330-wi15-ts-types-plan.md`（类型映射先例）

## Current Baseline

- M2、M3 已收口（WI6–WI17，HEAD `d4e14ca`）：方案文档流水线稳定；平台层 WI7（反射替代）与 WI10（持久化边界）方案可直接复用。
- ERP 盘点 D1「域模型 + Delta 定制 + codegen 三层模型栈」严重度=高：已知锚点（`/Users/abc/app/nop-app-erp`）：`module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/_ErpFinVoucher.xbiz`（`x:gen-extends`/`x:post-extends` 依赖 biz-gen.xlib 运行期模型求值）、`_ErpSalOrder.xmeta`（approveStatus）、`_delta/default/`（erp/+nop/ 覆盖层）、xbiz/xmeta 各 736 组。
- `07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md` 尚不存在（README WI18 行占位）。
- MoonBit 基线全绿；源码生成参考 worktree 实存 `docs/moonbit-guide/03-engineering/packages-and-build.md`。
- ERP 源码语料：`/Users/abc/app/nop-app-erp`（只读；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、构建副本 `target/classes/_vfs/`；模型原件在各 module 的 `src/main/resources/_vfs/`）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 域模型承载：xmeta/xbiz 模型（字段/关系/校验/CRUD 标准行为）→ MoonBit 数据驱动模型表 + 显式 struct 双轨设计（模型即数据 vs 编译期生成 struct 的取舍，接 WI7 registry 方案）；(b) Delta 定制：`_delta` 覆盖层语义（merge 规则、优先级）→ MoonBit 侧等价机制（模型表 layering + 显式覆盖声明，参照语料 delta-merge 算法）；(c) codegen 映射：`x:gen-extends`/`x:post-extends` 的 biz-gen 运行期求值 → MoonBit 编译期生成 vs 运行期裁剪的两路线裁决（生成策略是盘点关键发现，须最先裁决）；(d) 迁移策略：736 组模型的分批迁移规则（按模块/按稳定性）与对账方法。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无 ERP 域模型原型 WI——本 WI 以 §5 scratch 样例（[V]，单模型（凭证头）的模型表 + delta 覆盖 + 生成 struct 的最小可运行样例）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补，或论证推迟理由）。
- 同步更新：`nop-app-erp/README.md`（WI18 行实链 + 状态）、`07-porting-difficulties/index.md`（WI18 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不迁移全部 736 组模型（规则 + 单模型端到端样例）。
- 不实现生产级 ORM/会话（持久化属 WI10 已有方案，本 WI 只做模型层）。
- 不处理 WI19+ 难点。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`（D1 行）、`docs/moonbit-guide/03-engineering/packages-and-build.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/domain-delta-scratch/`（gitignore、独立包、不并入根 workspace）。
- ERP 语料只读取证；MoonBit 侧验证不依赖 ERP 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 三层模型栈取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的 gen-extends/delta 覆盖调用点，如 `_ErpFinVoucher.xbiz` 的 `x:gen-extends` 行或 `_delta` 内覆盖文件的合并键。）

- [x] Add: 取证：xmeta/xbiz 模型要素（字段/关系/校验/UI 绑定的节点类型）、`x:gen-extends`/`x:post-extends` 求值链（biz-gen.xlib 的注入内容：标准 CRUD/查询/校验从哪来）、`_delta/default/` 覆盖样例（merge 规则：整文件替换 vs 节点级合并）、codegen 触发方式（编译期 maven 插件 vs 运行期）、单模型端到端样例（凭证头 ErpFinVoucher：xmeta → xbiz → delta 覆盖 → 生成产物）。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录（含 `target/classes/_vfs/`）；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（含生成策略裁决为第一决策；定制不被升级冲掉（delta 语义保真）；模型即数据（运行期可反射模型表的等价物，接 WI7 显式 registry）；736 组可分批）、§3 候选方案 ≥3 个含否决理由（按 (a)–(c) 展开：全编译期生成 struct vs 数据驱动模型表 + 解释 vs 双轨混合；delta：编译期合并 vs 运行期 layering；codegen：MoonBit 宏生成 vs 外部生成器产 .mbt；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含迁移分批规则与对账方法定稿）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的 gen-extends/delta 调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D1 一致；候选方案有否决理由；生成策略裁决 + 分批规则完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `01-domain-model-and-delta.md`（§5、§6）, `_tmp/domain-delta-scratch/`, `nop-app-erp/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（凭证头单模型：模型表（字段/关系声明式数据）+ delta 覆盖合并函数 + 生成 struct（手工展开 biz-gen 注入的标准行为骨架）+ 内联测试：覆盖前后字段/行为差异）。在 `_tmp/domain-delta-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「delta 合并函数对样例覆盖产生预期模型表」「生成 struct 字段与模型表对账」），并显式处理原型归置（双分支写死：建议 roadmap 增补 domain_delta 原型 WI 或论证推迟理由）。
- [x] Fix: `nop-app-erp/README.md` WI18 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI18 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI18 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi18-executor

## Draft Review Record

- dispatch review #review-20261223-wi18-domain-delta-1-7c95e0f4 to wi18-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi18-domain-delta-1-7c95e0f4
  - 无 blocking。P2 ×2 已采纳：biz-gen.xlib 干净原件在 ERP 语料外——允许的补充外部语料路径写死为 `/Users/abc/app/nop-entropy-r8base/nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/biz-gen.xlib`（`nop-entropy` 本身几乎只剩 `_dump/_tmp`，不可用）；单模型端到端链纳入 `ErpFinVoucher.xbiz` 的 `x:extends="_ErpFinVoucher.xbiz"` 薄覆盖（与 `_delta` 是两种覆盖机制，(b) 裁决覆盖两者）。Nit ×1 已采纳：delta merge 以实存形态为准——`_delta/default/` 4 文件均为整文件级 `x:extends="super"` 继承 + 节点重写，非节点级 patch，不得虚构节点级 patch 样例（照抄 WI17「快照为零」教训措辞）。

## Verification

- pass moon-check 20261223-1657 exit=0 payload=4da46c8c1f654587420bfcbe43b32f0f3ba592cb5f41fbe94bd98da3efc8a74e
- pass moon-test 20261223-1657 exit=0 payload=4da46c8c1f654587420bfcbe43b32f0f3ba592cb5f41fbe94bd98da3efc8a74e
- pass age-docs 20261223-1657 exit=0 payload=4da46c8c1f654587420bfcbe43b32f0f3ba592cb5f41fbe94bd98da3efc8a74e
- payload 4da46c8c1f654587420bfcbe43b32f0f3ba592cb5f41fbe94bd98da3efc8a74e base=d4e14ca7cebfe3c9c79ce6b30f2acc1e2ed1d782 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md","docs/plans/porting-difficulties/2026-12-23-1700-wi18-domain-delta-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi18-domain-delta-1-2c4f9a17 to wi18-auditor
- accepted #audit-20261223-wi18-domain-delta-1-2c4f9a17 payload=4da46c8c1f654587420bfcbe43b32f0f3ba592cb5f41fbe94bd98da3efc8a74e ownership=whole-files
  - 结论：八节结构合规；编译期生成第一裁决落位（§2 INV-2/§3.3）；delta 按实存形态建模（整文件 x:extends="super" + 节点重写，无虚构节点级 patch）；[V] 独立复跑成立（scratch 四后端 7/7：FieldOverride/merge_delta/voucher_base_table/VoucherHeader 对应）；双语料证据行级复核（_ErpFinVoucher.xbiz:4-11、biz-gen.xlib:118+ 8 标准动作、flux-control.xlib:9/:25、ErpFinVoucher.xmeta:2、ErpFinCodeGen.java:21+pom.xml:40、736 计数重推导）；批次迁移与三向对账定稿；§6 双分支裁决写死；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI18 tick（digest 归一化收敛）。

## Deferred But Adjudicated
