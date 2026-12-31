---
status: active
mission: nop-db-schema-compat
work-item: WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, orm-closure, digest-consistency, age-docs, plan-check]
---

# 2026-12-31-b100-wi7-db-init-orchestration-contract-plan schema/数据初始化与迁移编排可观察契约

> 来源: `docs/roadmaps/nop-db-schema-compat-roadmap.md` WI7（全行实读：schema/数据初始化与迁移编排可观察契约（`nop.orm.init-database-schema` 等平台公开配置键（§4.4 第 2 层）、schema 初始化与 migrate 的顺序/互斥、数据初始化、启动期初始化编排顺序与可观察错误行为；`nop-orm-migration` 分片扩容/机房迁移状态机编排不在本 WI 范围）；Deliverable: 初始化/编排兼容证据 + 报告；deps: WI3 ✓ WI5 ✓——roadmap 6/13，WI7 为下一个 eligible WI）。
> 相关: db-schema WI1–WI6 交付面；nop-boot assembly `service_plane_config_vars`（init-database-schema Boolean BootEager 单键面——只引用零重做）；WI3 `nop.db.migration.*` 键接线；WI6 contract 证据形（MATRIX_NOT_RUN 同源词面/13 real-db 词表/冻结常量/h2 离线链形）。
> Coordinator rulings（2026-12-31，lead）：(1) bare `WI7`；plan-id `b100`（OQ1 确认：hex 步进先例自洽——0xa300+0x700=0xaa00 实证；aa00+0x700=0xb100；实扫无冲突）。(2) 主 checkout 执行（roadmap 先例）；日志 append-only 续用。(3) receipt 语法全集内嵌（pass 行严格语法；proof 行落 Verification 节内单空格文法 compact JSON sorted paths 含计划恰一次；`-uall` 展开；blank-hash 禁；log prose 零字面 hash；**WI6 事故扩展**：payload token 只允许 targeted re.sub、digest 覆盖的 sha-literal 禁入 blanket 集、proof 行恰一空格；commit CLI `-- $FILES` 去重；WI-milestone 勾选时序——coordinator 终快照前 tick WI7 或勾选后重收敛；executor 不勾 roadmap、不翻 plan status）。(4) suite 只读零触碰；Nop 只读（pin 探针产物落 `_tmp/`；真实建库执行 = 宿主/live carrier 不冒充）；ISS-0054 冻结零触碰。(5) 审计者排除 = 本 roadmap WI1–WI6 全部 actor（ndb1–ndb5、mdb6/ndb6 集）+ 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(6) 门禁基线 = WI6 `2672,2615,2617,2677`（additive 漂移按实数对账）。(7) pin 祖先复跑（规划实测 HEAD=cc59fa9a 即 pin 本体；OQ4 存档——委托注 c8bee6e4 与实测不符，以 git rev-parse 实测为准）。(8) **OQ 裁定**：OQ2 证据形落位包 = 评审闭裁（新包 src/init vs 扩展 src/migration，沿 WI6 OQ1 形）；OQ3 = 采纳建议——五键接线与 nop-boot 既有单键面加一条键名/类型逐位同源一致断言（防静默漂移）；OQ5 = 采纳建议——`nop.orm.auto-add-tenant-col` 作为编排链节点投影（AddTenantColInitializer 位置与条件），不单独立键证据形。
> 规划探针（2026-12-31，实探在案，只读；上游实读 HEAD = cc59fa9a 与 pin 一致）：(1) SchemaOwnerArbiter.java——三开关顺序 LinkedHashMap init→auto-upgrade→migrate；显式 owner 不匹配 → ERR_ORM_SCHEMA_OWNER_CONFLICT；缺实现类 → ERR_ORM_SCHEMA_OWNER_MODULE_MISSING；开关判定仅严格字面 "true"（Javadoc 防假冲突）；displayValue null→<unset>。(2) OrmConfigs.java L51–L91 五键（名称/类型/默认值逐项）。(3) orm-defaults.beans.xml L93–L114 编排链（arbiter force-init + ioc:before 双 initializer；schema-init→tenant-col→data-init after 关系）。(4) DataBaseSchemaInitializer——topo 序/table-view 跳过/existsTable 幂等位/index 物化/分片展开。(5) DataInitInitializer——CSV 定位/缺失跳过/空集跳过/sql 名排序。(6) DbMigrationStartupInitializer——startup.enabled 独立门 + enabled/owner 前置断言 + fail-policy CONFIGURATION|MIGRATION_EXECUTION。(7) WI6 contract 可复用面在案。

## Current Baseline

- moon.work 64 成员；db-schema WI1–WI6 ✓；WI3 15 键接线已交付；nop-boot 单键 BootEager 面在案；门禁基线 `2672,2615,2617,2677`。
- 本 WI residue：无 `nop.orm.*` 初始化/owner 仲裁键接线、无 owner 仲裁纯逻辑面、无编排顺序投影、无 schema/data init 算法可观察投影、无启动门投影。

## Goals

- 键接线（§4.4 第 2 层）：五 `nop.orm.*` 键同名同语义（名称/类型/默认值/严格 "true" 字面判定）+ 与 nop-boot 既有单键面同源一致断言（OQ3）+ 非法值拒绝形（复用 nop-config 面）。
- Owner 仲裁可观察契约：三开关推导全组合（0/1/≥2）× 显式 owner 四值 × 不匹配/缺实现错误形 + 参数稳定有序断言 + `<unset>` 词面 + 仲裁先于一切 schema 变更恒等式。
- 编排顺序投影：initializer 链确定性序向量 + 开关组合矩阵 + 迁移启动门（条件/前置断言/fail-policy 分支）——auto-add-tenant-col 作链节点投影（OQ5）。
- schema init / 数据 init 算法可观察面：topo 序/table-view 跳过/existsTable 幂等位/index 物化/分片展开 + CSV 定位/缺失跳过/空集跳过/sql 名排序——宿主注入闭包 + not-run 词面同源引用 + 越界 fail-closed。
- 可观察错误行为向量 + 计数冻结测试族（落位包同包扩展）；README/INV/mbti/owner doc additive 同步。
- 发布要件：四后端全绿 + 新增全绿（RAW）；全树门禁不回退；orm-closure/digest-consistency exit 0；Nop 侧与 suite 零触碰。

## Non-Goals

- `nop-orm-migration` 分片扩容/机房迁移状态机编排（Deferred 裁决登记）。
- 真实建库/数据写入执行（宿主 + parity live）；迁移本体（WI3/WI13）；WI6 证据面重做；新方言/新驱动。
- ISS-0054（冻结）；既有 WI1–WI6 面零重做；nop-boot 零触碰（只读引用）。

## Task Route

- Type: `implementation`（初始化/编排可观察契约 + 证据链 + 计数冻结测试族）
- Owner Docs: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`（对照节 additive 同步）
- Skill Selection Basis: `nop-git` + WI6 先例 + WI3 键接线先例。

## Infrastructure And Config Prereqs

主 checkout 执行；日志 `docs/logs/2026/12-31.md`；live DB 环境变量不设。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dbtool && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `cd modules/nop-dbtool && export PATH="$HOME/.moon/bin:$PATH" && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `orm-closure` | `node nop-compat/tools/check-orm-closure.mjs` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-db-schema-compat/2026-12-31-b100-wi7-db-init-orchestration-contract-plan.md` |

上游 pin 只读 checkout `cc59fa9a…`（探针产物落 `_tmp/`；祖先复跑）。

## Phase 1 — 初始化/编排证据链 + 全树验证

Targets: `modules/nop-dbtool/src/init/**`（OQ2 已闭裁：新包 src/init；src/migration 零触碰）、owner doc、相应 README/INV、本计划

- [ ] Add: 键接线——五键 TypedConfigVar 向量 + 严格 "true" 判定 + nop-boot 同源一致断言（OQ3）+ 拒绝形 + 测试族。
- [ ] Add: owner 仲裁证据形——三开关×显式 owner 全组合错误形向量 + 参数有序断言 + <unset> 词面 + 测试族。
- [ ] Add: 编排顺序投影——确定性序向量 + 开关组合矩阵 + 迁移启动门 fail-policy 分支 + 测试族。
- [ ] Add: schema/data init 算法可观察面——topo/幂等/index/分片展开 + CSV/sql 向量 + not-run 同源引用 + 越界 fail-closed + 测试族。
- [ ] Add: README/INV/mbti/owner doc 同步（additive）。
- [ ] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`check-test-counts.mjs <新基线>` exit 0（自 2672,2615,2617,2677 对账）；orm-closure/digest-consistency/age-docs/plan-check exit 0；Nop 侧与 suite 零触碰（-uall 实证）；pin 祖先复跑通过。

Exit Criteria:

- [ ] 五证据形就位（逐形上游实名锚：OrmConfigs L51–L91 / SchemaOwnerArbiter / orm-defaults.beans.xml L93–L114 / DataBaseSchemaInitializer / DataInitInitializer / DbMigrationStartupInitializer）、开关组合全枚举无静默、计数冻结、全树四后端绿。
- [ ] owner doc 对照节同步或显式记录无需更新。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-31.md`、本计划

- [ ] Follow-up: coordinator 派发独立复审（五证据形逐项 + 守卫复跑 + not-run 词面/唯一 carrier 核查 + ISS-0054/suite/nop-boot 冻结面核查）→ 复审回执；findings 回本计划修复循环直至 pass。
- [ ] Proof: 复审 accepted；payload 不动点双跑复现；`plan-check` exit 0。

Exit Criteria:

- [ ] 复审通过；全树门禁不回退；`plan-check` exit 0。

## Execution

- Executor: <待派>

## Independence Record

- Plan author: mdb7-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（互异、冷启动；排除 ndb1–ndb5 + mdb6/ndb6 集 + 跨 roadmap 在案 actor + 本计划自有 actor）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-b100-wi7-db-init-orchestration-contract-plan-1-3f8c25a1 to ndb7-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-b100-wi7-db-init-orchestration-contract-plan-1-3f8c25a1
  （冷启动独立复审通过：KEY 探针全冷启重推（pin cc59fa9a git rev-parse 自证；五键逐位；arbiter 全语义含两错误码与严格 "true"/<unset>；beans 链/三 initializer/启动门 fail-policy 实读）；OQ1 hex 步进自算空位亲扫；OQ3 依赖方向实证（nop-boot 零引 nop-dbtool，测试域 import 无环）；OQ2 闭裁钉定：**新包 modules/nop-dbtool/src/init/**（主导接线面归属 + WI3 冻结面 diff 卫生 + 零新 module 依赖），迁移启动门投影同落 src/init 兄弟包，src/migration 保持零触碰。非阻塞观察 1 条（executor 取用）：beans.xml 中 data-init 对 tenant-col 的相对序来自 bean 定义序而非显式 ioc:after 边——投影序向量时该边标注 definition-order 非断言边。可翻 active 派发 executor。）

## Verification

（执行后落全键 RAW pass 行 + payload 行；proof line 落本节内，compact JSON sorted paths 含计划文件恰一次。）

## Closure Findings

（占位：复审 findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

（占位：dispatch audit / accepted 回执。）

## Deferred But Adjudicated

### nop-orm-migration 分片扩容/机房迁移状态机编排

- 分类：roadmap 明示另行裁决登记——carrier 归属待 coordinator 专项裁决。
- 需要后续计划：`yes`（裁决后视归属）。

### 真实建库/数据写入执行

- 分类：宿主边界（parity live CI carrier）。
- 需要后续计划：`no`（既有 carrier）。

### ISS-0054 边界

- 分类：`watch-only`（冻结零触碰）。
