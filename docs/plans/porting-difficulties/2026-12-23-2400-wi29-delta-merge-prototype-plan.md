---
status: active
mission: porting-difficulties
work-item: M6-WI29
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2400-wi29-delta-merge-prototype-plan 原型：schema-aware delta merge（examples/prototypes/delta_merge/）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M6-WI29（用户 2026-12-23 目标；deps WI6 已满足）
> Related: 已交付方案 `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md`（§6 验收标准：delta 合并函数对样例覆盖产生预期模型表、生成 struct 字段与模型表对账）、已交付原型 `examples/prototypes/value_and_errors/`（Value/错误模型复用）

## Current Baseline

- WI26–WI28 已交付（HEAD `d7852e5`）：三个原型包落盘；value_and_errors 的 Value/错误模型可复用。
- 输入契约（WI18 方案写死）：模型表 `ModelTable` 数据面（字段/关系声明式）+ `DeltaLayer` 显式覆盖 + `merge_delta` 纯函数（优先级 delta 层 > 薄覆盖 > 基线）；delta 实存形态 = 整文件 `x:extends="super"` 继承 + 节点重写（非节点级 patch，勿虚构）；凭证头样例（`_ErpFinVoucher.xbiz` gen-extends → `ErpFinVoucher.xbiz` 薄覆盖 → `_delta` 层叠）。
- `examples/prototypes/delta_merge/` 尚不存在。
- MoonBit 基线全绿；WI26 Deferred 登记「错误码自动生成器 reopen trigger=WI29 需要批量错误码时」——本原型为 delta merge，不消费批量错误码，该生成器维持挂起（在日志中显式裁定）。
- 语料证据（只读，锚点已交付方案 §8 可引）：`/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/`（`_ErpFinVoucher.xbiz` 与 `ErpFinVoucher.xbiz` 薄覆盖）；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`。

## Goals

- 交付 `examples/prototypes/delta_merge/` 原型库包：schema-aware delta merge 端到端——(1) 基线模型表（凭证头字段集，从语料 xbiz 语义取样）；(2) `DeltaLayer`（整模型覆盖声明 + 字段级重写条目，对齐实存形态）；(3) `merge_delta(base, layers) -> Result[ModelTable, MergeError]` 纯函数（优先级：delta 层 > 薄覆盖 > 基线；未知字段拒绝；重复层冲突报错）；(4) 合并后模型表与「生成 struct」字段对账断言（对齐 WI18 验收第二条款）。
- 包内测试满足 WI18 §6 验收的可执行化（Phase 2 逐条列出）。
- 四后端全通过无 unsupported（纯同步逻辑）。
- 同步更新：`07-porting-difficulties/index.md`（原型索引节登记 + WI29 行「验收中」措辞）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条（含 WI26 错误码生成器挂起裁定的显式记录）。

## Non-Goals

- 不实现 XML/xlz 解析（模型表以 MoonBit 数据字面量声明，解析器归后续）。
- 不迁移全部 736 组模型（凭证头单模型样例）。
- 不实现节点级 patch（实存形态为整文件继承 + 重写，勿虚构）。
- 不处理 WI30+ 难点。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `implementation-only change`（原型代码）
- Owner Docs: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md`（§6）、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（原型实现）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`。
- 包布局随 `examples/prototypes/` 先例；Value/错误模型可经同模块 import 复用 value_and_errors。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 原型包实现（模型表/DeltaLayer/merge_delta/对账）

Targets: `examples/prototypes/delta_merge/`
Skill: none

- [x] Add: 创建包 `examples/prototypes/delta_merge/`（moon.pkg + 模型表 + DeltaLayer + merge_delta + 对账 + 内联测试）：`ModelTable{entity, fields: Map[String, FieldDef], actions: Set[String]}`（FieldDef 含 type/required/默认）；`DeltaLayer{priority, extends_super: Bool, field_rewrites: Map[String, FieldDef], action_rewrites: Map[String, ActionDef]}`；`merge_delta` 纯函数（层序应用、未知字段/动作拒绝、同字段跨层冲突以高优先级胜出并登记）；凭证头基线模型表字段集**从 xmeta 取样**（字段声明在 `module-finance/erp-fin-meta/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/_ErpFinVoucher.xmeta` 的 `<prop>` 节点——xbiz 为 gen-extends 外壳无字段声明，勿从 xbiz 取字段）；字段命名采用语料实际驼峰名（voucherType/orgId/totalDebit 等，Decision：不沿用 owner §5 草稿蛇形近似名，理由=对账基准必须是语料真值）；`DeltaLayer` 采 field_rewrites/action_rewrites 两映射（对 owner `FieldOverride{Add,Rewrite,Remove}` 的偏离：本原型不建 Remove/Add 新字段能力，理由=实存 delta 形态为继承+重写无删字段，登记为 Decision 许可偏离，owner §7 R-2）。merge 前后断言基线不可变（A-6 合并纯度）。
- [x] Proof: 根 `moon check --deny-warn` exit 0；包编译通过。

Exit Criteria:

- [x] 原型包落盘且通过根级 moon check。
- [x] No owner-doc update required（索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 契约验收测试与状态同步

Targets: `examples/prototypes/delta_merge/`（测试补全）, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: 补全契约验收测试（WI18 §6 验收可执行化，逐条对应）：① delta 合并——对凭证头样例覆盖（薄覆盖字段改写 + delta 层重写同字段）产生预期模型表（优先级三层层序断言）；② 对账——合并后模型表字段集与「生成 struct」（手写展开 biz-gen 注入标准行为的 struct 字段清单）逐字段对账；③ 拒绝路径——未知字段/未知动作拒绝并报错可区分；④ 幂等——同一 layer 重复应用结果不变（等值幂等）；⑤ 语料对齐——基线字段集与语料 **xmeta** 取样一致（抽查 ≥3 字段名与类型，源=`erp-fin-meta/.../_ErpFinVoucher.xmeta` `<prop>` 节点）；⑥ **A-5/INV-6 标志语义**——强制验证标志与受控写入拒绝（ReadOnlyField 类重写被拒）正反例；⑦ **A-6 合并纯度**——merge_delta 调用前后基线模型表逐字段相等断言。内联测试覆盖全部条款。
- [x] Proof: `moon test --target all` 四后端全通过无 unsupported；测试计数与清单条目数对照记录。
- [x] Fix: `07-porting-difficulties/index.md`：原型索引节登记 `examples/prototypes/delta_merge/`（路径/WI29 映射到 `01-domain-model-and-delta.md`/「验收中」措辞）；WI29 行状态同步（「验收中」，不声称 roadmap tick）。
- [x] Proof: 全部 verify 命令 exit 0；引用无悬空。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI29 记录（模型表规模、测试数、四后端结果、WI26 生成器挂起裁定显式记录）。

Exit Criteria:

- [x] 契约验收清单全部条目有对应测试且通过；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi29-executor

## Draft Review Record

- dispatch review #review-20261223-wi29-delta-merge-prototype-1-5b6c2e90 to wi29-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 rejected #review-20261223-wi29-delta-merge-prototype-1-5b6c2e90
  - blocking ×1：字段抽样证据路径错误——xbiz 为 gen-extends 外壳无字段声明（13 行空 actions），字段在 `erp-fin-meta/.../_ErpFinVoucher.xmeta` 的 17 个 `<prop>` 节点——已修复：Phase 1/测试 ⑤ 重定向到 xmeta 路径。
  - P2 ×2 已采纳：字段命名 Decision（语料驼峰真值 vs owner §5 草稿蛇形近似——采语料真值，理由=对账基准必须是语料真值）；A-5/INV-6 标志语义 + A-6 合并纯度补入清单 ⑥⑦；DeltaLayer 偏离 owner FieldOverride{Add,Rewrite,Remove} 的 Decision 登记（实存形态无删字段，owner §7 R-2 许可）。Nit ×2 采纳：生成器挂起裁定移入 Deferred 节；跨包 import 若零命中如实记录。
- dispatch review #review-20261223-wi29-delta-merge-prototype-2-e3f00d71 to wi29-reviewer
- 2026-12-23：iteration 2，共识 pass #review-20261223-wi29-delta-merge-prototype-2-e3f00d71
  - blocking 修复经复审确认（字段抽样重定向 xmeta、命名 Decision、A-5/A-6 补入、DeltaLayer 偏离登记）；清单现在端到端映射 owner §6（A-3→①、A-4→②、拒绝→③、幂等→④、语料对齐→⑤、A-5→⑥、A-6→⑦）。Nit：本 dispatch 行历史上带尾注曾致 malformed（已改续行），沿用指南教训。

## Verification

- pass moon-check 20261224-0013 exit=0 payload=5d9d0ba41f206e65f724acd4ea7fe773cf95ebf2b748418fa6168d024d1cb73a
- pass moon-test 20261224-0013 exit=0 payload=5d9d0ba41f206e65f724acd4ea7fe773cf95ebf2b748418fa6168d024d1cb73a
- pass age-docs 20261224-0013 exit=0 payload=5d9d0ba41f206e65f724acd4ea7fe773cf95ebf2b748418fa6168d024d1cb73a
- payload 5d9d0ba41f206e65f724acd4ea7fe773cf95ebf2b748418fa6168d024d1cb73a base=d7852e5f6f11caa45f32dafed893cd66a5cbac09 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/plans/porting-difficulties/2026-12-23-2400-wi29-delta-merge-prototype-plan.md","docs/roadmaps/porting-difficulties-roadmap.md","examples/prototypes/delta_merge/contract.mbt","examples/prototypes/delta_merge/delta.mbt","examples/prototypes/delta_merge/model.mbt","examples/prototypes/delta_merge/moon.pkg"]

## Closure

- dispatch audit #audit-20261223-wi29-delta-merge-prototype-1-3da45cbb to wi29-auditor
- accepted #audit-20261223-wi29-delta-merge-prototype-1-3da45cbb payload=5d9d0ba41f206e65f724acd4ea7fe773cf95ebf2b748418fa6168d024d1cb73a ownership=whole-files
  - 结论：八节计划全项落地；原型包 examples/prototypes/delta_merge/ 落盘（model.mbt 141 行 + delta.mbt 165 行 + contract.mbt 260 行）；8 测试四后端独立复跑全通过（85/84+1/87/84+2 = WI28 基线 +8，unsupported 既有）；清单 ①–⑦ 逐项覆盖（三层优先合并+冲突登记、18 字段 struct 对账、未知字段/动作可区分拒绝、幂等、xmeta 抽查 6 字段+8 动作、A-5 required+ControlledWrite 拒绝、A-6 基线纯度）；基线 18 驼峰字段与语料 xmeta 32 prop 逐项核对（含 reversalOfVoucherId 关系 FK 正确排除）；审计 round 1 rejected（字段抽样路径 xbiz→xmeta）→ 修复 → iteration 2 草案复审 pass；索引原型节登记 + WI29 行「验收中」；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI29 tick（digest 归一化收敛）；nit ×2（测试 ⑤ 缩进不一致、moon.pkg 0 字节先例）不处置；Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（流程稳定）。

## Deferred But Adjudicated

- 错误码自动生成器裁定（承 WI26 Deferred）：本原型不消费批量错误码，生成器维持挂起；reopen trigger 顺延至后续需要批量错误码的原型（如 WI30 状态机原型或生产化阶段）。
