---
audit-rounds: 0
---

# Nop ORM 运行时与查询兼容 Roadmap

> 目标：在既有 ORM 模型投影/EQL/QueryBean 子集之上补齐 Nop ORM 的完整外部可观察语义（实体状态机/session/关系/事务/租户/逻辑删除/分片/EQL 全语法/DQL），使固定版本 `nop-compat` 套件对应 active cases 通过。
> 来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）。
> Owner docs：`docs/architecture/nop-compatibility-scope.md` §4.1/§4.5、`docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`、`docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`。
> 前置：`nop-data-service` 的 `nop-eql`/`nop-dao`/`nop-orm-model`/`nop-query`/`nop-dbtool`，`nop-first-batch` 的 `nop-eql`，以及 `nop-parity-acceptance` WI1–WI3。下列 `deps:` 只写额外能力依赖。
> 执行：计划隔离于 `docs/plans/nop-orm-compat/`。

## Work Item Status

### M1 — ORM 模型语义与运行时

- [x] WI1 ORM 模型语义扩展兼容（`stdSqlType`↔`stdDataType` 映射/别名/UUID/时区/domain、主键策略、to-one/to-many 与显示路径、alias/kvTable、`enc` 加密辅助列、masked、JSON 组件、dict、唯一约束/索引物化、继承/多租户/分表模型语义边界） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: ORM 模型语义扩展 + 兼容证据; deps: nop-data-service WI3, nop-parity-acceptance WI1)
- [x] WI2 实体状态机/session/关系读取兼容（7 状态 `TRANSIENT/SAVING/PROXY/MANAGED/MISSING/DELETING/DELETED`、identity map、`load` vs `get`、代理占位、flush/detach/evict、flush 写序（insert/update/delete 派发顺序）与 `MISSING` 装载失败的错误投影、关系懒加载与持久化） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: ORM session/状态机实现扩展 + 兼容证据; deps: nop-data-service WI1, nop-data-service WI3, nop-parity-acceptance WI1)
- [x] WI3 ORM CRUD/查询与拦截器链兼容（get/save/update/delete/findPage/findList/findFirst/updateByQuery/deleteByQuery、批量参数上限、version 乐观锁冲突错误投影、级联保存/删除的派发顺序与孤儿处理、dirty check 最小更新集（UPDATE 仅含变更列）、pre/post Save/Update/Delete/Load/Flush 显式拦截器（含 XPL 配置形态）、实体校验/扩展点；已接受交付范围限于 CRUD/查询与拦截器逻辑面，不含 WI2 的 session/实体状态机与懒加载行为——该范围仍归 WI2，并由后续运行时 WI 消费） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: ORM CRUD/查询兼容实现 + 证据; deps: nop-parity-acceptance WI1)
- [x] WI4 事务与读写分离兼容（`with_tx`/mutation 默认事务/rollback/afterCommit/REQUIRES_NEW/`@SingleSession`、只读路由/fail-safe、连接与会话生命周期可观察副作用） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: ORM 事务/读写路由兼容证据; deps: WI2, nop-data-service WI1, nop-parity-acceptance WI1)
- [x] WI5 多租户/逻辑删除/分片兼容（租户自动过滤/填充/临时切换/跳过/跨租户保护/缓存与 VFS 隔离；`delVersion`/`deleted` 自动初始化、删除转 UPDATE、查询过滤、实体状态、`CrudBizModel` 内置操作与绕过/`findLogicalDeleted`；分片路由/缺分片键 fail-fast/fanout 归并/事务一致性/DDL N 表展开（DDL 展开语义消费 `nop-db-schema-compat` WI2，不重复交付）） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: 多租户/逻辑删除/分片兼容证据; deps: WI3, WI4, nop-db-schema-compat WI2, nop-parity-acceptance WI1)

### M2 — EQL、DQL、缓存与扩展边界

- [x] WI6 EQL 全语法与语义兼容（九查询语义族交付在案：词法/语法/实体属性导航自动 LEFT JOIN、窗口/LATERAL/CROSS-RIGHT-FULL JOIN/`FROM (VALUES ...)`/INTERVAL/子查询/分析函数、SQL-92 标准函数与日期时间族、NULL 三值谓词、ROWNUM Oracle 形、`FETCH FIRST`/`OFFSET..FETCH NEXT`、`NULLS FIRST/LAST`、IN 列表门禁、AST 改写管线、`<sql>/<eql>/<query>` 执行路径（权威口径 `modules/nop-eql/README.mbt.md`）；未实现未延期 → ISS-0058：`AT TIME ZONE`、CAST/UUID/collate 拒绝、方言死标志——WI13 OA-4 勘误收窄：原「方言能力位与死标志」中能力位半件已随 nop-eql `semantic.mbt` `Capability` 三方言位（OFFSET..FETCH/ROWNUM/NULLS ORDER）交付，仅方言死标志单件未实现未延期；延期登记 → ISS-0058（环形/WI8 零提及 carrier 注销）：`ROLLUP/CUBE/GROUPING` 族、`upsert`/`returning`、DML 别名归一化、`FOR UPDATE NOWAIT/SKIP LOCKED` 变体、可检索加密改写） (Owner: `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`; Deliverable: EQL 兼容实现/扩展 + 全量 driver 证据; deps: nop-first-batch WI5, nop-data-service WI1, nop-parity-acceptance WI1)
- [x] WI7 DQL/QueryBean 兼容（QueryBean 模型、`sql-lib.xml` `<query>`、CrudBizModel 路径、`<sql>`/`<eql>` sql-lib 参数绑定与结果映射（实体/列投影/Map 返回）、主子表拆分/透传属性精确清单/维度推断、主查询分页优化与 count 优化、Hash Join 合并、IN 分片、NULL 保留、重复字段名错误、不支持字段属性错误、`existsByQuery` 只判主查询、`timeout`/`distinct`/`disableLogicalDelete` 边界、Filter TreeBean 操作） (Owner: `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`; Deliverable: QueryBean/DQL 兼容证据 + `nop-query` 扩展; deps: WI6, nop-data-service WI2, nop-parity-acceptance WI1)
- [x] WI8 ORM 扩展模型与端到端竖切片兼容（`DynamicOrmEntity`、计算/component/view/domain 支持边界、自定义实体/DAO/方言扩展点；ORM 运行时读/写/事务/租户→真实或桥接 DB 的端到端可观察结果） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: ORM 扩展兼容证据 + 竖切片示例/报告; deps: WI3, WI4, WI5, nop-parity-acceptance WI1)
- [x] WI9 ORM 缓存与失效语义兼容（实体/关联二级缓存 region 与键形态、读写穿透与命中行为、更新/删除触发的失效与事件投影、与多租户隔离及逻辑删除的交互、批量操作后的缓存一致性；宿主分布式缓存边界显式登记） (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; Deliverable: ORM 缓存兼容实现/扩展 + 证据; deps: WI3, WI5, nop-parity-acceptance WI1)

### M3 — 审核与修复

- [x] WI10 独立深度审核（ORM 运行时/EQL/DQL/缓存/扩展竖切片交付）：冷启动独立审计者复核语义保真、显式扩展偏离、无反射约束、错误谱系、后端矩阵与证据口径；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI8, WI9)
- [x] WI11 按深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)
- [x] WI12 独立开放式审核：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对抗式审查隐藏语义漂移、弱证明与边界冒充；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI11)
- [x] WI13 按开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI12)

### M4 — 经验沉淀与代码清理

- [ ] WI14 复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI13)

## Framework / Platform Reuse

- `nop-data-service` 的 `nop-eql`/`nop-dao`/`nop-orm-model`/`nop-query`/`nop-dbtool` 投影层与 `nop-biz`/`nop-auth` 服务层；`nop-first-batch` 的 `nop-eql` 基础。
- `nop-compat` 套件 runner/driver 契约与固定只读语料；Nop 上游固定 pin 的 ORM/EQL/QueryBean 文档与源码只读 oracle。
- `modules/nop-cache` 的契约/本地/分层缓存能力（kernel-runtime M1-WI3 已交付）作为 ORM 缓存语义的复用基座；分布式失效广播为宿主边界。
- Nop 内置 162 个 `*.orm.xml` 与引用模型资源（由 `nop-model-compat` 全量清单与加载校验承载，本 roadmap 消费其语义结果）。
- MoonBit 工具链与既有文档门禁脚本；真实数据库/驱动宿主由 `nop-db-schema-compat` 承载。

## Current Baseline

- 现有 `nop-orm-model` 仅 ORM 模型/DDL 投影，无完整 ORM 运行时/session/二级缓存；`nop-dao` 无生产 Driver；`nop-eql`/`nop-query` 仅子集；`nop-biz` 的 CrudBiz 经 `BizStore` 注入，非完整 Nop ORM 语义。
- 当前套件 220 active cases 无 ORM 运行时/EQL 全语法专门 case；`storage` 5 cases 只覆盖 `NopAuthUser` 写序列与约束拒绝，无确定性 TreeBean 过滤。
- `support-matrix.json` 各 surface 仍 `not-run(missing-capability)`；内部单测与示例不构成兼容证据。
- 兼容范围与验收口径以 `docs/architecture/nop-compatibility-scope.md` §4.1/§4.5/§7 与 `nop-compatibility-and-parity-testing.md` 为准。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 ORM 模型语义与运行时"] --> M2["M2 EQL、DQL、缓存与扩展边界"]
  M2 --> M3["M3 审核与修复"]
  M3 --> M4["M4 经验沉淀与代码清理"]
```

## Cross-Cutting

- **外部边界限定**：只测 ORM/EQL/DQL 外部可观察行为（模型语义、状态变化、SQL/DDL 外部结果、错误码/参数）；不测实体类/DAO 类/内部 session 实现。
- **值与错误单一谱系**：沿用 `nop-core`/`nop-eql` 的 `Value`/`SqlDesc`/错误模型，不引入第二套同名模型；值参数绑定，不拼 SQL 文本。
- **显式扩展偏离**：与上游实现有意的偏离（例如同步 vs 异步、显式注册表替代反射）必须在 module README/owner doc 登记并说明外部可观察影响。
- **套件单向 oracle**：`nop-compat/suite/` 固定只读；扩容/换钉由 `nop-parity-acceptance` 与 Nop 侧流程承载。
- **审核与修复**：独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复；findings 单一 carrier。
- **完成收口**：最后 WI 先沉淀经验再做行为保持清理；需行为变更的问题另立 WI/issue。
- **EQL 编译期注入权威面裁定（WI13 OA-1，混合路线）**：编译期默认过滤（租户 eq + 逻辑删除 flag + 固定 filter）+ ShardMarkerInjector 表标记注入的本体层 = 上游 nop-orm-eql 模型感知编译层（`EqlTransformVisitor.collectDefaultEntityFilter` L454-470 + join 主表注入 L517-520；`EqlCompiler` L106 `ShardMarkerInjector.inject`，checkout 实 HEAD `c8bee6e4`）；port 对应面 = nop-dao compile_sql 编译缝（租户 eq 注入 + flag 过滤已交付，WI13）。勘误：旧「编译期注入归 WI6/WI7」表述的载体路由目标不存在，注销。双轨处置：已交付 = nop-dao 编译缝最小交付；残余面（一般 EQL AST join/子查询 where 注入、ShardMarkerInjector 表标记改写、fanout 归并引擎资格面 SELECT-only/ROW_LIMIT）→ ISS-0059 唯一登记。

## Deep Audit Record
- 2026-12-31：deep-audit morm10-wi10-deep-1 by morm10-deep-auditor findings=2: F-1 P1 roadmap WI6 行 EQL 范围超载（AT TIME ZONE/CAST/UUID/collate 拒绝/方言死标志零实现零登记 + ROLLUP 族/upsert/FOR UPDATE 四项延期环形 carrier WI6↔WI7 + 可搜索加密 WI8 零提及）→ WI11（需 roadmap-face 勘误授权）；F-2 P3 测试块计数叙述 127/12 vs 实测 128/13 → WI11；verdict findings（P0 0 / P1 1 未裁决 / P3 1）；运行时/EQL 交付面/DQL/缓存/竖切片/错误谱系/无反射/四后端矩阵全 verified；报告 docs/audits/2026/2026-12-31-orm-compat-wi10-deep-audit.md（审计者独立实跑四后端 + 上游锚 pin 抽验吻合 + 错误谱系 12/12 实读；报告冻结。）
- 2026-12-31：erratum WI11 by morm11-executor：F-1 roadmap-face 勘误落位——WI6 行叙述面收窄为九族交付口径，三件（AT TIME ZONE / CAST-UUID-collate 拒绝 / 方言能力位与死标志）行内改注「未实现未延期 → ISS-0058」，五件（ROLLUP/CUBE/GROUPING 族 / upsert-returning / DML 别名归一化 / FOR UPDATE NOWAIT-SKIP LOCKED 变体 / 可检索加密改写）行内改注「延期登记 → ISS-0058（环形/WI8 零提及 carrier 注销）」；冻结报告 F-1（docs/audits/2026/2026-12-31-orm-compat-wi10-deep-audit.md）在案，WI6 行原宣称面注销的唯一登记面 = docs/issues/ISS-0058-eql-syntax-residual-gap.md；范围宣称权威面 = 九族交付 ∪ ISS-0058 登记。
- 2026-12-31：open-audit morm12-wi12-open-1 by morm12-open-auditor findings=7: OA-1 P1 EQL 编译期租户/逻辑删除过滤+ShardMarkerInjector 路由已关闭 WI6/WI7 零交付零登记（上游 GenSqlHelper 自动注入，port 零注入）→ WI13；OA-2 P1 FANOUT 空分片集静默降级单逻辑表 vs 上游 ERR_ORM_SHARD_FANOUT_NOT_SUPPORT fail-closed → WI13；OA-3 P1 读写路由单冷却槽/无阈值无时间半开/冷却回落写库三重漂移 → WI13；OA-4 P2 ISS-0058(a)3 误标已交付 Capability 位 → WI13；OA-5 P2 nop-eql README L40 Deferred 未随勘误级联 → WI13；OA-6/OA-7 P3 边界测试自证+死分支占位 → watch-only/无 carrier；verdict needs revision（P0 0 / P1 3 未裁定 / P2 2 / P3 2）；报告 docs/audits/2026/2026-12-31-orm-compat-wi12-open-audit.md（审计者独立实读上游 pin + 四后端门禁面抽查 + 报告冻结。）
- 2026-12-31：erratum WI13 by morm13-executor：OA-1 权威面裁定落 Cross-Cutting（本体层 = nop-orm-eql 模型感知编译层；port 对应 = nop-dao compile_sql 编译缝；「归 WI6/WI7」勘误注销 + 双轨处置 + ISS-0059 指针）；OA-4 同源收窄——WI6 行「方言能力位与死标志」勘误为「方言死标志」单件（能力位半件已交付锚 nop-eql `semantic.mbt` L43-74 `Capability` 三方言位），本 erratum 行与 WI6 行同源收窄，ISS-0058 (a)3 同步；OA-2/OA-3 行为面修复（shard 空全集 fail-closed + 读写路由五谓词）与 OA-1 编译缝租户注入交付锚见各包头注/README 与 WI13 计划。
