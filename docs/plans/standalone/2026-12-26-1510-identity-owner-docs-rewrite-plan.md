---
status: active
mission: standalone
work-item: local:audit-fix-02
verify: [moon-check, age-docs, plan-check]
---

# 2026-12-26-1510-identity-owner-docs-rewrite-plan 身份层改写与 owner docs 基线同步

> Source: docs/issues/ISS-0002, ISS-0004, ISS-0005, ISS-0020, ISS-0027；发现 X-01/X-02/X-03/X-04/L-06（docs/analysis/2026-12-26-1400-docs-design-deep-audit.md §0、§3(4)、§4.2、§6 item 2、§9）
> Related: docs/issues/ISS-0001（验证基线恢复，独立 carrier，不在本计划范围）

## Current Baseline

- 产品定位已由项目 owner 裁决（本计划启动前的人为决定）：**「Nop 的 MoonBit 参考实现 + 生态种子」**，依据 docs/analysis/2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md。该裁决关闭审计中"需人工裁决产品定义"标记；本计划把它落进 owner docs。audit §3(4) 的 plan-first 要求由本计划自身满足。
- `docs/architecture/project-vision.md` 仍是「MoonBit 开发工作台」定位，non-goals 含「维护业务领域（无用户/权限/支付/数据删除面）」，与 `nop-data-service-roadmap.md` WI10（nop-auth）、`nop-engines-formats-roadmap.md` WI18（nop-credential）正面冲突；`docs/requirements/product-scope.md`、`docs/requirements/mvp.md`、`docs/design/app-overview.md` 全文无 Nop。
- `docs/context/ai-autonomy-policy.md`：Protected Areas 行「支付 / 数据删除 / 鉴权权限 | none（本项目不涉及）」与已立项权限 module 冲突；「for backlog-selected work, the backlog row is `ready`」在本仓无 backlog 可查；autonomy 标签被要求标在 roadmap 工作项上但无规定的书写槽位。
- `docs/architecture/system-baseline.md` 写「Data access approach: none」，未列 postgres/rabbita/moonback/async/bundle；实测根 `moon.mod` import 6 个依赖（moonback 0.10.0、postgres 0.1.4、async 0.22.5、rabbita 0.20.0、x 0.5.10、bundle 0.1.0）。
- `docs/architecture/module-boundaries.md` 写「`cmd/main` is the only executable package」、examples 只允许依赖 `src/lib` + core；实测可执行包（`pkgtype(kind: "executable")`）为 5 个：`cmd/main` 与 `examples/web/` 的 minimal_http、pg_crud、fullstack_notes/server、fullstack_notes/browser（对齐审计 X-03「4 个」web 可执行包口径）；graphql_exec、graphql_schema、http_router_wasm_probe 为 web 库包（无 pkgtype、无 `pub fn main`），但同样依赖 mooncakes 包（`pg_crud`、`graphql_exec` 导入 `examples/prototypes/value_and_errors`、`eql_subset`、`graphql_schema`）。
- `docs/context/project-context.md` 的 `Optional Layers Currently In Use` 未勾 `docs/analysis/`（该目录有 2026-12-24 价值分析与 2026-12-26 深审计等在用内容）；验证命令表「E2E / integration tests: none」与 `examples/web` 的真 PostgreSQL 集成测试事实不符。
- `docs/context/codebase-map.md` 缺 `nop-compat/`（recorder/runner/suite）、`examples/web/`（6+ 包）、`examples/prototypes/`（delta_merge、doc_meta、enum_vm、eql_subset、mqtt_codec、state_machine、ts_query、value_and_errors）、`examples/parser_walkthrough/`；多条目 Last Verified 停在 2026-12-21。
- `docs/design/feature-inventory.md` 的 G21 注册表依赖行已由并发会话改为 `supported`（已修复，本计划不再重复）；其「Publishing flow | not started | Requirement source: none」行仍与 `nop-first-batch-roadmap.md` WI1/WI3（发布基线已立项）冲突。`mvp.md` 仍把「注册表依赖」列为 deferred；`product-scope.md` 仍把「注册表依赖示例（G21）」列为 deferred。
- `docs/roadmaps/README.md` 无跨 roadmap 优先序声明；`docs/roadmaps/porting-difficulties-roadmap.md` WI37 依赖 WI28（enum_vm 原型），而 `docs/architecture/nop-moonbit-module-map.md` §4 与 `nop-first-batch-roadmap.md` WI14 规定 enum_vm 仅在「收敛到 nop-core Value」裁决下才是 nop-xlang 来源。
- 模块元数据实测：根 module 名已是 `entropy-cloud/nop-moonbit`，且全部 `moon.pkg` import 路径已同步（cmd/main、examples/web/*、examples/prototypes/*）——ISS-0027 的改名项**已在树内完成**，本计划记录该事实并据此只保留其余三项未修项（见下）。`README.mbt.md` 标题仍是 `# nop/nop-moonbit`；`examples/registry/moon.mod` 仍是 `nop/registry-example`（仓内除其自身外无任何引用，改名爆炸半径为 0）；根 `moon.mod` 的 `moonbitlang/x@0.5.10` 在根模块内零使用（唯一使用者是嵌套 module `examples/registry`，它由自己的 `moon.mod` import）。
- 5 个 issue 状态均为 `open`，等本计划收口后按 `docs/age-guides/issue-writing.md` 翻为 `exited`。
- 并发会话已修改（执行前必须重读现场）：`docs/roadmaps/README.md`、`docs/roadmaps/porting-difficulties-roadmap.md`、`docs/roadmaps/nop-*-roadmap.md`、`docs/architecture/nop-moonbit-module-map.md`、`docs/index.md`、`AGENTS.md`。

## Goals

- 五份身份 owner docs（vision / product-scope / mvp / app-overview / feature-inventory）与 `README.mbt.md`、根 `moon.mod` description 描述同一个产品：「Nop 的 MoonBit 参考实现 + 生态种子」；non-goals 不与任何已立项 roadmap 冲突；vision 含家族级、可判定的「Nop 参考实现」done 定义。
- `ai-autonomy-policy.md` 的 Protected Areas 与实际立项方向一致（权限面为受控行）；每条「AI may proceed」条件均可在仓内判定；autonomy 标签有规定的 roadmap 书写槽位。
- X-03 五个 stale 面（system-baseline / module-boundaries / project-context / codebase-map / feature-inventory 的发布行）与已提交代码一致，全部 current tense。
- `docs/roadmaps/README.md` 声明跨 roadmap 优先序；WI37 行文本不再抢跑 WI14 值谱系裁决。
- 根 `moon.mod` 移除未使用依赖；`README.mbt.md` 标题与 `examples/registry/moon.mod` 名与 `entropy-cloud` org 一致。
- 五个 issue 翻为 `exited`（fixed，附本计划为证据）。

## Non-Goals

- 不修改 `src/doc_lexer/`、`src/doc_ast/`、`docs/plans/porting-difficulties/2026-12-26-1430-*`。
- 不做 git commit/push（人为决定，audit A-10）；不碰发布流程。
- 不恢复验证门禁（`moon test --target all` 全绿、fmt、PostgreSQL 门控）——ISS-0001 的 carrier。
- 不改 roadmap 工作项的勾选状态；不改 module map 的 module 清单与依赖图。
- 不写任何 dated changelog 段落；全部改写保持现在时（Hard Rule 5，`tools/check-doc-timeliness.mjs` 守卫）。

## Task Route

- Type: `architecture change`（owner doc 基线同步 + 受保护区域 adjacent 的 moon.mod import 块修改）
- Owner Docs: `docs/architecture/project-vision.md`、`docs/requirements/product-scope.md`、`docs/requirements/mvp.md`、`docs/design/app-overview.md`、`docs/design/feature-inventory.md`、`docs/context/ai-autonomy-policy.md`、`docs/architecture/system-baseline.md`、`docs/architecture/module-boundaries.md`、`docs/context/project-context.md`、`docs/context/codebase-map.md`、`docs/roadmaps/README.md`、`docs/roadmaps/porting-difficulties-roadmap.md`、`README.mbt.md`、`moon.mod`、`examples/registry/moon.mod`
- Skill Selection Basis: 无可复用业务技能；文档守卫跑 `age-docs` 三脚本，module 元数据改动跑 `moon-check`。受保护区（moon.mod import 块）的 plan-first 由本计划满足。

## Infrastructure And Config Prereqs

- MoonBit 工具链在 `~/.moon`，shell 需 `export PATH="$HOME/.moon/bin:$PATH"`（`docs/context/project-context.md`）。
- Node.js >= 18 供 `tools/*.mjs` 文档守卫使用。
- 无 ports/env/secrets/外部服务依赖；无数据迁移。
- 已知残余风险（登记，不在本计划修复）：ISS-0001 记录 `moon test --target all` / `moon fmt --check` 当前为红。本计划的受保护区证据按 autonomy policy 表要求降级为 scoped：`moon check --deny-warn` + `examples/registry` 嵌套 module scoped test；残余风险（root module 全后端行为不受本改动影响的验证缺口）由 ISS-0001 的 carrier 承接，在 Closure 时注明「verification scope limited」。

## Phase 1 — 身份层改写（ISS-0002 · X-01）

Targets: `docs/architecture/project-vision.md`、`docs/requirements/product-scope.md`、`docs/requirements/mvp.md`、`docs/design/app-overview.md`、`docs/design/feature-inventory.md`、`README.mbt.md`、`moon.mod`
Skill: `none`

- [x] (Decision) 产品定位落地为「Nop 的 MoonBit 参考实现 + 生态种子」（owner 裁决，依据 docs/analysis/2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md）：产品目标 = 以可编译、可测试的 MoonBit 形态重建 Nop 平台的企业应用构造体系（模型驱动 + IoC + ORM/EQL + 工作流/规则/报表 + Delta 定制）作为 MoonBit 生态的参考实现，并以首批离线内核组件与工具链充当生态种子。理由：owner 2026-12-26 裁决；备选「工作台定位」被否（与 6 条 nop roadmap 冲突）；残余风险：定位描述粒度由 vision 保持高层，细节由 module map / roadmaps 承载。
- [x] (Fix) `project-vision.md`：Product goal、Primary users、Explicit non-goals 重写。non-goals 改为与 roadmap 家族不冲突的集合：不重写 MoonBit 工具链；不覆盖完整语言规范；不移植 module map §6.9（nop-chaos-flux / nop-app-erp / nop-app-iot，独立立项时另行 charter）；不做 mooncakes 对外发布（ask-first，止于发布就绪）。删除「维护业务领域（无用户/权限…）」——权限/授权是已立项面（nop-data-service WI10、nop-engines-formats WI18）。
- [x] (Add) `project-vision.md` Success criteria 增加家族级 done 定义（可判定，不复制 roadmap 勾选）：「Nop 参考实现」家族完成 = module map §2（10 个 first-batch module）与 §6.1–§6.7（51 个规划 module）中每个 module 恰由一个 WI 承接且全部到达发布就绪（`moon publish --dry-run` 通过、check/fmt/受支持后端测试矩阵全绿），且其对外兼容面（`docs/architecture/nop-compatibility-scope.md` 口径）通过 pinned `nop-compat` suite 版本的 active cases。当前里程碑（first-batch）级 done 以 `nop-first-batch-roadmap.md` 全部 WI 勾选为准。
- [x] (Fix) `product-scope.md`：Product summary / MVP scope 重写为 Nop 参考实现定位；Deferred scope 移除已交付的「注册表依赖示例（G21）」，发布流程保留 deferred（发布本身 ask-first）；补 nop-first-batch 为当前 milestone scope 的载体指向。
- [x] (Fix) `mvp.md`：Must-have/Deferred 重写——注册表依赖移出 deferred（G21 已 supported）；MVP 载体改为「nop-first-batch 的发布基线 + 离线核心」，保留工具链安装等 manual operations。
- [x] (Fix) `app-overview.md`：Main surfaces 从四种扩为六种——CLI（`moon run cmd/main`）、`src/lib` 库 API、AI 开发指南、`examples/`（原型/web/兼容证据）、`nop-compat/`（兼容性套件孵化）、`docs/moonbit-guide/`（移植与框架知识面）；Integration points 补 PostgreSQL 17（集成测试）、rabbita/moonback 生态依赖；Key domain objects 补 nop module、nop-compat case。
- [x] (Fix) `feature-inventory.md`：「Publishing flow」行 Requirement source 从 `none` 改指 `docs/roadmaps/nop-first-batch-roadmap.md` WI1/WI3（status 保持 not started——发布未执行）；确认其余行与现场一致。
- [x] (Fix) `README.mbt.md`：标题改 `# entropy-cloud/nop-moonbit`；首段定位句改为「Nop platform reference implementation on MoonBit + ecosystem seed」（AGE-governed 句保留）；Layout 补 `examples/web/`、`examples/prototypes/`、`nop-compat/` 行。
- [x] (Fix) `moon.mod` description 改为 Nop 参考实现 + 生态种子定位（只改 description 字符串，import 块在 Phase 4 处理）。
- [x] (Proof) `node tools/check-doc-timeliness.mjs`（现无 dated 段落）+ `node tools/check-docs-garbled.mjs --blocking` 对上述文件 exit 0；全文检索 `docs/requirements/`、`docs/design/`、vision、README.mbt.md 含 "Nop" 且 non-goals 与 `docs/roadmaps/README.md` 列出的 10 条 roadmap 无语义冲突。

Exit Criteria:

- [x] 五份身份 docs + README.mbt.md + moon.mod description 描述同一产品定位，non-goals 与已立项 roadmap 零冲突，家族级 done 定义可判定。
- [x] Owner docs 更新即本 Phase 主体（Targets 全部更新）；vision 保持高层不复制 roadmap 勾选。
- [x] `docs/logs/` 更新——owner 裁决（产品定位）按 `docs/age-guides/log-writing.md` 落一条决策日志。

## Phase 2 — 自治策略与跨 roadmap 优先序（ISS-0004 + ISS-0020 · X-02/X-04）

Targets: `docs/context/ai-autonomy-policy.md`、`docs/roadmaps/README.md`、`docs/roadmaps/porting-difficulties-roadmap.md`
Skill: `none`

- [x] (Fix) `ai-autonomy-policy.md` Protected Areas：删除「支付 / 数据删除 / 鉴权权限 | none（本项目不涉及）」，改为两行——「鉴权/权限/授权面（nop-data-service WI10 `nop-auth`、nop-engines-formats WI18 `nop-credential` 及后续权限相关 WI 的实现）| plan-first | module map §6.3–§6.4 owner doc + pinned nop-compat suite parity evidence」；「支付 / 数据删除面 | plan-first | 立项该面的 WI 命名时同批把本行绑定到该 WI 的 owner doc + 测试策略」。权限面由此成为受控、roadmapped 区域，不再是「不涉及」。
- [x] (Fix) `ai-autonomy-policy.md`「AI May Proceed」列表：删除「for backlog-selected work, the backlog row is `ready`…」整条（本仓无 backlog，条件不可判定）；其余条件逐条保持仓内可判定（freshness 字段、Protected Areas 表、project-context 命令表均为仓内实体）。
- [x] (Fix) `ai-autonomy-policy.md` Autonomy Levels 节：规定 sanctioned 书写槽位——autonomy 标签写在 roadmap 工作项行尾的 `autonomy: <label>` 注记（与既有 `deps:` 注记同型）；无注记的工作项默认 `implement`；roadmap 保持无 autonomy 列（标签是行内注记，不是表格列）。`project-context.md` 的对应表述（autonomy labels live on backlog/roadmap work items）在本 Phase 同步为同一槽位表述。
- [x] (Add) `docs/roadmaps/README.md`：新增跨 roadmap 优先序段——当前优先 roadmap 为 `nop-first-batch`（发布基线与其余 nop-* roadmap 的 `deps:` 根）；未指名任务时的 Next-Work 顺序：nop-first-batch → nop-compat-suite（语料供给 first-batch 验收）→ 其余按 roadmap 表序；优先序由本段维护，仍非全局串行化约束（`deps:` 始终硬性生效）。执行前重读该文件现场（并发会话已改）。
- [x] (Fix) `docs/roadmaps/porting-difficulties-roadmap.md` WI37 行文本：在行内追加注记「值谱系先决：enum_vm（WI28）原型仅在 nop-first-batch WI14 按 module map §4 收敛到 `nop-core` `Value` 后才是 nop-xlang 来源；WI37 不预设该裁决，WI14 落地前 WI37 不开工」。`deps:` 保持 WI36, WI28 不变。只改该行文本，不碰 `docs/plans/porting-difficulties/2026-12-26-1430-*`。
- [x] (Proof) `node tools/check-doc-references.mjs` + `node tools/check-doc-timeliness.mjs` exit 0；对照读 `docs/age-guides/roadmap-authoring.md`（Not the backlog 条款）确认 policy 无 backlog 残留字样。

Exit Criteria:

- [x] Protected Areas 与已立项权限 module 一致；「AI may proceed」每条条件均可在仓内判定；autonomy 标签槽位有明文规定。
- [x] 冷启动 AI 能从 `docs/roadmaps/README.md` 推断当前优先 roadmap；WI37 行不与 WI14 裁决抢跑。
- [x] `docs/logs/` updated——No log entry required（本 Phase 无新增 owner 裁决，皆为审计发现的执行落地，进度记录在本计划）。

## Phase 3 — owner docs 基线同步（ISS-0005 · X-03）

Targets: `docs/architecture/system-baseline.md`、`docs/architecture/module-boundaries.md`、`docs/context/project-context.md`、`docs/context/codebase-map.md`
Skill: `none`

- [x] (Fix) `system-baseline.md`：Data access approach 改为「PostgreSQL 17 via `moonbit-community/postgres@0.1.4`，仅 `examples/web/pg_crud`、`examples/web/graphql_exec` 的集成测试真实连接（需本地 PostgreSQL，环境不符时限流/跳过口径见 `docs/moonbit-guide/08-web-frameworks/` 与 ISS-0001 carrier）」；External platforms 补 PostgreSQL 17（集成测试）、mooncakes.io 生态依赖（moonback 0.10.0 / rabbita 0.20.0 / async 0.22.5 / bundle 0.1.0 / x 0.5.10）；Runtime shape 补 `examples/web/`、`examples/prototypes/`、`nop-compat/`。
- [x] (Fix) `module-boundaries.md`：「Application shells: `cmd/main` is the only executable package」改为枚举实测可执行包（`cmd/main`、`examples/web/minimal_http`、`examples/web/pg_crud`、`examples/web/fullstack_notes/server`、`examples/web/fullstack_notes/browser`），并把 `examples/web/` 的 graphql_exec、graphql_schema、http_router_wasm_probe 描述为 web 库包（无 `pkgtype(kind: "executable")`、无 `pub fn main`）；`examples/<topic>` 行 Allowed dependencies 扩为「`src/lib`、`moonbitlang/core/*`、`moon.mod` 声明的 mooncakes 包（moonback/postgres/rabbita/async/bundle/x）及同模块 `examples/prototypes/*`、`examples/web/graphql_schema`」；Domain modules 行改述为「无业务域 module；Nop 参考实现的 module 由 `docs/architecture/nop-moonbit-module-map.md` 承载，落 `modules/` 后各自成 module」；Data/service layer 行改述为 PostgreSQL 集成测试面。
- [x] (Fix) `project-context.md`：`Optional Layers Currently In Use` 勾选 `docs/analysis/`（2026-12-24 价值分析、2026-12-26 深审计为在用规范输入）；Verification Commands 表「E2E / integration tests」行改为真库集成测试入口（`examples/web/pg_crud` 等需本地 PostgreSQL，native target）并标注 ISS-0001 的门禁状态为该 carrier 所有。
- [x] (Fix) `codebase-map.md`：Entry Points 表补四行——`nop-compat/`（recorder/runner/suite，跨实现兼容套件孵化，owner docs `docs/architecture/nop-compat-suite.md`）、`examples/web/`（6+ 包，真 PostgreSQL 集成测试 + wasm/js 探针，注意 `supported_targets` 声明）、`examples/prototypes/`（8 包，first-batch 提升源）、`examples/parser_walkthrough/`；Last Verified 刷新为本计划执行日；Common Change Routes 补「新增/修改 nop-compat case」路由。
- [x] (Proof) 逐项对照 live tree：`find examples -name moon.pkg`、`cat moon.mod`、`ls nop-compat/` 与改写后的表述一致；`node tools/check-doc-references.mjs` + `node tools/check-docs-garbled.mjs --blocking` exit 0。
- [x] (Follow-up) 若 Phase 3 执行期间并发会话再次改动上述任一文件：重读现场后在同一 item 内合并新事实，不回滚他人改动。Promotion trigger: 发现表述与 live tree 冲突即在本 Phase 内重修，不留 residual。（执行期间无并发冲突，edit 全部一次命中）
- [x] (Follow-up) 边界注记：`project-context.md` Verification Commands 表中 `plan-status.mjs --roadmap` lint 行的承诺缺口（结构校验不存在、lint 钉死单一 roadmap）不在本计划范围，carrier = tools 计划（ISS-0015）；本计划只改该表的 E2E/集成测试行与 Optional Layers 勾选。Promotion trigger: ISS-0015 carrier 关闭时由该 carrier 同步本行表述。

Exit Criteria:

- [x] 四个 stale 面逐项与已提交代码一致，无「none/only executable」类被现场推翻的断言；freshness 语义与内容一致。
- [x] `docs/context/project-context.md` 更新即 owner-doc 更新步骤本体。
- [x] `docs/logs/` updated——No log entry required（纯基线同步，无决策）。

## Phase 4 — 模块元数据卫生与 issue 收口（ISS-0027 · L-06）

Targets: `moon.mod`、`README.mbt.md`（标题已在 Phase 1 落地，此处仅复核）、`examples/registry/moon.mod`、`docs/issues/ISS-0002-*.md`、`docs/issues/ISS-0004-*.md`、`docs/issues/ISS-0005-*.md`、`docs/issues/ISS-0020-*.md`、`docs/issues/ISS-0027-*.md`、`docs/logs/2026/12-26.md`
Skill: `none`

- [x] (Proof) 根 `moon.mod` 的 `moonbitlang/x@0.5.10` 零使用已实测复核：根模块内（src/cmd/examples 除嵌套 module registry 外）无任何 `moon.pkg` import 或 `.mbt` 引用 `moonbitlang/x`；唯一使用者 `examples/registry` 由自己的 `moon.mod` 供给。
- [x] (Fix) 根 `moon.mod`：从 import 块移除 `"moonbitlang/x@0.5.10"`。受保护区（import 块）plan-first 已由本计划满足；证据 = `moon check --deny-warn` exit 0（scoped，全后端矩阵缺口归 ISS-0001）。
- [x] (Fix) `examples/registry/moon.mod`：`name = "nop/registry-example"` 改 `entropy-cloud/registry-example`。改名爆炸半径已实测为 0（仓内除其自身外无引用）；改名后 `(cd examples/registry && moon update && moon test)` 通过（嵌套 module scoped test，对齐 `docs/references/moonbit-guide-verification.md` G21 行）。
- [x] (Proof) `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn`（根工作区，moon.mod/moon.pkg 内容变更后的回归）exit 0。
- [x] (Fix) 五个 issue 逐个翻为 `exited`（`docs/age-guides/issue-writing.md` 语法）：status 行改 `exited`，body 写一行 disposition `fixed` + 证据指针（本计划路径 + 对应 Phase），冻结记录；ISS-0002 的「需人工裁决」标记注明由 owner 定位裁决 + Phase 1 关闭。进度不镜像回 roadmap。
- [x] (Add) `docs/logs/2026/12-26.md` 追加本计划收口条目（含 record-note 评估结论：无独立 bug note——非产品运行缺陷；lesson 评估在日志内给出结论）。
- [x] (Proof) `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1510-identity-owner-docs-rewrite-plan.md` exit 0（draft-status 提示除外）；`node tools/check-doc-references.mjs` exit 0（issue 文件引用守卫）。

Exit Criteria:

- [x] 根 moon.mod 无未使用依赖；README 标题、嵌套 module 名与 `entropy-cloud` org 一致；`moon check --deny-warn` 与 registry scoped test 实跑通过。
- [x] 五个 issue 全部 `exited` 且各命名一条 terminal disposition + 证据；Owner-doc update：Phase 1–3 已覆盖，本 Phase 无新增 owner doc。
- [x] `docs/logs/` 更新——收口条目落 `docs/logs/2026/12-26.md`。

## Execution

- Executor: exec-x01

## Draft Review Record
- dispatch review #review-20261226-2026-12-26-1510-identity-owner-docs-rewrite-plan-1-b6237ab9 to review-x01
- 2026-12-26：iteration 2，共识 pass #review-20261226-2026-12-26-1510-identity-owner-docs-rewrite-plan-1-b6237ab9
  （独立复核：iteration 1 两个 blocking 项——Phase 3 可执行包枚举含 graphql_exec/http_router_wasm_probe、roadmap 计数 11——均已在现场核对后修正为 4+1 可执行包口径与 10 条 roadmap；ISS-0015 lint 行边界已加注记含 promotion trigger。锚点实测：根 module 名 entropy-cloud/nop-moonbit 与全部 moon.pkg import 已同步、G21 supported、registry 改名爆炸半径为 0，均与本计划陈述一致。）

## Verification

- pass moon-check 20261226-1552-p4 exit=0
- pass moon-check 20261226-1556-p4-registry-scoped exit=0
- pass age-docs 20261226-1602-p3 exit=0
- pass plan-check 20261226-1605-p4 exit=0

Scoped notes: moon-check run 1552-p4 is the root workspace `moon check --deny-warn` (exit 0; full-backend matrix gap owned by the ISS-0001 carrier). moon-check run 1556-p4-registry-scoped is the nested module `examples/registry` `moon update && moon test` (1/1 passed). age-docs run 1602-p3 = `check-doc-references` + `check-doc-timeliness` exit 0; `check-docs-garbled --blocking` exit=1 is the 5 pre-existing heuristic candidates (owned by the 1600-guards plan), zero hits in files touched by this plan — scoped fail, recorded honestly, not chased. plan-check run 1605-p4 = `plan-status --check` receipt integrity PASS with only closure/auditor items outstanding.

## Closure
- dispatch audit #audit-20261226-2026-12-26-1510-identity-owner-docs-rewrite-pla-1-1c053d16 to audit-x01
- accepted #audit-20261226-2026-12-26-1510-identity-owner-docs-rewrite-pla-1-1c053d16 independent closure audit PASS by audit-x01: identity docs describe one product with decidable family-level done definition and non-goals de-conflicted from nop-auth/nop-credential roadmaps; autonomy policy permission face is a plan-first controlled row with sanctioned `autonomy:` slot; baseline docs match live tree (5 executable packages, root moon.mod x-free, registry renamed, README title entropy-cloud); roadmaps README priority section + WI37 line verified; 5 issues exited with frozen dispositions; log entry + record-note assessment present; audited reruns all exit 0 (doc-references, doc-timeliness, garbled --blocking with 5 allowlisted candidates, moon check --deny-warn; plan-status FAIL pre-receipt only, expected).
  - Evidence detail: rerun receipts at 2026-12-26 ~16:1x+08:00 — `check-doc-references` exit 0 (165 active docs), `check-doc-timeliness` exit 0 (64 docs), `check-docs-garbled --blocking` exit 0 (0 likely, 5 recorded allowlist), `moon check --deny-warn` exit 0 (root workspace); scoped honestly recorded: full-backend matrix gap remains owned by the ISS-0001 carrier per plan, and coordinator post-execution adjudications verified to hold (audit records under docs/audits/2026/ staged in git index, garbled gate clean with 5-file allowlist).


## Deferred But Adjudicated

（无 deferred 项。ISS-0027 的根 module 改名 `nop/nop-moonbit` → `entropy-cloud/nop-moonbit` 已在树内完成且 moon.pkg import 全部同步——记录为 already-fixed 并移出范围（不进入本节）；其余范围项全部落在 Phase 1–4。）
