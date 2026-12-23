---
audit-rounds: 0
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
- [ ] WI7 No runtime reflection: IoC, bean model, annotations, xmeta → explicit traits/registries (Owner: `nop-platform/02-no-reflection.md`)
- [ ] WI8 Dynamic values and numeric precision: `Object`, `BigDecimal`, boxing → `Value` enum + numeric strategy (Owner: `nop-platform/03-value-and-numeric-model.md`)
- [ ] WI9 Concurrency, async and transactions: thread pools/locks → structured concurrency + host transactions (Owner: `nop-platform/04-concurrency-and-transactions.md`)
- [ ] WI10 Persistence boundary: JDBC/DAO/session → MoonBit kernel + host or `moondb` driver (Owner: `nop-platform/05-persistence-boundary.md`)
- [ ] WI11 Language frontend: ANTLR → moonyacc / handwritten RD; AST/VM design (Owner: `nop-platform/06-language-frontend.md`)
- [ ] WI12 Serialization, formats and resources: JSON/XML/YAML/Excel, VFS (Owner: `nop-platform/07-serialization-and-resources.md`)

### M3 — nop-chaos-flux 难点

- [ ] WI13 Kernel/UI split and wasm interop: MoonBit kernel + TS renderer boundary (Owner: `nop-chaos-flux/01-kernel-ui-split.md`)
- [ ] WI14 State model: zustand stores → pure MoonBit state transforms (Owner: `nop-chaos-flux/02-state-model.md`)
- [ ] WI15 TS type system → MoonBit: unions, optionals, structural typing, generics (Owner: `nop-chaos-flux/03-ts-types.md`)
- [ ] WI16 Expression/formula compiler port and differential testing (Owner: `nop-chaos-flux/04-expression-and-compiler.md`)
- [ ] WI17 Test migration: Vitest vectors → `moon test` golden (Owner: `nop-chaos-flux/05-test-migration.md`)

### M4 — nop-app-erp 难点

- [ ] WI18 Domain model, Delta customization and codegen mapping (Owner: `nop-app-erp/01-domain-model-and-delta.md`)
- [ ] WI19 Voucher, cost and inventory core algorithms (Owner: `nop-app-erp/02-voucher-cost-inventory.md`)
- [ ] WI20 State machine, approval and permissions (Owner: `nop-app-erp/03-state-machine-and-auth.md`)
- [ ] WI21 Data scale and performance (Owner: `nop-app-erp/04-data-scale-and-performance.md`)

### M5 — nop-app-iot 难点

- [ ] WI22 Protocol parsing: MQTT/Modbus/OPC-UA/CoAP (Owner: `nop-app-iot/01-protocol-parsing.md`)
- [ ] WI23 Time-series storage and query push-down (Owner: `nop-app-iot/02-time-series.md`)
- [ ] WI24 CEP, rule engine and device shadow (Owner: `nop-app-iot/03-cep-rule-shadow.md`)
- [ ] WI25 Multi-tenant, edge sync and throughput (Owner: `nop-app-iot/04-tenant-edge-throughput.md`)

### M6 — 原型验证

- [ ] WI26 Prototype: error model + `Value` + numeric strategy (`examples/prototypes/value_and_errors/`)
- [ ] WI27 Prototype: EQL subset (lexer/parser/SQL emit) (`examples/prototypes/eql_subset/`; deps: WI10)
- [ ] WI28 Prototype: AST → enum VM (`examples/prototypes/enum_vm/`; deps: WI11)
- [ ] WI29 Prototype: schema-aware delta merge (`examples/prototypes/delta_merge/`; deps: WI6)
- [ ] WI30 Prototype: business state machine + voucher balancing (`examples/prototypes/state_machine/`; deps: WI20)
- [ ] WI31 Prototype: MQTT packet codec (`examples/prototypes/mqtt_codec/`; deps: WI22)
- [ ] WI32 Prototype: time-series query model (`examples/prototypes/ts_query/`; deps: WI23)

### M7 — 收口

- [ ] WI33 Cross-reference and index consistency check (Owner: `07-porting-difficulties/index.md`)
- [ ] WI34 Independent deep audit of all difficulty docs and prototypes (Owner: `docs/audits/`; deps: WI26, WI27, WI28, WI29, WI30, WI31, WI32)
- [ ] WI35 Fix audit findings and record the completion summary (Owner: `docs/logs/`; deps: WI34)

## Framework / Platform Reuse

- **MoonBit toolchain**：`moon check --deny-warn`、`moon test --target all`、`moon ide`、`moon explain`。
- **已有指南**：`docs/guides/moonbit-dev-guide.md`（G1–G30）与 `docs/moonbit-guide/`（基础、平台、应用、移植对标）。
- **本地语料**：`~/ai/moonbit`（MoonBit 生态）、`~/app/nop-entropy`、`~/app/nop-app-erp`、`~/app/nop-app-iot`、`nop-chaos-flux`（当前会话的 workspace 之外用绝对路径）。
- **AGE 工作流**：roadmap/plan/audit/log 的格式与门禁。

## Current Baseline

- `docs/moonbit-guide/` 已有 49 个文件，覆盖 MoonBit 基础、解析器生态、Nop 平台全景、ERP/IoT 技术栈与 Java/TS 对标。
- 已有可运行骨架：`src/lib`、`cmd/main`、10 个 examples 包（含 C FFI、注册表依赖、解析器 walkthrough）。
- `docs/moonbit-guide/07-porting-difficulties/` 尚不存在；`examples/prototypes/` 尚不存在。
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

(empty)
