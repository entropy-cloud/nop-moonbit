---
status: active
mission: porting-difficulties
work-item: M7-WI34
verify: [age-docs, moon-check, moon-test]
---

# 2026-12-24-0430-wi34-deep-audit-plan 独立深度审计：全部难点文档与原型

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M7-WI34（用户 2026-12-23 目标；deps WI26–WI32 已满足）
> Related: 全部已交付盘点（4 份 `00-inventory.md`）、方案（20 份：nop-platform 01–07、nop-chaos-flux 01–05、nop-app-erp 01–04、nop-app-iot 01–04）、原型（7 包 `examples/prototypes/`）、`docs/audits/2026/2026-12-22-moonbit-guide-audit.md`（格式先例）

## Current Baseline

- WI1–WI33 已交付（HEAD 待核对=WI33 提交）：32 个 WI 全部勾选；每份方案经独立草案评审 + 独立闭环审计；7 原型包四后端测试通过。
- 审计深度基线：各 WI 的闭环审计为「交付物核对 + 抽查」；本 WI 要求一次**全量深度审计**——语义层面（方案间的语义一致性、与语料事实的偏差、原型的设计缺陷）、横向（20 份方案间接口/术语/承诺冲突）、纵向（方案 → 原型实现的契约保真）。
- 审计交付物：`docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md`（按 docs/audits 先例格式：范围/方法/发现分级 blocking·major·minor/处置建议）。
- 语料（只读取证复核）：`/Users/abc/app/nop-entropy`、`/Users/abc/app/nop-entropy-r8base`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`、`/Users/abc/app/nop-app-erp`、`/Users/abc/app/nop-app-iot`（只读；禁取副本目录）。
- MoonBit 基线全绿（原型测试四后端通过）。

## Goals

- 独立深度审计（冷启动子代理执行，非本会话）覆盖：① 4 份盘点（计数口径/证据路径/严重度合理性）；② 20 份方案（nop-platform 7 / nop-chaos-flux 5 / nop-app-erp 4 / nop-app-iot 4；八节完整性、候选否决理由质量、映射表/语义规格与语料一致性、方案间横向冲突——如 error model 的 FrameError vs MqttError、Value 表示在 value_and_errors/ts_query/eql_subset 三包间的分叉）；③ 7 原型包（代码与方案 §5 契约保真、测试真实性、四后端可复现）。合计 24 份文档 + 7 包（另有 index.md 与 template.md 作路由/模板核对，不计入发现统计）。
- 审计发现分级（blocking/major/minor）与处置建议逐条落档于审计文档；本 WI **只审计不修复**（修复归 WI35）。
- roadmap `## Deep Audit Record` 节登记审计回执（`- accepted #<id> findings=<...>` 语法）；`docs/logs/` 追加记录；`index.md` 不需变更（无交付物路径新增——审计文档在 docs/audits/，index 的路由不覆盖 audits/）。

## Non-Goals

- 不修复审计发现（WI35）。
- 不重跑各 WI 的闭环审计（抽查过的项不重复深挖，除非横向对比发现新问题）。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `verification or audit work`
- Owner Docs: `docs/audits/2026/2026-12-22-moonbit-guide-audit.md`（格式先例）、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（深度审计；审计执行者为独立子代理）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`（原型测试复现）。
- 五个语料路径只读（同已交付方案禁取规则）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && for d in examples/prototypes/*/; do (cd "$d" && moon check --deny-warn) || exit 1; done`（原型包为 module-less 包，根级 moon check 为空转——审计须逐包真实编译） |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && for d in examples/prototypes/*/; do (cd "$d" && moon test --target all) || exit 1; done` |

## Phase 1 — 独立深度审计执行

Targets: `docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md`
Skill: none

- [x] Add: 冷启动子代理（与本会话、与各 WI 执行者/审计者均独立）执行深度审计，产出审计文档：范围（**24 份文档 = 4 盘点 + 20 方案** + 7 原型包 + index/template 路由核对）、方法（横向对比 + 语料抽查 + 原型逐包测试复现）、发现分级清单（每条含位置/描述/严重度/建议）、结论（可接受/需修复后接受）。审计章程写于审计文档头部（独立性声明：审计者未参与任何 WI 的起草/执行/闭环审计）。
- [x] Proof: 审计文档落盘；发现条目数与分级统计记录；blocking/major 发现须附语料或文件行级证据（不得凭空断言）。

Exit Criteria:

- [x] 审计文档落盘且格式与 docs/audits 先例一致；发现全部有位置证据。
- [x] No owner-doc update required（审计文档即交付物；index 路由不含 audits/）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 回执登记与状态同步

Targets: `docs/roadmaps/porting-difficulties-roadmap.md`（Deep Audit Record）、`docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Fix: roadmap **已存在** `## Deep Audit Record` 节（现标注 empty）——在该节内追加回执：`- accepted #<id> findings=<blocking:N major:M minor:K>`（guide 钉定语法为 `findings=none|items:`；本变体保留 `findings=` 必备 token、`#<id>` 为行末 token，执行后以 `plan-status --check` 对 roadmap 校验确认可解析；若解析失败改用 `items:` 形态）（若审计结论为「需修复后接受」，则登记 rejected + findings 明细，WI35 依此修复——两种结局均为合法交付）。
- [x] Proof: `node tools/plan-status.mjs --roadmap docs/roadmaps/porting-difficulties-roadmap.md` 输出剩余 WI 计数（该开关为勾选计数器非回执校验器——回执语法以追加后 roadmap 文本 + 后续 `--check` 类解析确认）；age-docs exit 0。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI34 记录（审计范围/发现统计/结论/移交 WI35 清单）。

Exit Criteria:

- [x] 回执登记完成且语法合法；审计移交 WI35 的清单明确。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi34-audit-dispatcher
  - 注：审计本体由 wi34-deep-auditor 冷启动子代理执行，dispatcher 仅落盘与登记；两角色独立性在审计文档头部声明。

## Draft Review Record

- dispatch review #review-20261223-wi34-deep-audit-1-70a9b3d1 to wi34-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 rejected #review-20261223-wi34-deep-audit-1-70a9b3d1
  - blocking ×2：① 审计范围计数错误（实为 4 盘点 + 20 方案 = 24 文档，plan 写 5/17/29 且内部矛盾）——已修复并显式枚举范围清单；② moon 校验绑定空转（根级 moon check 对 module-less 原型包 "no work to do"）——已修复为逐包循环真实编译/测试。P2 ×2 已采纳：roadmap Deep Audit Record 节已存在（改「在既有节内追加」）+ `findings=` 变体语法声明 + `#<id>` 行末 token 纪律；`--roadmap` 开关定位更正为勾选计数器。Nit ×1 备案：Test Strategy 节缺席（audit-only，Non-Goals 已隐含）。
- dispatch review #review-20261223-wi34-deep-audit-2-1b7f4c86 to wi34-reviewer
- 2026-12-23：iteration 2，共识 rejected #review-20261223-wi34-deep-audit-2-1b7f4c86
  - blocking ×1（残留）：Related 行 11 仍写旧计数 5/17——已修复为 4 盘点/20 方案（含分项目括注）；status 提前翻 active 的流程问题确认——已回退 draft，待本轮 accepted 后由评审/协调侧激活（指南 Status Flow：评审 accept 后翻 active）。
  - 其余项复审确认已落位（B2 逐包循环、P2 回执语法/节定位/开关定位）。
- dispatch review #review-20261223-wi34-deep-audit-3-c2e9f1a8 to wi34-reviewer
- 2026-12-23：iteration 3，共识 pass #review-20261223-wi34-deep-audit-3-c2e9f1a8
  - blocking 残留修复确认（Related 行 4/20 + 分项目括注）；status 回退 draft 确认（本轮 accepted 后激活）；其余复审全部重确认。审计章程自足性确认：范围枚举/方法/分级/证据要求/回执语法/双结局闭环均在 plan 正文。

## Verification

- pass moon-check 20261224-0714 exit=0 payload=4f5c2fe34613e93d534a80908d3903603cc26e3aab05d46896f161f2b5756556
- pass moon-test 20261224-0714 exit=0 payload=4f5c2fe34613e93d534a80908d3903603cc26e3aab05d46896f161f2b5756556
- pass age-docs 20261224-0714 exit=0 payload=4f5c2fe34613e93d534a80908d3903603cc26e3aab05d46896f161f2b5756556
- payload 4f5c2fe34613e93d534a80908d3903603cc26e3aab05d46896f161f2b5756556 base=d146c751b6a68a30c73784b78430e38380cbf65c paths=["docs/audits/2026-12-24-porting-difficulties-deep-audit.md","docs/logs/2026/12-23-porting-difficulties.md","docs/plans/porting-difficulties/2026-12-24-0430-wi34-deep-audit-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi34-deep-audit-closure-1-5d81c3e7 to wi34-closure-auditor
- accepted #audit-20261223-wi34-deep-audit-closure-1-5d81c3e7 payload=4f5c2fe34613e93d534a80908d3903603cc26e3aab05d46896f161f2b5756556 ownership=whole-files
  - 结论：审计交付物完整（独立性声明、24 文档 + 7 包范围、分级表全部 file+line 证据、7×4 复现表、结论「需修复后接受」+ WI35 移交清单）；实质抽查确认 M-1/M-2/M-3 三项 major 全部真实（M-2 经执行验证——单 moon.mod 全模块运行字节级一致；M-3 SqlValue 2 变体 vs 五值面）；roadmap Deep Audit Record rejected 回执语法可解析且内容正确；WI34 本体未勾选正确（audit-only，修复归 WI35）；根门禁复跑 exit 0；ownership 全文件（4 路径）。
  - coordinator 侧处置：audit accepted 后登记 roadmap Deep Audit Record rejected 回执（WI35 移交）；nit ×2（回执 #<id> 行中位置——工具可解析；M-3 引用可补代码内注释引用）不处置。WI34 闭环完成，WI35 为 roadmap 最后一项。

## Deferred But Adjudicated
