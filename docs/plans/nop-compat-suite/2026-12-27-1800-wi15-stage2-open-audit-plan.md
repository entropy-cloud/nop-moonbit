---
status: active
mission: nop-compat-suite
work-item: M4-WI15
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, age-docs, plan-check]
---

# 2026-12-27-1800-wi15-stage2-open-audit-plan 阶段二独立深度审核（M3 语料/适配/报告与 Nop oracle 保真）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M4-WI15；Owner: `docs/architecture/nop-compat-suite.md` §3–§7 + `docs/age-guides/audit-execution.md`；先例：WI7 阶段一开放审计（报告型 WI 流程）
> Related: WI9-14（被审对象）；WI16+（findings carrier 若为后续 WI）；审计者须与 wi5cs-auditor、wi7cs-auditor 互异

## Current Baseline

- suite v0.6.0（220 active case、digest c0ae83fe…）：五面语料（http/graphql/rpc/dsl/cli/config/storage）+ 全量清单（11177 items）+ 171 per-ORM case + H2 migrate case；recorder 驱动族 + 登录绑定/排除/config 组 boot/step bindings；MoonBit 矩阵驱动 adapter + report-cli + ci-report 夹具；待决记录：WI9/WI12 各遗留 P3 观察项（loadRecordMeta 静默 null、全文档指针 JS/MBT 分歧、record-meta 逐时刻 digest）、WI14 P3（nopDir 宿主绝对路径、日志计数措辞）。
- Nop 参考 worktree HEAD 持续漂移（外部并行）——审计以 record-meta jar/commit pin 与 inventory pin 为 oracle 身份锚。

## Goals

- **开放式深度审计报告**（落 `docs/audits/2026/`，冻结）：冷启动独立审计者（互异于既往审计者）检查——①覆盖外部面完整性（M3 五面 vs 声明支持面）与预期质量；②**内置 ORM/模型清单全量性**（171 物理文件口径 vs「每模型一 case」义务、82 重复 relPath 处理、引用闭包口径）与数据库 schema 对照充分性（H2 单方言 + 13 requires 口径是否合规）；③输入/期望可复用性（字节钉定、排除口径、时间/JWT 泄漏）；④比较器/断言语义（词面保留、excludePointers、FAIL 形态 oracle 化）；⑤record 溯源（三 pin、组 boot、录制 census）；⑥not-run/reason 口径（missing-capability/host-unavailable/requires 不冒充通过）；⑦内部类/方法泄漏检查；⑧既有 P3 观察项处置建议。verdict + findings（P0-P3 + carrier）。
- **回执记录**：roadmap `## Deep Audit Record` 记 dispatch/accepted 回执（audit-guide 语法）。
- 报告冻结 + 日志节 + 计划闭环；若无 P0/P1 即 accept（P2+ 全部显式 carrier 到后续 WI 或记录性豁免，不静默）。
- 门禁复跑（审计者独立重跑关键门禁：四门禁 + validate-suite + 自测 + ci-report；live verify 以 /tmp 基线报告 + 自测替代并声明）。

## Non-Goals

- findings 修复本身（carrier 到 WI16+，本 WI 只审不改——报告型 WI，代码面零改动）；新语料；CI remote。

## Task Route

- Type: `audit`（报告型：零代码改动，产出冻结报告 + 回执记录）
- Owner Docs: 无（audit guide + suite owner doc 为审计依据）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs && node --test nop-compat/tools/check-inventory.test.mjs && node --test nop-compat/tools/check-support-matrix.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `ci-report-fixture` | `bash nop-compat/tools/ci-report.sh`（+ `--self-test`） |
| `inventory-check` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json`（pin 漂移 → exit 3 属守卫正确行为，报告据实记录） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1800-wi15-stage2-open-audit-plan.md` |

## Phase 1 — 深度审计执行

Targets: `docs/audits/2026/2026-12-27-1800-wi15-stage2-deep-audit.md`, 本计划

- [x] 冷启动深度审计（①–⑧ 逐项）→ 报告落位冻结（verdict + findings + carrier + provenance）。
- [x] Proof: 报告含逐项证据与独立复跑结果。

Exit Criteria:

- [x] 报告冻结；findings 全部显式 carrier。

## Phase 2 — 回执 + 收口

Targets: `docs/roadmaps/nop-compat-suite-roadmap.md`（Deep Audit Record）, `docs/logs/2026/12-27.md`, 本计划

- [x] 回执记入 `## Deep Audit Record`（audit-guide 语法）；WI15 勾选；日志一节；计划回执。
- [x] Proof: 门禁复跑 exit 0（审计者 + coordinator 双侧）；`plan-check` exit 0。

Exit Criteria:

- [x] 回执在案；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi15cs-1-1 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
- pass moon-check-all exec-wi15cs-1-2 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
- pass moon-fmt exec-wi15cs-1-3 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
- pass moon-test-all exec-wi15cs-1-4 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
  - wasm 550 / js 513 / wasm-gc 507+4 / native 553+2
- pass validate-suite exec-wi15cs-1-5 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
  - 220/220 registry + `--digest` c0ae83fe778f… + 4 validator test 文件全绿
- pass recorder-selftest exec-wi15cs-1-6 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
  - 55/55
- pass ci-report-fixture exec-wi15cs-1-7 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
  - 220 not-run(missing-capability)；`--self-test` 亦 0
- fail inventory-check exec-wi15cs-1-8 exit=3
  - pin 漂移守卫正确行为：HEAD a45a6a9c != ec71fe49，绝不静默重算；再生属 WI16+ 载体动作（非本审计范围）
- pass age-docs exec-wi15cs-1-9 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
- pass plan-check exec-wi15cs-1-10 exit=0 payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf
- payload 797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf base=a0cecc78b9d4c25fb45394cbbe44da1067d717ed paths=["docs/audits/2026/2026-12-27-1800-wi15-stage2-deep-audit.md","docs/plans/nop-compat-suite/2026-12-27-1800-wi15-stage2-open-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md"]
  - receipt integrity PASS（not delivery-ready 属 Phase 2 未执行的正确中间态）

## Independence Record

- Plan author: lead · Plan review: wi15cs-plan-reviewer · Executor（审计者）: wi15cs-auditor（须异于 wi5cs-auditor/wi7cs-auditor）· Closure audit: wi15cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1800-wi15-stage2-open-audit-plan-1-5be17d4a to wi15cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1800-wi15-stage2-open-audit-plan-1-5be17d4a
  （零必需修正；3 条 P3 注记执行者酌情：①frontmatter verify 未含 ci-report-fixture——WI7 先例已接受同缺口，Verification 节按 prereq key 记 payload 行即可；②录制 census 抽查基准显式化为 WI14 record-meta pins（140 clean + 31 冻结 FAIL oracle）；③Draft Review 由本评审即内容，按惯例落共识行。评审者裁决要点：DB schema 对照的可审计充分口径=13 requires 诚实性+H2 投影逻辑与契约一致性+方言清单 vs 注册表覆盖（未越权宣称 live 复验）；结构/只审不改/accept 规则/身份互异/live 替代声明均与 WI7/WI14 先例一致。）

## Execution

- Executor: wi15cs-auditor
- 2026-12-27：wi15cs-auditor（冷启动，异于 wi5cs/wi7cs 及全部 WI9–WI14 执行/评审角色）完成 ①–⑧ 逐项深度审计 → 冻结报告 `docs/audits/2026/2026-12-27-1800-wi15-stage2-deep-audit.md`。**verdict: pass-with-findings**（P0/P1/P2 均为 0；P3 ×7 = 已知 5 条复核（WI8/WI9/WI12/WI14×2，处置建议见 F-1..F-5）+ 新 2 条（F-6 convert 错误面教义批内一致性、F-7「82」语义歧义注记），carrier 全显式（WI16+ ×4 / 记录性豁免 ×3））。独立重算全数吻合：orm 171 physical / 82 unique relPath / 89 重复副本，`-copyN` slug 覆盖 171/171（missing 0，extra=orm-diff-add-column 为 WI12 有意 fixture）；输入模型字节哈希 221/221 命中 inventory；141 clean + 31 FAIL-shape（errorCodes ×10/×19/×2/×1 分形）与断言逐一吻合，oracle=exitCode+errorCodes、errorMessage 排除成立；dialectRegistry 21 = nop-dao 18 + eql 测试 3，real-db ×13 requires+not-run(host-unavailable) 诚实；泄漏 grep（时间戳/JWT/宿主路径/内部类名）干净；loadRecordMeta 静默 null 与 H-4 源码复核在案。门禁独立复跑全绿（见 Verification：moon check ×2 / fmt / moon test --target all 四后端 / validate-suite+--digest c0ae83fe… / validator tests ×4 / recorder 55/55 / ci-report 全链+--self-test / age-docs 三检查 / receipt-format / plan-status --check）；inventory-check exit 3 为 Nop 外部 HEAD 漂移（a45a6a9c ≠ pin ec71fe49）触发守卫，属正确行为，据实记录。live verify 未重跑：以 `/tmp/nop-baseline-report.json`（pass=220/fail=0/not-run=0/error=0）+ recorder 自测 + ci-report 替代并已在报告 Provenance 声明。Nop worktree 只读纪律保持。无计划偏差；F-7 已按本节澄清「82」为唯一 relPath 数（语料口径：物理文件 171 逐个立 case）。

## Closure

- dispatch audit #audit-20261227-2026-12-27-1800-wi15-stage2-open-audit-plan-2-0307f550 to wi15cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1800-wi15-stage2-open-audit-plan-2-0307f550 verdict pass-with-findings（P0 0 / P1 0 / P2 0 / P3 7，carrier 全显式 WI16+ ×4 / 记录性豁免 ×3，无 P0/P1 即 accept 规则）；closure audit by wi15cs-closure-auditor（冷启动、异于 wi15cs-auditor/wi15cs-plan-reviewer）：报告 F-1..F-7 anchor/evidence/carrier 齐备、①–⑧ 覆盖 Goals；独立重算 orm 171/82/89 与泄漏 grep、F-6 实证吻合（报告「44 families」系笔误——清单实 45 族，非阻塞随 WI16+ 顺手）；轻量复跑 moon check / validate-suite+--digest c0ae83fe… / check-plan-receipt-format / age-docs 三检查全 exit 0（全量门禁由 wi15cs-auditor 已录 exits 为据）；inventory-check exit 3（pin 漂移守卫正确行为，`- fail` 行诚实在案）；live verify 以 /tmp 报告 pass=220 + 自测替代并声明。payload=797d7f022610769d89dbe5eee9f1821cc9cadf8d3e9550f3a5cb7fb5fc4a88cf base=a0cecc78b9d4c25fb45394cbbe44da1067d717ed paths=["docs/audits/2026/2026-12-27-1800-wi15-stage2-deep-audit.md","docs/plans/nop-compat-suite/2026-12-27-1800-wi15-stage2-open-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md"] ownership=whole-files；WI15 按 accept-then-tick 勾选，Phase 2 收口 + 日志一节由 coordinator 随本结论落地

（审计 provenance：深度审计 wi15cs-auditor、闭环审计 wi15cs-closure-auditor 均冷启动实跑，2026-12-27，branch main 未提交工作树；与 plan-reviewer 互异。）

## Deferred But Adjudicated

（findings 修复 → carrier 后续 WI；实机方言宿主 → requires 挂起；CI remote → ISS-0042）
