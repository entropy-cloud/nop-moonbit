---
audit-rounds: 0
---

# Nop 数据库 Schema/方言/迁移兼容 Roadmap

> 目标：把 ORM 模型投影推进到真实数据库层兼容——在声明的每个方言上生成等价 schema/DDL/迁移可观察结果，并完成固定 pin 全部 162 个内置 `*.orm.xml` 的全量数据库层验收。
> 来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）。
> Owner docs：`docs/architecture/nop-compatibility-scope.md` §4.3/§4.5、`docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`、`docs/architecture/nop-compat-suite.md`。
> 前置：`nop-data-service` 的 `nop-orm-model`/`nop-dbtool`/`nop-dao`，`nop-model-compat` 的 162 ORM 全量清单与模型加载校验，以及 `nop-parity-acceptance` WI1–WI3；真实驱动/连接池/宿主按声明矩阵引入。下列 `deps:` 只写额外能力依赖。
> 执行：计划隔离于 `docs/plans/nop-db-schema-compat/`。

## Work Item Status

### M1 — 方言、DDL 与迁移契约

- [x] WI1 方言注册表 21 项逐项裁决与能力矩阵（13 个 `real-db`、`default`、`es` special-store、`oracle-reverse`、5 个 capability-mixin；每项明确 support/unsupported/host-unavailable 唯一 carrier 与能力位/死标志；能力位/类型映射/关键字与引用/大小写折叠逐字对齐上游 `.dialect.xml`（mysql 与 mysql5.7 双登记差异显式钉定；postgis/h2gis 经 geo-support mixin 组合生效；es special-store 显式 out-of-DDL-scope carrier，不按 DDL 方言验收）) (Owner: `docs/architecture/nop-compatibility-scope.md` §4.5; Deliverable: 方言裁决/能力矩阵 + 寄存器对账证据; deps: nop-data-service WI3, nop-parity-acceptance WI1)
- [x] WI2 DDL 生成与 schema 语义兼容（表/列/类型映射/长度精度/时区/UUID/BOOLEAN/CLOB/JSON、geo/spatial 列类型（postgis/h2gis）、主键/外键/唯一/非空/默认值/索引/sequence/identity 自增策略按方言、约束/索引命名、继承/多租户/分表展开、唯一约束/索引物化、DDL 顺序/幂等、`useless-diff` 过滤与 type-change 响亮处理） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: DDL/schema 兼容扩展 + 规范化 schema 对照证据; deps: nop-data-service WI3, nop-data-service WI4, WI1)
- [x] WI3 迁移生成与执行语义兼容（`gen-migration` old→new 差分、`migration.xml` schema/内容、changeset 顺序/version comparator、`migrate/plan/validate` 的 `--locations`/query-space 参数与 `nop.db.migration.*` 公开配置键（§4.4 第 2 层平台公开变量）、迁移历史表、失败错误行为、真实建库后规范化 schema 对照；按 `drivers/cli/db-migration.md` §b.2 `cli.migrate.h2` 通道契约扩展，H2 以外真实方言 migrate 可观察 case 由 WI5/WI7 的 live carrier 承载) (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: 迁移兼容证据 + `db-migration` driver 对照; deps: WI2, nop-data-service WI4)
- [x] WI4 `nop-dbtool` 外部契约与 reverse-db 边界（元信息探测/表结构比较/同步 DDL/diff/`useless-diff`/type-change 外部输出；reverse-db 工具边界与 `oracle-reverse` reverse-helper 方言的不支持项显式拒绝） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: `nop-dbtool` 外部契约扩展 + 证据; deps: WI2, nop-data-service WI4)

### M2 — 真实数据库与全量 ORM 门槛

- [x] WI5 真实数据库驱动与 live 宿主兼容（H2/PostgreSQL/MySQL/MariaDB/Oracle/MSSQL/DM/DB2/DuckDB/TDengine/PostGIS/H2GIS 的连接/事务/连接池/TLS/宿主边界；按需驱动 module 以 module map §6.3 注为规划名来源；每个声明方言的真实 schema/DDL/迁移对照；缺宿主按 `not-run(host-unavailable)` 登记，live CI carrier 由 nop-parity-acceptance WI7 提供、本 WI 消费不反向依赖） (Owner: `docs/architecture/nop-compatibility-scope.md` §4.3/§4.5; Deliverable: real-db 兼容矩阵 + 各声明方言 live schema 对照证据; deps: WI3, WI4)
- [x] WI6 162 个内置 ORM 全量数据库层 schema/DDL 验收（设计见 docs/architecture/nop-compatibility-work-slicing.md §3.1） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §3.1; Deliverable: 162 ORM 全量 schema/DDL 证据链 + 套件报告; deps: WI2, WI3, WI5, nop-model-compat WI2, nop-parity-acceptance WI3)
- [ ] WI7 schema/数据初始化与迁移编排可观察契约（`nop.orm.init-database-schema` 等平台公开配置键（§4.4 第 2 层）、schema 初始化与 migrate 的顺序/互斥、数据初始化、启动期初始化编排顺序与可观察错误行为；`nop-orm-migration` 分片扩容/机房迁移状态机编排不在本 WI 范围，其兼容归属另行裁决登记) (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: 初始化/编排兼容证据 + 报告; deps: WI3, WI5)
- [ ] WI13 162 个内置 ORM 全量 gen-migration/migrate 可观察验收（设计见 docs/architecture/nop-compatibility-work-slicing.md §3.2） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §3.2; Deliverable: 162 ORM 全量迁移可观察证据链 + 套件报告; deps: WI6, WI5, nop-model-compat WI2, nop-parity-acceptance WI3)

### M3 — 审核与修复

- [ ] WI8 独立深度审核（方言/DDL/迁移/驱动/162 ORM 全量门槛交付）：冷启动独立审计者复核 schema 双向等价、规范化比较、全量清单无漏项、`not-run` 理由合法性、carrier 唯一性与后端矩阵；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI13)
- [ ] WI9 按深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI8)
- [ ] WI10 独立开放式审核：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对抗式审查弱证明、宿主冒充、规范化比较漏洞与全量门槛规避；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI9)
- [ ] WI11 按开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)

### M4 — 经验沉淀与代码清理

- [ ] WI12 复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI11)

## Framework / Platform Reuse

- `nop-data-service` 的 `nop-orm-model`/`nop-dbtool`/`nop-dao` 与 `nop-moonbit` 既有 EQL/DDL 投影；`nop-model-compat` 的全量内置模型清单/加载校验。
- `nop-compat/suite/inventories/nop-builtin-models.json`（固定 pin、162 ORM、21 项 `dialectRegistry`）与 `cli:db-migration` 173 个既有 cases；`drivers/cli/db-migration.md` §b.1/§b.2 通道契约（`cli.genmigration`/`cli.migrate.h2`）与 `nop-compat/tools/{gen-orm-cases,check-inventory,check-digest-consistency}.mjs` 守卫工具。
- 已交付真实驱动/连接池（`nop-postgres` 与 `moonbit-community/postgres` 等按声明矩阵）；宿主 JDBC/数据库服务按 carrier 接入，不重造数据库引擎。
- Nop 上游固定 pin 源码/文档/record 作为 dialect/DDL/迁移 oracle；MoonBit 工具链与既有文档门禁脚本。

## Current Baseline

- `dialectRegistry` 共 21 项：13 个 `real-db`（db2/dm/duckdb/h2/h2gis/mariadb/mssql/mysql/mysql5.7/oracle/postgis/postgresql/tdengine）、`default`、`es` special-store、`oracle-reverse` reverse-helper、5 个 capability-mixin（geo-support/test-interval-literal/test-nulls-features/test-window-features/window-expr-support）。
- 套件 `cli:db-migration` 173 cases 覆盖每个内置 ORM 的 gen-migration 投影与 1 个 `h2-migrate-observable` 真实 JDBC 可观察 case；H2 以外没有真实 migrate 可观察 case。上游方言能力以 18 个 `.dialect.xml` 为实现载体，注册表 21 项另含 `default`/`es`/`oracle-reverse` 与 5 个 capability-mixin 分类项。
- `support-matrix.json` 所有 surface 仍 `not-run(missing-capability)`；生成 SQL 文本相似或自写模型单测不构成数据库层兼容。
- 数据库层兼容门槛以 `docs/architecture/nop-compatibility-scope.md` §4.5/§7 为唯一 owner；不能以局部能力宣称数据库兼容。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 方言、DDL 与迁移契约"] --> M2["M2 真实数据库与全量 ORM 门槛"]
  M2 --> M3["M3 审核与修复"]
  M3 --> M4["M4 经验沉淀与代码清理"]
```

## Cross-Cutting

- **数据库层全量硬门槛**：固定 pin 全部内置 `*.orm.xml` 与引用资源全量加载/校验，并在每个声明方言生成等价 schema/DDL/迁移可观察结果；缺失宿主按 `not-run(host-unavailable)` 报告，不能记为通过。
- **规范化比较**：实际建库后的规范化 schema 与迁移结果对照为准，不仅凭 SQL 文本相似；生成错误/不支持项必须响亮并带唯一 carrier。
- **公开配置键（§4.4 第 2 层）**：`nop.orm.init-database-schema`、`nop.db.migration.*`、`nop.datasource.jdbc-url` 等数据库面公开配置键同名同语义，不得静默改名；部署具体取值只是 case 输入。
- **special-store 边界**：`es` special-store 与 capability-mixin 方言不按 DDL/migrate 方言验收，裁决归属唯一 carrier；`tdengine`/geo 方言按 real-db 口径验收。
- **digest-consistency 常设门禁**：任何触及 suite digest / inventory pin / canonical 分支事实的 plan，verify 清单必须含 `nop-compat/tools/check-digest-consistency.mjs`（nop-compat-suite §7 常设约定）。
- **宿主边界**：数据库服务/连接池/TLS/JDBC 属宿主；可用性按独立 CI carrier 记录，不把宿主不可用记为兼容失败，也不把未运行冒充通过。
- **套件单向 oracle**：`nop-compat/suite/` 固定只读；扩容/换钉由 `nop-parity-acceptance` 与 Nop 侧流程承载。
- **审核与修复**：独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复；findings 单一 carrier。
- **完成收口**：最后 WI 先沉淀经验再做行为保持清理；需行为变更的问题另立 WI/issue。

## Deep Audit Record
