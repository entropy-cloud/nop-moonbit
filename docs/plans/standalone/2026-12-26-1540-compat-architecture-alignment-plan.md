---
status: active
mission: standalone
work-item: local:audit-fix-05
verify: [age-docs, plan-check]
---

# 2026-12-26-1540 compat-architecture-alignment-plan 兼容架构文档对齐（ISS-0007/0008/0009/0021/0022/0023）

> Source: docs/issues/ISS-0007-compat-suite-first-batch-no-deps.md、docs/issues/ISS-0008-dual-scheduler-no-carrier.md、docs/issues/ISS-0009-orm-decision-conflict.md、docs/issues/ISS-0021-yaml-compat-gap.md、docs/issues/ISS-0022-compat-suite-local-inconsistencies.md、docs/issues/ISS-0023-cli-argv-offset-across-backends.md；docs/analysis/2026-12-26-1400-docs-design-deep-audit.md §2（PB8、PB6 行）、§4.3（A-03/A-05/A-06/A-07/A-08/A-09）、§6 第 4+6 条、§9。
> Related: docs/issues/ISS-0006（反射规范 R-3 的 YAML 结论由其计划承载，本计划只登记 PB8 事实与语料统计，不改写 R-3）；ISS-0040（"Delta" 三义 P3 项明确不在本计划范围）。

## Current Baseline

- ISS-0007：`docs/architecture/nop-compatibility-and-parity-testing.md` §5.2 要求声明兼容面的交付先向 `nop-compat` 套件补 active case，"不能以无 case 视为通过"；`docs/roadmaps/nop-first-batch-roadmap.md` Cross-Cutting 末条已引用套件验收口径，但 24 个 WI 无一含"向套件贡献 case"的义务子句或 deps；`docs/roadmaps/nop-compat-suite-roadmap.md` WI13 的 deps 只有 `WI9, WI10, WI11, WI12`，不依赖任何 first-batch module 交付。
- ISS-0008：`docs/moonbit-guide/08-web-frameworks/11-closeout.md` §2/§4 裁决 moonback（core/async）与 postgres.mbt（standalone async）同进程互斥，给出三条重开条件；`docs/moonbit-guide/08-web-frameworks/05-recommended-architecture.md` §5.1/§7.3 把需 db 的 HTTP 绑定 deferred；`docs/analysis/2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md` 称之为服务端整栈前置闸门；六条 nop roadmap 无任一 WI 承载该结构性风险。
- ISS-0009：`docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md` §4.2 第 1 条裁决"需要全功能 ORM 时采用 moonorm/moongql-orm，不是自研"；`docs/architecture/nop-moonbit-module-map.md` §6.3 规划自研 `nop-dao`/`nop-orm-model`；两处无取代链注记。
- ISS-0021：PB8 实测（`examples/audit_probes/scripts/pb8_yaml_library.sh`）`moonbit-community/yaml@0.0.10` 不处理 `<<:` 合并键（落成普通键 `"<<"`）、`yes`/`on` 按 YAML 1.2 解析为字符串；`docs/architecture/nop-compatibility-scope.md` §4.4 第 1 条要求 YAML 嵌套键展开一致。上游语料 `~/app/nop-entropy`（symlink → `nop-entropy-wt/nop-entropy-master`）本机可访问，合并键与 1.1 布尔用量尚未统计。
- ISS-0022：`nop-compat/recorder/nop/README.md` L11 写 "WI18 迁移前"（顺延后应为 WI19）；`docs/architecture/nop-compat-suite.md` §2.2 `nop-compat-suite` 资源清单（`suite.json`、`schema/`、`drivers/`、`cases/`、`templates/`）漏列 §3.1 目录树与 WI14 定为门槛的 `inventories/`，磁盘 `nop-compat/suite/` 也无该目录；`docs/moonbit-guide/07-porting-difficulties/index.md` 自称 "35 个 WI，M1–M7"，live roadmap 已到 WI42/M9（并发会话新增 WI39–WI42）；`docs/architecture/nop-moonbit-module-map.md` §6.7 表已列 `nop-code`，脚注仍写 "另行立项"；`docs/roadmaps/nop-kernel-runtime-roadmap.md` WI9 把 `nop-security`（module map §6.2 核心运行时）归入 "数据/序列化 module"；`docs/architecture/reflection-metadata-codegen.md` 引用的 INV-F6 定义在 `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md`，无出处链接；`nop-record-netty`（module map §6.7）不含 Netty 代码，命名与 `docs/architecture/nop-moonbit-naming-and-packaging.md` §3.2 "名字表达领域/能力，不表达实现细节" 相抵。
- ISS-0023：PB6 实测 js 后端 `@env.args()` 用户参数从下标 2 开始（前两项为 node 与脚本路径），wasm/wasm-gc/native 从下标 1 开始；`docs/architecture/reflection-metadata-codegen.md` §5 与 `docs/architecture/nop-compatibility-scope.md` §2（"明确声明的外部 CLI/进程契约" 条目）均未登记。
- 六条 issue 均为 `status: open`，等人工 triage；本计划是其 fixing plan。

## Goals

- first-batch 与 compat-suite 两条 roadmap 的依赖义务互相落地（ISS-0007）。
- dual-scheduler 互斥获得显式 carrier（roadmap WI）并登记套件 `http` surface 的运行时故事（ISS-0008）。
- moonorm 裁决与 module map 自研规划之间的取代链补齐（ISS-0009）。
- YAML 合并键/1.1 布尔兼容差异在 nop-config WI22 开工前拿到语料用量证据并登记 PB8 事实（ISS-0021）。
- ISS-0022 所列 8 处局部不一致逐项单行修订（含从 live roadmap 重数 WI 计数）。
- 跨后端 argv 偏移在反射规范 §5 与兼容范围 §2 登记（ISS-0023）。
- 六条 issue 逐条翻 `exited`（`docs/age-guides/issue-writing.md`）。

## Non-Goals

- 不改写 `docs/architecture/reflection-metadata-codegen.md` §4 的生成形状与 R-1/S4/R-3 裁决（ISS-0006 的计划承载；本计划只在其 §5 追加 argv 偏移事实）。
- 不删除 `pub using` 相关条款、不修 G26/quickcheck 等指南示例（ISS-0010/0011/0012/0026）。
- 不裁决 "Delta" 一词的三种含义（ISS-0040，P3，明确排除）。
- 不做任何代码行为变更：argv 归一化只允许加注释/说明文字，不改 `cmd/main`、`src/` 任何 `.mbt`。
- 不动 `src/doc_lexer/`、`src/doc_ast/`、`docs/plans/porting-difficulties/2026-12-26-1430-*`。
- 不做 git commit/push；nop-compat/ 与 roadmaps 多为 untracked/in-flight，一律读 live 内容、绝不回退他人改动。

## Task Route

- Type: `architecture change`（文档契约与 roadmap 载体对齐，无代码行为）
- Owner Docs: `docs/architecture/nop-compatibility-and-parity-testing.md`（§5 验收门）、`docs/architecture/nop-compat-suite.md`（§2/§3 套件结构）、`docs/architecture/nop-compatibility-scope.md`（§2 CLI、§4.1 服务端边界、§4.4 配置）、`docs/architecture/nop-moonbit-module-map.md`（§6.2/§6.3/§6.7）、`docs/architecture/reflection-metadata-codegen.md`（§5 管线）、`docs/architecture/nop-moonbit-naming-and-packaging.md`（§3.2 命名）
- Skill Selection Basis: `Skill: nop-git`（只读 git 状态、跨文档一致性核对，不 commit）；文档格式与回执走本计划 verify 键，无额外技能。
- 验证键绑定（frontmatter `verify`）：
  - `age-docs` = `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`
  - `plan-check` = `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md`

## Infrastructure And Config Prereqs

- 上游只读语料：`~/app/nop-entropy`（已确认本机可访问；只读，不改其任何文件）。
- 无端口/密钥/外部服务依赖；无数据迁移。
- 受限写面：本计划不修改任何 `src/`、`examples/` 源码；`tools/` 只读执行。

## Phase 1 — Roadmap 依赖义务与 dual-scheduler carrier（ISS-0007 + ISS-0008）

Targets: `docs/roadmaps/nop-first-batch-roadmap.md`、`docs/roadmaps/nop-compat-suite-roadmap.md`、`docs/roadmaps/nop-data-service-roadmap.md`、`docs/architecture/nop-compatibility-scope.md`
Skill: `nop-git`

- [x] Fix（ISS-0007）在 `nop-first-batch-roadmap.md` Cross-Cutting 的"Nop 兼容与对照测试"条目内增补显式义务子句：凡声明外部兼容面的 WI（HTTP/GraphQL/RPC、DSL/模型/配置、持久化与交换格式、声明的 CLI），其交付动作包含按 `docs/architecture/nop-compatibility-and-parity-testing.md` §3 向 `nop-compat` 套件贡献对应 active case（Nop 参考侧 record → 审核 → 端口只 verify），且验收按 §5 口径执行——保持该条目原有措辞不回退，只追加。
- [x] Fix（ISS-0007）在 `nop-compat-suite-roadmap.md` WI13 行的 `deps:` 追加跨 roadmap 依赖，指向 first-batch 中声明外部兼容面的相应 module WI（现有语法：`deps: WI9, WI10, WI11, WI12, nop-first-batch WI<n>, ...`；以 first-batch roadmap live 行为准挑选，至少覆盖 `nop-graphql-schema`/`nop-graphql-exec`/`nop-postgres` 所在 WI）。编辑语法与该文件既有 `deps:` 列表完全一致。
- [x] Decision（ISS-0008）dual-scheduler 互斥的 carrier 落位裁决：在 `docs/roadmaps/nop-data-service-roadmap.md` 新增一个 WI（编号顺延现有最大 WI；放在 M3 或新增小节均可，但行内 `(Owner: ...; Deliverable: ...; deps: ...)` 字段语法与该 roadmap 现有行一致），内容为"dual-scheduler 进程隔离原型与上游调度器统一跟踪：moonback（core/async）与 postgres.mbt（standalone async）同进程互斥期间，交付 HTTP 进程 + DB 进程经 IPC/HTTP 桥接的隔离原型，并跟踪 postgres.mbt 迁 core/async 等上游统一进展；三条重开/关闭条件承袭 `docs/moonbit-guide/08-web-frameworks/11-closeout.md` §4 第 1 行（① postgres.mbt/pgpool 迁 core/async；② 上游官方跨调度器桥正式 API；③ MoonBit 可用 OS 线程隔离 + 显式通道移交且 postgres 官方认可）。"
  - 理由：nop-data-service roadmap 已承载 `nop-biz`/`nop-postgres` 集成竖切片（WI12），HTTP+DB 同进程互斥正是该竖切片的结构性前置；备选方案"记入 `docs/analysis/` 或兼容范围文档"被否——纯文档不产生进度面，违背 ISS-0008 "不得静默停留在 doc-only" 的要求。残余风险：进程隔离原型依赖 socket/IPC 形态尚未选型，WI 行内以交付物描述而非实现契约约束。
- [x] Fix（ISS-0008）在 `docs/architecture/nop-compatibility-scope.md` §4.1 附近的服务端边界叙述中登记套件 `http` surface 的运行时故事：互斥裁决存续期间，HTTP 面（moonback）与 DB 面（postgres.mbt）的边界兼容验证按进程隔离形态运行（指向 Phase 1 新增 WI），不把"同进程装配不可行"记为兼容失败类别。
- [x] Proof 运行 `node tools/plan-status.mjs --roadmap docs/roadmaps/nop-first-batch-roadmap.md`、`node tools/plan-status.mjs --roadmap docs/roadmaps/nop-compat-suite-roadmap.md`、`node tools/plan-status.mjs --roadmap docs/roadmaps/nop-data-service-roadmap.md` 全部结构校验通过（exit 0，无新增 red 行）。

Exit Criteria:

- [x] first-batch Cross-Cutting 含套件贡献义务子句，compat-suite WI13 deps 含 `nop-first-batch WI<n>`，两条义务互指且语法一致。
- [x] dual-scheduler 互斥在 nop-data-service roadmap 有显式 WI carrier，重开条件承袭 11-closeout；scope 文档登记 `http` surface 运行时故事。
- [x] 相关 owner-doc 已更新（scope 文档为本 Phase 的 doc-update 步骤）；三条 roadmap `--roadmap` 校验通过。
- [x] `docs/logs/` 按 `docs/age-guides/log-writing.md` 记入 carrier 落位裁决（dual-scheduler 选择 roadmap 而非纯文档是有记录价值的裁决）。

## Phase 2 — ORM 取代链与 argv 偏移登记（ISS-0009 + ISS-0023）

Targets: `docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md`、`docs/architecture/nop-moonbit-module-map.md`、`docs/architecture/reflection-metadata-codegen.md`、`docs/architecture/nop-compatibility-scope.md`
Skill: `nop-git`

- [x] Fix（ISS-0009）在 `04-graphql-orm-status.md` §4.2 第 1 条（"生态已供给…采用 moonorm/moongql-orm，不是自研"）处追加取代注记：该裁决的适用边界已被 Nop parity 目标取代收窄——在 Nop 兼容范围内，ORM 面的裁决以 `docs/architecture/nop-moonbit-module-map.md` §6.3 的 `nop-dao`/`nop-orm-model` 投影层范围为准；moonorm 采纳仅在"需要全功能 ORM 能力且不在声明兼容面内"时成立。注记为单行追加，不删除或改写原裁决文字。
- [x] Fix（ISS-0009）在 `nop-moonbit-module-map.md` §6.3 `nop-dao`/`nop-orm-model` 相邻的表后注记区补一行：本表 ORM 规划为投影层范围（SqlDesc + DDL 生成，不含运行时 ORM 全功能面），与 `04-graphql-orm-status.md` §4.2 的 moonorm 采纳裁决不矛盾——全功能 ORM 能力按该裁决采 moonorm，取代链已在两处互指。
- [x] Fix（ISS-0023）在 `reflection-metadata-codegen.md` §5 "生成器首选 MoonBit 实现（`moon run cmd/main -- reflect-gen`）"条目处登记 PB6 事实：js 后端 `@env.args()` 用户参数从下标 2 开始（前两项为 node 与脚本路径），wasm/wasm-gc/native 从下标 1 开始；`reflect-gen` 取参按"过滤 argv 前导脚本路径项"的统一入口描述（文字注记，不改代码）。
- [x] Fix（ISS-0023）在 `nop-compatibility-scope.md` §2 第 4 条"明确声明的外部 CLI/进程契约"处追加跨后端事实：MoonBit 侧 CLI 兼容面的参数解析必须归一化 `@env.args()` 的后端偏移（js +1 前导项），作为声明 CLI 兼容面时的实现约束注记。仅当改动是纯文字/注释时允许附带一个 argv 归一化 helper 的说明性提及；禁止任何行为变更。
- [x] Proof 运行 `node tools/check-doc-references.mjs`，确认新增交叉引用无死链。

Exit Criteria:

- [x] moonorm 裁决处含"Nop parity 取代收窄"注记，module map §6.3 含对偶说明，两处互指。
- [x] argv 偏移在反射规范 §5 与 scope §2 双处登记，措辞一致，无代码行为变更。
- [x] 相关 owner-doc 更新即本 Phase 各条目本身；`No owner-doc update required` 不适用。
- [x] `docs/logs/` 记入 ORM 取代链措辞裁决一条（涉及两个 owner 文档口径统一，属决策性调整）。

## Phase 3 — YAML 兼容差异：语料统计与 PB8 事实登记（ISS-0021）

Targets: `docs/architecture/nop-compatibility-scope.md`、`docs/roadmaps/nop-kernel-runtime-roadmap.md`
Skill: `nop-git`

- [x] Proof（ISS-0021 统计步骤，真实执行——语料 `~/app/nop-entropy` 已确认本机可访问）对上游 Nop 语料运行 grep 用量统计并留存原始输出：
  - `<<:` 合并键出现次数：`grep -rc --include='*.yaml' --include='*.yml' '<<:' ~/app/nop-entropy` 汇总（排除 `_tmp`/`_dump`/target 类目录）；
  - YAML 1.1 布尔用量：统计值为裸 `yes`/`no`/`on`/`off` 的键值行（`grep -rEn --include='*.yaml' --include='*.yml' ':[[:space:]]*(yes|no|on|off)[[:space:]]*$'`，人工剔除引号包裹与子串误命中后计数）；
  - 原始输出落 `docs/analysis/` 下新建的统计记录文件（命名遵循 `docs/age-guides/doc-organization.md`，含命令、日期、语料 commit/HEAD 摘要、逐目录计数与剔除口径），scope 文档引用该文件，不复制计数表。
- [x] Fix（ISS-0021）在 `nop-compatibility-scope.md` §4.4 第 1 条附近登记 PB8 事实与统计结论：`moonbit-community/yaml@0.0.10` 不处理 `<<:` 合并键、按 YAML 1.2 解析 `yes`/`on` 为字符串（探针 `examples/audit_probes/scripts/pb8_yaml_library.sh`）；附语料统计结果一句话结论（合并键/1.1 布尔在上游配置语料中是否实际使用），以及对应处理方案的裁决输入：若语料零使用 → 合并键/1.1 布尔按 watch-only 登记不阻塞 nop-config WI22；若实际使用 → `nop-config` WI22 开工前必须补语义对齐探针（该约束写进 kernel roadmap WI22 行的编辑见下一条）。
- [x] Fix（ISS-0021）按统计结论更新 `docs/roadmaps/nop-kernel-runtime-roadmap.md` WI22 行（`nop-config`）：仅在语料实际使用合并键/1.1 布尔时，在行内追加"开工前先跑 YAML 合并键/1.1 布尔语义对齐探针（PB8 + 语料统计，见 scope §4.4）"约束；零使用则在行内追加指向 scope §4.4 统计结论的引用即可。保持该 roadmap 行语法不变。
- [x] Proof 统计命令在本机复跑一次，输出与登记结论一致（数字可复核）。

Exit Criteria:

- [x] PB8 探针事实与语料统计结论落在 scope §4.4，统计原始记录落 `docs/analysis/`，kernel WI22 行按结论更新。
- [x] 若统计步骤执行中语料变为不可访问：该步骤降级为 Deferred But Adjudicated（重开事件"corpus accessible / nop-config WI22 start"），scope 文档只登记 PB8 事实——此分支触发时在 `## Deferred But Adjudicated` 建项并记录，不得静默略过。
- [x] 相关 owner-doc 更新即本 Phase 各条目本身。
- [x] `docs/logs/` 记入统计结论与 WI22 约束裁决一条。

## Phase 4 — 局部不一致逐项修订（ISS-0022）

Targets: `nop-compat/recorder/nop/README.md`、`docs/architecture/nop-compat-suite.md`、`nop-compat/suite/inventories/`、`docs/moonbit-guide/07-porting-difficulties/index.md`、`docs/architecture/nop-moonbit-module-map.md`、`docs/roadmaps/nop-kernel-runtime-roadmap.md`、`docs/architecture/reflection-metadata-codegen.md`
Skill: `nop-git`

- [x] Fix `nop-compat/recorder/nop/README.md`：`verify 模式用于 WI18 迁移前` 改为 WI19（compat-suite roadmap 迁移前基线 WI 为 WI19；改前以 live roadmap 核对编号）。
- [x] Fix `docs/architecture/nop-compat-suite.md` §2.2 `nop-compat-suite` 资源子模块职责行：资源清单补列 `inventories/`（与 §3.1 目录树及 WI14 全量门槛一致）。
- [x] Fix 磁盘骨架：新建 `nop-compat/suite/inventories/` 目录与占位 README（说明其承载固定 Nop commit 的全量内置模型/DSL 清单 + SHA-256，WI14 交付），使 §2.2/§3.1 与磁盘一致。
- [x] Fix `docs/moonbit-guide/07-porting-difficulties/index.md` 过期自述：从 live `docs/roadmaps/porting-difficulties-roadmap.md` 重数 WI 总数与里程碑数（并发会话已新增 WI39–WI42，M9；当前为 42 个 WI、M1–M9，以统计命令输出为准而非记忆），更新头部 "（35 个 WI，M1–M7）" 与 §3 标题/前导计数；不改动既有 WI 行内容。
- [x] Fix `docs/architecture/nop-moonbit-module-map.md` §6.7 脚注：删除 "`nop-code` 的代码索引均在平台工具链候选…另行立项" 与表格已立项 `nop-code` 行的矛盾（按表格为准改写脚注，`nop-tools` 部分表述保留其真实状态）。
- [x] Fix `docs/roadmaps/nop-kernel-runtime-roadmap.md` WI9 行：修正 `nop-security` 的归类措辞（module map §6.2 核心运行时 module，非"数据/序列化 module"；WI8 行 `nop-security` 本身不动，只改 WI9 审核范围的分组描述文字）。
- [x] Fix `docs/architecture/reflection-metadata-codegen.md`：INV-F6 首次出现处补出处链接（定义在 `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md`）。
- [x] Follow-up `nop-record-netty` 命名与 `docs/architecture/nop-moonbit-naming-and-packaging.md` §3.2 的冲突：在 module map §6.7 `nop-record-netty` 行追加注记"名称含实现细节（Netty 属宿主），WI24 立项时按命名原则 §3.2 裁决改名（候选 `nop-record-codec` 或并入 `nop-record`）"。改名本身不在本计划执行。
  - 晋级触发：WI24 立项（该 WI 进入执行即必须先完成改名裁决）。
- [x] Proof 运行 `node tools/check-doc-references.mjs`，确认 INV-F6 出处链接与 inventories README 引用无死链。

Exit Criteria:

- [x] ISS-0022 所列 8 项（recorder WI19、inventories 清单+磁盘骨架、难点索引计数、§6.7 脚注、WI9 归类、INV-F6 出处、record-netty 注记）全部落地且相互一致；"Delta" 三义项不在本 Phase。
- [x] 相关 owner-doc 更新即本 Phase 各条目本身；`No owner-doc update required` 不适用。
- [x] `docs/logs/` 记入难点索引计数重校一条（并发会话改动了 live roadmap，属状态面调整）。

## Phase 5 — 全量验证、issue 翻转与收尾

Targets: `docs/issues/`、`docs/logs/`
Skill: `none`

- [x] Fix 将 ISS-0007、ISS-0008、ISS-0009、ISS-0021、ISS-0022、ISS-0023 逐条翻为 `exited`，按 `docs/age-guides/issue-writing.md` 的状态字段与退出记录语法执行（frontmatter `status` 与退出说明按该 guide，不改 observed/expected 历史）。
- [x] Proof 运行 `age-docs` 绑定命令：`node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`，exit 0。
- [x] Proof 运行 `node tools/plan-status.mjs --roadmap docs/roadmaps/nop-first-batch-roadmap.md`、`node tools/plan-status.mjs --roadmap docs/roadmaps/nop-compat-suite-roadmap.md`、`node tools/plan-status.mjs --roadmap docs/roadmaps/nop-data-service-roadmap.md`、`node tools/plan-status.mjs --roadmap docs/roadmaps/nop-kernel-runtime-roadmap.md`、`node tools/plan-status.mjs --roadmap docs/roadmaps/porting-difficulties-roadmap.md`——每条 touched roadmap 一行 Proof。
- [x] Proof 运行 `plan-check` 绑定命令：`node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md`；draft 阶段仅允许"缺 executor/review/audit 回执"类预期 complaint，其余 complaint 必须清零。
- [x] Proof 复核约束遵守：`git status` 显示本计划仅新增/修改计划文件与 Phase 1–4 的目标文档；`src/doc_lexer/`、`src/doc_ast/`、`docs/plans/porting-difficulties/2026-12-26-1430-*` 无改动；无 commit/push。

Exit Criteria:

- [x] 六条 issue 均 `exited`，格式合规。
- [x] `age-docs` 与 `plan-check` 两条绑定命令有真实 exit 0（scoped 范围如实标注：garbled/references 检查为全仓面）。
- [x] touched roadmaps 的 `--roadmap` Proof 各有 exit 0。
- [x] `docs/logs/` 收尾条目按 `docs/age-guides/log-writing.md` 记录（与 Phase 1–4 的决策条目合并为当日一节即可）；`No log entry required` 不适用——本计划含多项决策。

## Execution

- Executor: exec-a02

## Draft Review Record
- dispatch review #review-20261226-2026-12-26-1540-compat-architecture-alignment-plan-1-ae81a749 to review-a02
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-1540-compat-architecture-alignment-plan-1-ae81a749
  - 独立评审（review-a02）结论：无 blocking issue。Phase 1 dual-scheduler carrier 落位裁决成立：ISS-0008 的 Next action 明示在 nop-data-service 或 nop-compat-suite roadmap 立一个 WI；nop-data-service-roadmap 现有最大 WI 为 WI18（顺延 WI19 合法），跨 roadmap deps 语法 `nop-first-batch WI<n>` 已有多条在册先例，5 条 touched roadmap 的 `--roadmap` 结构校验基线本机实跑全部 exit 0。
  - Phase 3 统计方法核验：`<<:` 仅限 yaml/yml 后缀、无子串误报面；布尔模式行尾锚定 `(yes|no|on|off)[[:space:]]*$` 不含子串命中，且计划已写明人工剔除引号包裹与误命中（本机抽查语料可访问，裸命中基本为 `_tmp` 噪声，排除口径已覆盖）。备注（非阻塞）：统计记录落 `docs/analysis/` 时，`docs/context/project-context.md` 的 Optional Layers 复选框 `docs/analysis/` 目前未勾选（该目录已有 3 份在用记录，属 stale 勾选）；执行时应顺手勾上或在计划内注明，避免留下第二处不一致。
  - Phase 4 八处锚点全部 live 核实：recorder README L11 写 WI18；suite §2.2 漏 `inventories/` 且磁盘确无该目录；难点索引写 35 个 WI / M1–M7 而 live roadmap 实测 42 行 WI、M9 在册（计划 42 / M1–M9 重数口径正确）；module map §6.7 脚注与 `nop-code` 行矛盾；kernel WI9 归类文字在册；INV-F6 于反射规范引用、定义在 nop-chaos-flux/04-expression-and-compiler.md 且无出处；`nop-record-netty` 行在册。与 1530 计划边界已声明：本计划只对反射规范 §5 追加 argv 事实，§4 / R-3 归 ISS-0006 计划，Non-Goals 已含读 live、绝不回退的并发编辑规则；两计划 §5 改动行不重叠，残余冲突风险可接受。
  - 六条 issue 的 carrier 处置均确定（各 Phase 一一对应，Phase 5 逐条翻 exited）；无禁用词；各 Phase Targets / 命令 / 基线满足 cold-start 自足性。

## Verification

- pass plan-check 20261226-1540-p5 exit=0
- plan-check 备注：receipt integrity PASS；outstanding 仅 closure/auditor/verification-gate 类 draft 阶段预期 complaint。
- fail age-docs 20261226-1540-p5 exit=1
- pass age-docs 20261226-1540-coord exit=0
  - coordinator 复跑备注：garbled 门禁经 1600 计划 allowlist 裁决与 1620 计划去字形后全链 exit 0；此前 exit=1 为既有候选（ISS-0040 归属），非该计划引入。
- age-docs 备注：链中 `node tools/check-doc-references.mjs` exit 0（165 active docs）、`node tools/check-doc-timeliness.mjs` exit 0（64 docs）；`node tools/check-docs-garbled.mjs --blocking` exit 1，5 个 likely-garbled 均为既有候选（owned by 2026-12-26-1600 guards plan），本计划未触碰任何在列文件、零新增候选。
- 备注（Phase 3 record-note）：`docs/context/project-context.md` Optional Layers 的 `docs/analysis/` 复选框 live 已是 `[x]`（含在用说明），无需同改——review 备注 stale 判定已被并发修正覆盖。
- 备注（Phase 5 约束复核）：`git status` 中 `cmd/main/*`、`src/doc_lexer/`、`src/doc_ast/`、`docs/plans/porting-difficulties/2026-12-26-1430-*` 的改动均为并发 WI40 会话的在途工作，非本计划所改；本计划改动面 = Phase 1–4 目标文档 + 6 条 issue + `docs/analysis/2026-12-26-1600-*` + `nop-compat/suite/inventories/README.md` + 本计划 + `docs/logs/2026/12-26.md`；无 commit/push。

## Closure
- dispatch audit #audit-20261226-2026-12-26-1540-compat-architecture-alignment-pla-1-02e7c401 to audit-a02
- accepted #audit-20261226-2026-12-26-1540-compat-architecture-alignment-pla-1-02e7c401 closure audit PASS：全部抽查面落地且证明真实，无 P0/P1
  - 2026-12-26（audit-a02，独立闭环审计）：first-batch Cross-Cutting 义务子句在册且与 scope/套件口径互指；compat-suite WI13 `deps` 含 `nop-first-batch WI9, WI16, WI17`（WI9=`nop-graphql-schema`、WI16=`nop-graphql-exec`、WI17=`nop-postgres`，与计划挑选要求一致）；ISS-0008 carrier 为真实 roadmap WI（nop-data-service WI19，deps WI8/WI12，三条重开条件承袭 11-closeout §4），scope §4.1 登记 `http` surface 运行时故事并指向 WI19；ISS-0009 取代链两处互指（04-graphql-orm-status §4.2 第 1 条注记 + module map §6.3 表后注记）；ISS-0023 argv 偏移分层登记于反射规范 §5（与 1530 计划的 YAML/R-3 句子同条共存不覆盖）与 scope §2 第 4 条，无代码行为变更；ISS-0021 统计记录 `docs/analysis/2026-12-26-1600-yaml-merge-key-boolean-corpus-stats.md` 在册（合并键 0、1.1 布尔 0，HEAD `26c47f9f`、1968 文件、口径完整），scope §4.4 与 kernel WI22 行均按零使用 watch-only 更新；ISS-0022 八处逐一核实（recorder README WI19、suite §2.2 `inventories/`、磁盘 `nop-compat/suite/inventories/README.md`、难点索引 42 WI/M1–M9、§6.7 脚注矛盾消除、kernel WI9 归类修正、INV-F6 出处链接、`nop-record-netty` 命名注记）。复跑证据：5 条 touched roadmap `--roadmap` 全 exit 0；`check-doc-references`（165 docs）、`check-doc-timeliness`（64 docs）、`check-docs-garbled --blocking`（likely garbled 0，5 项 allowlist）全 exit 0；六条 issue 均 `status: exited` 且各附 disposition fixed + 证据指针；`docs/logs/2026/12-26.md` 含五项收口节（carrier 裁决、统计结论、计数重校、issue 翻转）。非阻塞备注（P3，不计 carrier）：data-service roadmap 中 WI19 行插在 WI11 与 WI12 之间、编号乱序，计划未约束位置且结构校验通过，纯外观。

## Deferred But Adjudicated

### YAML 合并键 / 1.1 布尔语义对齐探针

- Classification: `out-of-scope improvement`（Phase 3 统计为零使用时）/ `optimization candidate`（统计为实际使用时）
- Why Not Blocking Closure: 本计划只负责用量证据与事实登记；语义对齐探针的交付面属于 `nop-config` WI22 的开工前置，由 kernel roadmap 承载。
- Successor Required: `yes`——晋级载体为 kernel roadmap WI22（`nop-config`）；重开事件：Phase 3 统计显示语料实际使用合并键/1.1 布尔，或 nop-config WI22 开工。
