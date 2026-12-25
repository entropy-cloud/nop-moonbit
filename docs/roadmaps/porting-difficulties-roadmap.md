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

## Framework / Platform Reuse

- **MoonBit toolchain**：`moon check --deny-warn`、`moon test --target all`、`moon ide`、`moon explain`。
- **已有指南**：`docs/architecture/moonbit-dev-guide.md`（G1–G30）与 `docs/moonbit-guide/`（基础、平台、应用、移植对标）。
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

- rejected #audit-20261223-wi34-deep-audit-1-0d7c42b9 findings=major:3 minor:6: 独立深度审计（wi34-deep-auditor 冷启动）结论「需修复后接受」——major M-1 index 状态过期、M-2 原型逐包验证口径不成立（单 moon.mod 全模块运行）、M-3 ts_query SqlValue 绑定值面缩水未登记；minor 6 项；blocking 0。修复归 WI35（移交清单见审计文档）。

## 完成总结（2026-12-24，WI35 验收中——总结段按勾选前口径落笔，WI35 勾选后由 coordinator 校准）

本 roadmap 覆盖 4 个项目（nop-platform、nop-chaos-flux、nop-app-erp、nop-app-iot）× 35 个 WI（M1–M7），已产出：4 份盘点（`07-porting-difficulties/*/00-inventory.md`）+ 20 份方案（nop-platform 01–07、nop-chaos-flux 01–05、nop-app-erp 01–04、nop-app-iot 01–04）+ 7 个可运行原型包（`examples/prototypes/`，78 内联测试 × 四后端全通过）+ WI33 交叉引用一致性检查（修复 3 + 登记 5 项口径漂移）+ WI34 独立深度审计（24 文档 + 7 原型包；blocking 0 / major 3 / minor 6，移交清单见 [审计文档](../audits/2026-12-24-porting-difficulties-deep-audit.md)）。审计轮次摘要：各 WI 草案评审 1–2 轮 + 闭环独立审计（round 1 直接 accepted 为主，WI7/WI28/WI29/WI32 经 rejected 后修复复审）；audit-rounds frontmatter 更新归 coordinator。WI35 修复审计发现后 35/35 收口。遗留事项指针（Deferred 清单）：错误码生成器（WI26 挂起，reopen trigger 生产化批量错误码需求）、真连对拍（WI23 A-7 真实 PostgreSQL/TDengine 环境 exit-0 对拍，reopen trigger 环境接入）、Value 双谱系收敛（value_and_errors 主谱系 vs enum_vm JS 投影隔离实例，终态裁决推迟生产化，口径登记见 index §5）。
