---
status: active
mission: porting-difficulties
work-item: M2-WI10
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1220-wi10-persistence-boundary-plan 持久化边界：JDBC/DAO/session → MoonBit kernel + host 驱动

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M2-WI10（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D5）、`docs/plans/porting-difficulties/2026-12-23-1150-wi9-concurrency-tx-plan.md`（已交付，事务语义表直接衔接）

## Current Baseline

- WI6–WI9 已交付（HEAD `a8096c2`）：方案文档流水线稳定（八节结构、scratch 验证、accept-then-tick、符号卫生纪律）。
- 平台盘点 D5「persistence」严重度=高（P0 级）：JDBC/DAO/session 是 ORM 与 EQL 的运行地基；WI9 交付的事务语义表（传播 × host 能力）是本 WI 的直接输入。
- `07-porting-difficulties/nop-platform/05-persistence-boundary.md` 尚不存在。
- MoonBit 基线全绿；FFI/host 能力参考 `docs/moonbit-guide/03-engineering/ffi-and-backends.md`（本 worktree 实际存在）。
- 语料：`/Users/abc/app/nop-entropy`（只读；证据禁取 `_tmp/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) JDBC 面：Connection/Statement/ResultSet/元数据 → host 驱动适配接口（按后端：native 走 C FFI 到 libpq/sqlite、js 走宿主 driver、wasm-gc 走 host import）与能力矩阵；(b) 连接池/会话（`IOrmSession`/`IDao` 生命周期、缓存一致性）→ 显式 session 对象 + kernel 管理的脏跟踪边界；(c) SQL 方言与参数绑定：方言差异（分页/类型映射/转义）→ 方言表 + 绑定值经 WI8 `Value` 表示；(d) 与 WI9 事务语义表的对接点（session × transaction 生命周期耦合）。
- P0 原型要求衔接：roadmap 分级标准要求 P0 难点必须有可运行原型或说明理由；**WI27 EQL subset 原型依赖本 WI**（roadmap deps 明示）——本 WI §6 必须给出 WI27 可执行的前置验收项；§5 scratch 样例为最小可运行验证（[V]，用内存 mock driver 验证 session/脏跟踪骨架，不接真数据库）。
- 同步更新：`nop-platform/README.md`、`07-porting-difficulties/index.md`（WI10 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不实现生产级 ORM/连接池（仅推荐方案 + mock 驱动样例）。
- 不创建 `examples/prototypes/` 目录（WI27）。
- 不实现 EQL 解析（WI11/WI27 范围）。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。
- 不处理 WI11+ 难点。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D5 行）、`docs/moonbit-guide/03-engineering/ffi-and-backends.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/persistence-scratch/`（gitignore、独立包、不并入根 workspace）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all`（如 host 差异导致某后端 unsupported，如实登记并引用 guide 依据） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 持久化面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的 JDBC/session 调用点，如 `IOrmSession` 实现的 attach/detach 或 ResultSet 读取处。）

- [x] Add: 取证：JDBC 直接使用点（`getConnection`/`PreparedStatement`/`ResultSet`，区别于经 ORM 的使用）、`IOrmSession`/`OrmSessionImpl` 生命周期（attach/detach/flush/脏跟踪）、连接池（如 druid/hikari 引用或 `DataSource` 封装）、SQL 方言处理（分页 dialect、类型映射）、`IDao` 层接口面。引用前 `ls`/`grep` 核验；禁取副本目录；未核实符号不得写入文档（WI7 符号教训）。
- [x] Add: 写 §1 问题、§2 约束与不变量（会话内脏跟踪一致性、事务内 session 绑定（接 WI9 语义表）、SQL 注入面（参数化不可退化为拼接）、各后端驱动能力差异表）、§3 候选方案 ≥3 个含否决理由（如：全 FFI 直连 JDBC C 层 / host driver import 每后端 / 纯 kernel 内存模型 + 同步落库边界 / 嵌入式 SQLite 统一底座；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含后端 × 驱动策略矩阵）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的 JDBC/session 调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D5 一致；候选方案有否决理由；后端 × 驱动矩阵完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `05-persistence-boundary.md`（§5、§6）, `_tmp/persistence-scratch/`, `nop-platform/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（`Driver` trait + 内存 mock driver + `Session` 脏跟踪骨架（attach/modify/flush 生成参数化 SQL 描述）+ `withTx` 对接 WI9 骨架 + 内联测试）。在 `_tmp/persistence-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注并引 guide 依据。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「flush 生成参数化 SQL 描述而非拼接字符串有测试」「脏对象集合在 flush 后清空」「事务回滚后 session 状态恢复」），并给出 **WI27 EQL subset 的前置验收项**（P0 规则满足路径：本 WI 的 Driver/Session 契约即 WI27 落库层的输入契约）。
- [x] Fix: `nop-platform/README.md` WI10 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI10 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI10 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi10-executor

## Draft Review Record

- dispatch review #review-20261223-wi10-persistence-boundary-1-5a19c6e3 to wi10-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi10-persistence-boundary-1-5a19c6e3
  - 无 blocking。P2 ×1 处置：语料无字面 `IDao.java`——DAO API 实际为 `IDaoProvider`/`IDaoComponent`/`IDaoEntity`（provider 模式），取证与文档须用真实接口名。Nit ×2 已采纳：§3 候选清单须显式列出 roadmap 提及的 `moondb` 驱动（或写明否决理由）；`_tmp/wi5-regen/` 副本树确认「禁取 _tmp/」条款是承重的。

## Verification

- pass moon-check 20261223-1227 exit=0 payload=f63a34935b3b867e23a1dc259290fbc1a1f6fcf4821912daddc561d304ffb52b
- pass moon-test 20261223-1227 exit=0 payload=f63a34935b3b867e23a1dc259290fbc1a1f6fcf4821912daddc561d304ffb52b
- pass age-docs 20261223-1227 exit=0 payload=f63a34935b3b867e23a1dc259290fbc1a1f6fcf4821912daddc561d304ffb52b
- payload f63a34935b3b867e23a1dc259290fbc1a1f6fcf4821912daddc561d304ffb52b base=a8096c28a67d5fa251c289db4be78034938eef67 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-23-1220-wi10-persistence-boundary-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi10-persistence-boundary-1-8c2d47b1 to wi10-auditor
- accepted #audit-20261223-wi10-persistence-boundary-1-8c2d47b1 payload=f63a34935b3b867e23a1dc259290fbc1a1f6fcf4821912daddc561d304ffb52b ownership=whole-files
  - 结论：八节结构合规；5 候选含显式 `moondb` [U] 否决；[V] 独立复跑成立（scratch 四后端 9/9 全绿，无 unsupported）；§6 A-1–A-11 + W-1–W-4 WI27 前置验收项齐备；证据路径与行级引用逐条复核（JdbcTemplateImpl、OrmSessionImpl flush 裁定、IOrmSession、IDaoProvider、IDialect/DialectImpl）；符号卫生达标（真实 DAO 接口名、无 IDao.java）；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI10 tick（digest 归一化收敛）；nit（§8 一条路径省略 jdbc/ 段，上下文可解析）不处置。

## Deferred But Adjudicated
