---
audit-rounds: 1
---

# Porting Difficulties Roadmap

> 目标：为把 **nop 平台**、**nop-chaos-flux**、**nop-app-erp**、**nop-app-iot** 移植到 MoonBit，逐个技术难点建立「调研 + 候选方案 + 推荐方案 + 可运行原型 + 验收标准」的文档集，保证方案实际可行、代码优雅、执行高效。
> 来源：用户 2026-12-23 目标；前置文档 `docs/moonbit-guide/`（49 个文件）；语料 `~/ai/moonbit`、`~/app/nop-*`。
> 文档根：`docs/moonbit-guide/07-porting-difficulties/`；原型根：`examples/prototypes/`。

## Work Item Status

### M1 — 骨架与难点清单

- [x] WI1 Create the difficulty-doc index and the per-difficulty template (Owner: `docs/moonbit-guide/07-porting-difficulties/index.md`)
- [x] WI2 Inventory nop-platform difficulties with evidence and severity (Owner: `07-porting-difficulties/nop-platform/`)
- [x] WI3 Inventory nop-chaos-flux difficulties (Owner: `07-porting-difficulties/nop-chaos-flux/`; deps: WI2)
- [x] WI4 Inventory nop-app-erp difficulties (Owner: `07-porting-difficulties/nop-app-erp/`; deps: WI2)
- [x] WI5 Inventory nop-app-iot difficulties (Owner: `07-porting-difficulties/nop-app-iot/`; deps: WI2)

### M2 — nop 平台难点

- [x] WI6 Error model: Java exceptions/ErrorCode → MoonBit checked errors (Owner: `nop-platform/01-error-model.md`)
- [x] WI7 No runtime reflection: IoC, bean model, annotations, xmeta → explicit traits/registries (Owner: `nop-platform/02-no-reflection.md`)
- [x] WI8 Dynamic values and numeric precision: `Object`, `BigDecimal`, boxing → `Value` enum + numeric strategy (Owner: `nop-platform/03-value-and-numeric-model.md`)
- [x] WI9 Concurrency, async and transactions: thread pools/locks → structured concurrency + host transactions (Owner: `nop-platform/04-concurrency-and-transactions.md`)
- [x] WI10 Persistence boundary: JDBC/DAO/session → MoonBit kernel + host or `moondb` driver (Owner: `nop-platform/05-persistence-boundary.md`)
- [x] WI11 Language frontend: ANTLR → moonyacc / handwritten RD; AST/VM design (Owner: `nop-platform/06-language-frontend.md`)
- [x] WI12 Serialization, formats and resources: JSON/XML/YAML/Excel, VFS (Owner: `nop-platform/07-serialization-and-resources.md`)

### M3 — nop-chaos-flux 难点

- [x] WI13 Kernel/UI split and wasm interop: MoonBit kernel + TS renderer boundary (Owner: `nop-chaos-flux/01-kernel-ui-split.md`)
- [x] WI14 State model: zustand stores → pure MoonBit state transforms (Owner: `nop-chaos-flux/02-state-model.md`)
- [x] WI15 TS type system → MoonBit: unions, optionals, structural typing, generics (Owner: `nop-chaos-flux/03-ts-types.md`)
- [x] WI16 Expression/formula compiler port and differential testing (Owner: `nop-chaos-flux/04-expression-and-compiler.md`)
- [x] WI17 Test migration: Vitest vectors → `moon test` golden (Owner: `nop-chaos-flux/05-test-migration.md`)

### M4 — nop-app-erp 难点

- [x] WI18 Domain model, Delta customization and codegen mapping (Owner: `nop-app-erp/01-domain-model-and-delta.md`)
- [x] WI19 Voucher, cost and inventory core algorithms (Owner: `nop-app-erp/02-voucher-cost-inventory.md`)
- [x] WI20 State machine, approval and permissions (Owner: `nop-app-erp/03-state-machine-and-auth.md`)
- [x] WI21 Data scale and performance (Owner: `nop-app-erp/04-data-scale-and-performance.md`)

### M5 — nop-app-iot 难点

- [x] WI22 Protocol parsing: MQTT/Modbus/OPC-UA/CoAP (Owner: `nop-app-iot/01-protocol-parsing.md`)
- [x] WI23 Time-series storage and query push-down (Owner: `nop-app-iot/02-time-series.md`)
- [x] WI24 CEP, rule engine and device shadow (Owner: `nop-app-iot/03-cep-rule-shadow.md`)
- [x] WI25 Multi-tenant, edge sync and throughput (Owner: `nop-app-iot/04-tenant-edge-throughput.md`)

### M6 — 原型验证

- [x] WI26 Prototype: error model + `Value` + numeric strategy (`examples/prototypes/value_and_errors/`)
- [x] WI27 Prototype: EQL subset (lexer/parser/SQL emit) (`examples/prototypes/eql_subset/`; deps: WI10)
- [x] WI28 Prototype: AST → enum VM (`examples/prototypes/enum_vm/`; deps: WI11)
- [x] WI29 Prototype: schema-aware delta merge (`examples/prototypes/delta_merge/`; deps: WI6)
- [x] WI30 Prototype: business state machine + voucher balancing (`examples/prototypes/state_machine/`; deps: WI20)
- [x] WI31 Prototype: MQTT packet codec (`examples/prototypes/mqtt_codec/`; deps: WI22)
- [x] WI32 Prototype: time-series query model (`examples/prototypes/ts_query/`; deps: WI23)

### M7 — 收口

- [x] WI33 Cross-reference and index consistency check (Owner: `07-porting-difficulties/index.md`)
- [x] WI34 Independent deep audit of all difficulty docs and prototypes (Owner: `docs/audits/`; deps: WI26, WI27, WI28, WI29, WI30, WI31, WI32)
- [x] WI35 Fix audit findings and record the completion summary (Owner: `docs/logs/`; deps: WI34)

### M8 — 反射元数据规范与代码生成

- [x] WI36 Write and independently review the reflection-metadata spec + codegen design: declarative opt-in registration files, `after:`-chained delta overlay, granularity gates, one-spec-four-artifacts (BeanOps / meta table / expression-engine bindings / IoC registry) (Owner: `docs/architecture/reflection-metadata-codegen.md`; Deliverable: `docs/audits/` review record; deps: WI7, WI11)
- [x] WI37 Prototype: reflect_gen generator (spec validation + delta merge + `.mbti` alignment) and generated bindings consumed by the expression engine, plus `&BeanOps` dispatch perf validation (`examples/prototypes/bean_registry/`; deps: WI36, WI28)。值谱系先决：enum_vm（WI28）原型仅在 nop-first-batch WI14 按 module map §4 收敛到 `nop-core` `Value` 后才是 nop-xlang 来源；WI37 不预设该裁决，WI14 落地前 WI37 不开工。
- [x] WI38 Closure audit of the prototype delivery (Deliverable: `docs/audits/`; deps: WI37)

### M9 — 注释元数据提取标准（doc-tag model + declaration-AST extractor）

- [x] WI39 Write and independently review the comment-metadata extraction design: declaration-AST extractor, `@tag` block-tag syntax with `ns:tag` namespacing, TagCodec registry for custom extensions, diagnostics model, and the `@reflect` → `reflect/*.yaml` materialization path (Owner: `docs/architecture/comment-metadata-extraction.md`; Deliverable: `docs/audits/` review record; deps: WI11, WI36)
- [x] WI40 Prototype: doc lexer + declaration parser + tag/`#custom.*` attribute parser + builtin codecs in MoonBit (`src/doc_lexer/`, `src/doc_ast/`, `src/doc_meta/`, CLI in `cmd/main`; fixtures in `examples/prototypes/doc_meta/`; deps: WI39)
- [x] WI41 Integration: feature inventory report and `@reflect` materialization consumed by reflect_gen (deps: WI37, WI40)
- [x] WI42 Closure audit of the prototype and integration delivery (Deliverable: `docs/audits/`; deps: WI41)

## Framework / Platform Reuse

- **MoonBit toolchain**：`moon check --deny-warn`、`moon test --target all`、`moon ide`、`moon explain`。
- **已有指南**：`docs/architecture/moonbit-dev-guide.md`（G1–G30）与 `docs/moonbit-guide/`（基础、平台、应用、移植对标）。
- **本地语料**：`~/ai/moonbit`（MoonBit 生态）、`~/app/nop-entropy`、`~/app/nop-app-erp`、`~/app/nop-app-iot`、`nop-chaos-flux`（当前会话的 workspace 之外用绝对路径）。
- **AGE 工作流**：roadmap/plan/audit/log 的格式与门禁。

## Current Baseline

- `docs/moonbit-guide/` 已有 49 个文件，覆盖 MoonBit 基础、解析器生态、Nop 平台全景、ERP/IoT 技术栈与 Java/TS 对标。
- 已有可运行骨架：`src/lib`、`cmd/main`、10 个 examples 包（含 C FFI、注册表依赖、解析器 walkthrough）。
- `docs/moonbit-guide/07-porting-difficulties/` 与 `examples/prototypes/` 已按 M1–M6 交付（见上文 Work Item Status）。
- 工具链 `moon 0.1.20261207` / `moonc v1.0.0-rc2`；`moon test --target all` 当前全绿。

## Difficulty Doc Template

每个难点文档固定结构（复制到新文档）：

```md
# <难点标题>

> 源项目：<nop / flux / erp / iot> · 影响面：<模块> · 证据：<路径>
> 状态：调研 / 方案 / 原型已验证

## 1. 问题
## 2. 约束与不变量
## 3. 候选方案（含否决理由）
## 4. 推荐方案（可行性 / 优雅 / 效率）
## 5. MoonBit 代码（可编译则标 [V]）
## 6. 验证计划与验收标准
## 7. 风险与未决点
## 8. 证据
```

## 分级标准

- **P0**：不做就无法移植任何核心模块（错误模型、值模型、反射替代）。
- **P1**：影响一个大模块的可移植性（EQL、状态机、协议解析）。
- **P2**：影响性能/体验/边缘场景。
- 每个 P0/P1 难点必须有一个可运行原型或明确说明为什么无法原型化。

## Cross-Cutting

- 文档中文书写，代码/API 保持英文。
- 每条结论有证据等级 `[V]/[S]/[U]`。
- 原型必须 `moon check --deny-warn` + `moon test` 通过，并且方案要优雅高效，不是一次性 demo。
- 一个难点只写一篇文档；同一事实不在多处复制。

## Deep Audit Record

- dispatch audit #audit-20261226-2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan-1-c7e21a90 to wi41-closure-auditor
- accepted #audit-20261226-2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan-1-c7e21a90 findings=items: 0 blocking（偏差 ①–⑤ 全 accepted；drift 主运行提交前 exit 1 = INV-R3 已提交面语义，随本 WI 提交转绿）
  > Provenance: docs/audits/2026/2026-12-26-2330-wi42-docmeta-integration-closure-audit.md（wi41-closure-auditor 冷启动：集成链字节幂等两轮复验、首 delta 位/INV-R4 单通道/INV-F6/A-7 golden 逐点核验；门禁 wasm 480/480、js 460/460、wasm-gc 454+4、native 483+2）。WI41/WI42 按 accept-then-tick 于本记录落盘后勾选——M9 doc-meta 链（WI39 设计→WI40 提取器→WI41 集成→WI42 闭环审计）完整闭环。

- dispatch audit #audit-20261226-2026-12-26-2210-wi37-reflect-gen-prototype-plan-1-e98e2456 to wi37-closure-auditor
- accepted #audit-20261226-2026-12-26-2210-wi37-reflect-gen-prototype-plan-1-e98e2456 findings=items: P2 2（均已带 carrier 裁决：P2-1 moon-test-bean 覆盖面注记失实已由 coordinator 修正 key 并重跑 34/34 ×4；P2-2 depth 降级投影缺位 → WI38 后续原型轮）
  > Provenance: docs/audits/2026/2026-12-26-2240-wi38-reflect-gen-closure-audit.md（wi37-closure-auditor 冷启动：A-1..A-9 逐条实跑、INV-R3/R4/R5/R7 保真、四类产物/依赖方向/INV-F6 次序、R-2 量化 bench；门禁 wasm 475/475、js 455/455、wasm-gc 449+4、native 478+2）。WI37/WI38 按 accept-then-tick 于本记录落盘后勾选。

- dispatch audit #audit-20261223-wi34-deep-audit-1-0d7c42b9 to wi34-deep-auditor
  > Provenance: 回执按 docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md 重建；原评审由 wi34-deep-auditor 独立完成（dispatch 行为历史重建，非当时实写）。
- rejected #audit-20261223-wi34-deep-audit-1-0d7c42b9 findings=items: major 3 + minor 6（无 blocking）；修复归 WI35，已收口
  > Provenance: docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md（wi34-deep-auditor 冷启动）结论「需修复后接受」——major M-1 index 状态过期、M-2 原型逐包验证口径不成立（单 moon.mod 全模块运行）、M-3 ts_query SqlValue 绑定值面缩水未登记；minor 6 项；blocking 0。修复归 WI35（移交清单见审计文档）。
- dispatch audit #audit-2026-12-26-wi36-reflect-spec-1-de809ce7 to reflect-spec-reviewer
  > Provenance: 回执按 docs/audits/2026/2026-12-26-reflection-metadata-design-review.md 重建；原评审由 reflect-spec-reviewer 独立完成（dispatch 行为历史重建，非当时实写）。
- accepted #audit-2026-12-26-wi36-reflect-spec-1-de809ce7 findings=none: 反射元数据规范设计评审 Round 2 accepted，WI36 按 accept-then-tick 勾选；后续追加裁决（2026-12-26）把登记面收敛为 pub-only，其余评审结论不受影响
  > Provenance: docs/audits/2026/2026-12-26-reflection-metadata-design-review.md「## 裁决」原文「accepted。WI36 按 accept-then-tick 于本记录落盘后勾选；残留 0。WI37（原型）以本文档为设计输入。」；同文档「## 追加裁决（2026-12-26，用户决定）」原文「登记面收敛为 **pub-only**：撤销 round 1 F-1 引入的双通道校验（priv 走同包 `.mbt` 声明级解析），priv 成员一律不可登记」。
- dispatch audit #audit-2026-12-26-wi39-comment-meta-1-f2ab5d85 to docmeta-reviewer
  > Provenance: 回执按 docs/audits/2026-12-26-comment-metadata-design-review.md 重建；原评审由 docmeta-reviewer 独立完成（dispatch 行为历史重建，非当时实写）。
- accepted #audit-2026-12-26-wi39-comment-meta-1-f2ab5d85 findings=none: 注释元数据提取标准设计评审 accepted（round 2 收尾清单全部清零后收口），WI39 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026-12-26-comment-metadata-design-review.md「## 裁决」原文「accepted（round 2 收尾清单全部清零后，按评审人「其余可直接进 WI40」结论收口）。WI39 按 accept-then-tick 于本记录落盘后勾选。」
