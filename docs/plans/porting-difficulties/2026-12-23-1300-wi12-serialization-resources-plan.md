---
status: active
mission: porting-difficulties
work-item: M2-WI12
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1300-wi12-serialization-resources-plan 序列化、格式与资源：JSON/XML/YAML/Excel、VFS

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M2-WI12（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D7）、`docs/plans/porting-difficulties/2026-12-23-1240-wi11-language-frontend-plan.md`（已交付先例）、`docs/moonbit-guide/02-language/strings-bytes-json-xml.md`

## Current Baseline

- WI6–WI11 已交付（HEAD `3c37e76`）：方案文档流水线稳定（八节结构、scratch 四后端验证、accept-then-tick、符号卫生）。
- 平台盘点 D7「serialization and resources」严重度=中（P1 级）：JSON/XML/YAML/Excel 多格式与 VFS 资源解析是 nop 配置体系（IoC bean XML、xmeta、xlsx 模板）的公共底座。
- `07-porting-difficulties/nop-platform/07-serialization-and-resources.md` 尚不存在。
- MoonBit 基线全绿；JSON/XML 能力参考 `docs/moonbit-guide/02-language/strings-bytes-json-xml.md`（worktree 实存）。
- 语料：`/Users/abc/app/nop-entropy`（只读；证据禁取 `_tmp/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) JSON：Jackson 语义（多态类型、`@JsonTypeInfo`、命名策略、宽松绑定）→ MoonBit Json 类型 + 定制编解码层；(b) XML：bean XML/xmeta 解析（namespace、属性/元素模型、`x:` 扩展）→ XML 事件流 + 声明式绑定（依 WI11 前端选型）；(c) YAML/Excel/其他格式：YAML 子集范围裁决（配置用 YAML 是否必需）、Excel 读写（OOXML 复杂度 vs 模板场景）、proto/其他格式的取舍表；(d) VFS：`IVirtualFileSystem`/resource 卸载与缓存契约（盘点已引 `IVirtualFileSystem.java`、`ResourceComponentManager`）→ MoonBit 资源句柄 + 分层 FS（内存/classpath/文件/远端）抽象。
- P0/P1 原型要求衔接：分级标准要求 P1 难点有原型或说明理由；M6 清单无序列化/VFS 原型 WI——本 WI 以 §5 scratch 样例（[V]）为最小可运行验证，§6 显式给出完整原型的归置（建议 roadmap 增补，或论证推迟理由，双分支写死）。
- 同步更新：`nop-platform/README.md`、`07-porting-difficulties/index.md`（WI12 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不实现生产级序列化库/完整 OOXML 解析器（仅推荐方案 + 最小样例）。
- 不创建 `examples/prototypes/` 目录。
- 不处理 M3+ 难点。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D7 行）、`docs/moonbit-guide/02-language/strings-bytes-json-xml.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/serialization-scratch/`（gitignore、独立包、不并入根 workspace）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 格式/VFS 面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的序列化或 VFS 调用点，如 `JsonHelper`/bean XML 解析入口或 `IVirtualFileSystem` 实现。）

- [x] Add: 取证：JSON 序列化入口（`JsonHelper`/ObjectMapper 配置、多态注解使用点）、XML 解析（bean XML/xmeta 的 parser 入口与 `x:` 命名空间处理）、YAML 使用面（是否有生产依赖或仅测试）、Excel 读写入口（`nop-format`/OOXML 相关模块，盘点 N2 已涉及）、VFS 实现（`IVirtualFileSystem` 实现类清单、mount/缓存逻辑）。引用前 `ls`/`grep` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（配置文件向后兼容、多态反序列化的类型安全、往返稳定性、VFS 路径语义与租户隔离（接盘点 N3 ThreadLocal 上下文结论））、§3 候选方案 ≥3 个含否决理由（JSON：derive 生成编解码 vs 手写映射表 vs 动态 Value 直转（接 WI8）；YAML：子集解析 vs 降级为 JSON-only；Excel：模板场景最小 OOXML vs 推迟；VFS：分层 trait vs 单实现 + 路径前缀；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（格式取舍表：每格式「MoonBit 承载方式 + 语义损失清单」）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的序列化/VFS 调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D7 一致；候选方案有否决理由；格式取舍表完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `07-serialization-and-resources.md`（§5、§6）, `_tmp/serialization-scratch/`, `nop-platform/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（`Value` ↔ JSON 编解码往返 + 一个内存 VFS（mount/resolve/read 语义）+ 内联测试）。在 `_tmp/serialization-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「JSON 往返 100 组 Value 样例恒等」「VFS 路径解析（含 `..`/租户前缀）有测试」），并显式处理 P0/P1 原型归置（双分支写死：建议 roadmap 增补原型 WI 或论证推迟理由）。
- [x] Fix: `nop-platform/README.md` WI12 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI12 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI12 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi12-executor

## Draft Review Record

- dispatch review #review-20261223-wi12-serialization-resources-1-c7d3e412 to wi12-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi12-serialization-resources-1-c7d3e412
  - 无 blocking。P2 备案（符号锚点）：语料 JSON 入口实际为 `JsonTool.java`/`XJsonHelper.java`/`JsonParser`（无 `ObjectMapper`/`JsonHelper`）；`@JsonTypeInfo` 3 处真实存在；YAML 为生产依赖（`lang/json/yaml/YamlParser.java`）；XML 入口 `XNodeParser`/`XRootNodeParser`；VFS 实现 `DefaultVirtualFileSystem`/`MultiLayerResourceStore`/`DeltaResourceStore`/`InMemoryResourceStore` 等——执行者按真实符号取证（plan 核验条款覆盖）。

## Verification

- pass moon-check 20261223-1300 exit=0 payload=ac682f6738170c4362a696679ee331b2cf3ac108190d8d7887e5eedeb431cbcd
- pass moon-test 20261223-1300 exit=0 payload=ac682f6738170c4362a696679ee331b2cf3ac108190d8d7887e5eedeb431cbcd
- pass age-docs 20261223-1300 exit=0 payload=ac682f6738170c4362a696679ee331b2cf3ac108190d8d7887e5eedeb431cbcd
- payload ac682f6738170c4362a696679ee331b2cf3ac108190d8d7887e5eedeb431cbcd base=3c37e76e6c579440eb87355f35adeab5edd30d63 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-23-1300-wi12-serialization-resources-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi12-serialization-resources-1-e5c819a6 to wi12-auditor
- accepted #audit-20261223-wi12-serialization-resources-1-e5c819a6 payload=ac682f6738170c4362a696679ee331b2cf3ac108190d8d7887e5eedeb431cbcd ownership=whole-files
  - 结论：八节结构合规；各子问题候选含否决理由与语义损失清单；[V] 独立复跑成立（scratch 四后端 10/10）；7 条证据路径行级引用复核（JsonTool:37、YamlParser:38、XNodeParser:67、DeltaResourceStore:37-38、ResourceTenantManager:70、IVirtualFileSystem:21、XJsonHelper:13）；符号卫生达标（JSON 锚定 JsonTool/XJsonHelper，ObjectMapper 零命中）；§6 P0/P1 双分支写死；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI12 tick（digest 归一化收敛）；既有 garbled Σ 债务维持登记不动。M2 平台难点 7/7 全部完成。

## Deferred But Adjudicated
