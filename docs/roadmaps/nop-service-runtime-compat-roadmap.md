---
audit-rounds: 0
---

# Nop 服务运行时与 BizModel/权限兼容 Roadmap

> 目标：把既有可移植 `nop-biz`/`nop-auth`/`nop-ioc`/`nop-config` 投影推进到端到端服务运行时外部契约：装配/启动、BizModel 执行模型、三层权限、租户/事务/错误映射可观察一致。
> 来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）。
> Owner docs：`docs/architecture/nop-compatibility-scope.md` §4.1/§4.4、`docs/moonbit-guide/05-nop-platform/service-framework.md`、`docs/moonbit-guide/05-nop-platform/network-and-protocols.md`、`docs/moonbit-guide/05-nop-platform/concurrency-and-transactions.md`、`docs/moonbit-guide/05-nop-platform/resources-and-cache.md`；测试/验收口径：`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`。
> 与 `nop-api-compat` 的分工：协议入口信封/operationName/HTTP 状态与序列化映射归 `nop-api-compat`；本 roadmap 承载其下的运行时语义——装配/启动、BizModel 执行、三层权限判定、租户/事务副作用、错误模型/i18n 与服务级缓存。同一套件 case 的断言两侧共享，不定义第二套期望。
> 前置：`nop-kernel-runtime` 的 `nop-ioc`/`nop-config`/`nop-boot`/`nop-plugin`/`nop-vfs`，`nop-data-service` 的 `nop-biz`/`nop-auth`/`nop-rpc`，以及 `nop-parity-acceptance` WI1–WI3。下列 `deps:` 只写额外能力依赖。
> 执行：计划隔离于 `docs/plans/nop-service-runtime-compat/`。

## Work Item Status

### M1 — 装配与 BizModel 执行语义

- [x] WI1 运行时装配/启动与 ServiceContext 传播兼容（IoC 显式注册表/bean 作用域与生命周期、config/profile 与平台公开服务面配置键的默认/覆盖/非法值拒绝语义（§4.4 第 2 层）、VFS/xdef/BizModel/auth/ORM/GraphQL/REST/RPC 端到端装配；启动/关闭外部可观察行为与 boot-fail 错误签名；user/tenant/txn/attrs 透传与插件边界） (Owner: `docs/moonbit-guide/05-nop-platform/kernel-core.md`; Deliverable: 运行时装配兼容层 + 启动/传播证据; deps: nop-kernel-runtime WI2, nop-kernel-runtime WI13, nop-kernel-runtime WI21, nop-kernel-runtime WI22, nop-kernel-runtime WI24, nop-data-service WI9, nop-parity-acceptance WI1)
- [x] WI2 BizModel 执行语义兼容（`@BizQuery`/`@BizMutation`/`@BizAction`、`I*Biz` 同步、`CrudBizModel` 标准方法与自定义方法/重名约束、1–5 参数与 `@RequestBean`、实体/DTO/`@DataBean` 返回、`@BizLoader` 含 `autoCreateField`/`@LazyLoad`/auth、`bo:` 动作、`{bizObj}__{method}` operationName 体系、xmeta/xbiz 驱动的动态与静态 BizObject 注册及解析序、xmeta 可见字段/selection 裁剪、dict `_label`、`@query:` 机制） (Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`; Deliverable: BizModel 兼容扩展 + 驱动证据; deps: nop-data-service WI9, nop-model-compat WI4, nop-model-compat WI5, nop-parity-acceptance WI1)

### M2 — 认证、权限与横向契约

- [x] WI3 路径认证与登录/会话外部契约（`publicPaths` → `loginUrl` → `authPaths` → `defaultPublic` 判定序与通配、登录/静态/文件/健康路径；Bearer/JWT claims/refresh token、密码策略、MFA/两阶段/扫码登录按声明支持面；`nop.auth.service-public` 等认证开关配置键的显式覆盖行为；密码学/JWT 签发/SSO 宿主安全域边界显式登记） (Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`; Deliverable: 路径认证/登录契约兼容证据 + 宿主边界声明; deps: nop-data-service WI10, nop-parity-acceptance WI1)
- [ ] WI4 操作权限与数据权限兼容（`action-auth.xml` roleId 匹配/隐式 `ROLE_USER`/admin skip 配置/`nop.auth.enable-action-auth` 开关缺省与显式覆盖/未登记与空集 fail-closed；`data-auth.xml` roleAuth priority/obj 未登记放行/无数据权限错误/数据库驱动权限；内置 action-auth/data-auth 模型资源全量对账） (Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`; Deliverable: 操作/数据权限兼容证据 + model 覆盖; deps: WI3, nop-data-service WI10, nop-parity-acceptance WI1)
- [ ] WI5 错误模型、错误码、i18n/locale 与响应映射兼容（`NopException`/`ErrorCode`/稳定参数/i18n 消息键与 locale 解析（i18n 资源经 VFS 加载）、错误分类/HTTP 状态映射、错误 envelope 字段与错误码；错误 prose 不作为契约） (Owner: `docs/moonbit-guide/05-nop-platform/kernel-core.md`; Deliverable: 错误模型/映射兼容层 + 证据; deps: nop-first-batch WI4, nop-kernel-runtime WI1, nop-kernel-runtime WI2, nop-parity-acceptance WI1)
- [ ] WI6 服务层租户/逻辑删除/事务副作用与幂等契约（ServiceContext 携带的租户/事务传播、mutation 默认事务/rollback/afterCommit/REQUIRES_NEW/`@SingleSession` 的可观察副作用、version 乐观锁冲突的对外错误投影、幂等与并发冲突、服务级缓存隔离与监听扩展点） (Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`; Deliverable: 服务层横向契约兼容证据; deps: WI1, WI2, nop-orm-compat WI4, nop-orm-compat WI5, nop-parity-acceptance WI1)
- [ ] WI7 服务运行时端到端竖切片兼容（登录→路径/操作/数据权限→BizModel CRUD/动作→ORM 事务/租户→错误响应 envelope 的运行时语义全链；传输层宿主/进程隔离证据消费 `nop-api-compat` WI9，不重复线级验收；与 HTTP/GraphQL/REST/RPC 入口对接；dual-scheduler 互斥期间按「HTTP 进程 + DB 进程经 IPC/HTTP 桥接」进程隔离形态验收） (Owner: `docs/architecture/nop-compatibility-scope.md` §4.1; Deliverable: 端到端竖切片兼容证据与报告; deps: WI2, WI3, WI4, WI5, WI6, nop-api-compat WI9, nop-data-service WI19)

### M3 — 审核与修复

- [ ] WI8 独立深度审核（装配/BizModel/权限/错误/横向契约/竖切片交付）：冷启动独立审计者复核边界不泄漏、ServiceContext 传播、fail-closed 语义、宿主安全域分离与后端矩阵；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7)
- [ ] WI9 按深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI8)
- [ ] WI10 独立开放式审核：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对抗式审查弱证明、宿主冒充、权限绕过与隐藏默认放行；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI9)
- [ ] WI11 按开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)

### M4 — 经验沉淀与代码清理

- [ ] WI12 复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI11)

## Framework / Platform Reuse

- `nop-data-service` 的 `nop-biz`/`nop-auth`/`nop-rpc` 与 `nop-kernel-runtime` 的 `nop-ioc`/`nop-config`/`nop-boot`/`nop-vfs`/`nop-plugin`/`nop-serialization`。
- `nop-compat` 套件 v1.0.0 的认证/错误 envelope/HTTP 状态与 `graphql`/`http`/`rpc` 既有 driver 契约；Nop 上游固定 pin 的服务框架/权限/多租户/逻辑删除文档与源码只读 oracle。
- MoonBit 工具链与既有文档门禁脚本；真实 HTTP/JWT/SSO/UI 宿主属宿主边界（不重造浏览器/密码学库）。

## Current Baseline

- `nop-biz` 覆盖 `ServiceContext`/BizModel 基础/CrudBiz 五方法/装饰器/`with_tx`，但 GraphQL/xmeta/`@RequestBean`/`@BizLoader`/RPC 接入面与完整 BizModel 语义尚未接线；`nop-auth` 覆盖路径/操作/数据权限判定纯函数与若干投影偏离（admin-skip 配置改显式参数等）。
- `nop-rpc` 覆盖 `/px/` 路径与白名单/op 形态校验、header 捕获/传播常量与 RPC 注册表；传输/发现/网关/Token 签发属宿主边界。
- 当前套件 `graphql` 8 / `http` 9 / `rpc:jsonrpc` 5 / `storage:entity-storage` 5（写序列/唯一键/mandatory/dict/密码策略）/ `config:bootstrap` 4（覆盖优先级/env 映射/非法值 boot-fail）cases 仅覆盖极少请求/错误/写面场景，`/px/` 单服务不可达（`not-run(host-unavailable)`），无完整登录→权限→事务端到端 active case；`xbiz-active-findpage` 已有 graphql/http 双入口 case，但操作/数据权限拒绝、租户、事务回滚面均无 active case。
- `support-matrix.json` 各 surface 仍 `not-run(missing-capability)`；既有 module 单测与 examples 不构成兼容证据。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 装配与 BizModel 执行语义"] --> M2["M2 认证、权限与横向契约"]
  M2 --> M3["M3 审核与修复"]
  M3 --> M4["M4 经验沉淀与代码清理"]
```

## Cross-Cutting

- **外部边界限定**：只测服务入口可观察结果（请求/响应、权限拒绝、事务提交回滚、错误 envelope/状态）；不测 BizModel/Controller 类层次、IoC API 或内部引擎接口。
- **宿主安全域分离**：真实 JWT 签发/密码学/SSO/MFA 宿主、UI 渲染、日志监控后端不自动成为兼容义务；声明支持时按 owner doc 明确外部契约，否则登记 carrier。
- **权限 fail-closed**：未登记/空集/跨租户/空配置的默认行为必须按 Nop 语义显式验证，不得静默放行。
- **套件单向 oracle**：`nop-compat/suite/` 固定只读；本 roadmap WIs 消费既有 active cases 并在交付时同步为对应能力补 case——扩容/换钉/新增 expected 由 `nop-parity-acceptance`（WI4/WI5）与 Nop 侧流程承载，不在本仓改 suite/expected；无 active case 的能力按缺口登记 carrier，不得视为通过。
- **与 `nop-api-compat` 断言共享**：同一套件 case 的请求/期望两侧共用，本 roadmap 只补运行时语义断言（权限结果、事务副作用、租户隔离、错误码），不复刻入口信封比较面。
- **审核与修复**：独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复；findings 单一 carrier。
- **完成收口**：最后 WI 先沉淀经验再做行为保持清理；需行为变更的问题另立 WI/issue。

## Deep Audit Record
