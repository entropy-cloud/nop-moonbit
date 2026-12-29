---
audit-rounds: 0
---

# Nop 外部 API 协议与 HTTP 宿主兼容 Roadmap

> 目标：让 Nop 的全部声明对外调用入口——GraphQL `/graphql`、REST `/r/` 与 `/p/`、JSON-RPC `/jsonrpc`、分布式 RPC 代理 `/px/`、typed RPC 及 HTTP 宿主——在请求/响应/错误/鉴权/事务副作用上可观察一致，并通过固定版本套件的适用 active cases。
> 来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）。
> Owner docs：`docs/architecture/nop-compatibility-scope.md` §4.1、`docs/moonbit-guide/05-nop-platform/network-and-protocols.md`、`docs/moonbit-guide/05-nop-platform/service-framework.md`、`docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`。
> 前置：`nop-data-service` 的 `nop-biz`/`nop-auth`/`nop-rpc`/`nop-dao`/`nop-query`、`nop-first-batch` 的 `nop-graphql-schema`/`nop-graphql-exec`/`nop-postgres`、`nop-service-runtime-compat` 的运行时装配/BizModel/权限/错误契约、`nop-orm-compat`，以及 `nop-parity-acceptance` WI1–WI3。下列 `deps:` 只写额外能力依赖。
> 执行：计划隔离于 `docs/plans/nop-api-compat/`。

## Work Item Status

### M1 — GraphQL

- [x] WI1 GraphQL schema 与 introspection 外部契约兼容（可见类型/字段/参数/枚举/非空/列表修饰、`__schema`/`__type` introspection 与配置门禁、schema 可见性裁剪、白名单外 schema 构造（union/interface/`input` 定义/自定义 scalar/directive 定义/显式 `schema{}` 根）按支持子集声明显式拒绝、builtin 类型边界（`__typename` 非 Nop 系统对象、`unknown-builtin-type`）） (Owner: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`; Deliverable: GraphQL schema/introspection 兼容证据 + `nop-graphql-exec` 扩展; deps: nop-first-batch WI9, nop-first-batch WI16, nop-service-runtime-compat WI2, nop-parity-acceptance WI1)
- [x] WI2 GraphQL 请求解析/校验/执行语义兼容（operationName、query/mutation（mutation 串行执行的可观察序）、变量/defaults/coercion、别名、命名 fragment 与变量校验、inline fragment 显式拒绝、`@skip`/`@include`/`@Exclude`、selection/嵌套关系/filter/order/分页/聚合、dict `_label`；响应 data/errors/extensions、`nop-error-code`/`nop-status`/locations、字段错误路径与 non-null 传播） (Owner: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`; Deliverable: GraphQL 执行兼容扩展 + `graphql` driver 全量证据; deps: WI1, nop-orm-compat WI3, nop-orm-compat WI7)
- [ ] WI3 GraphQL 鉴权/租户/事务副作用与订阅边界兼容（认证/操作/数据权限结果、mutation 事务提交回滚、租户隔离；WebSocket subscription 按声明支持面实现或显式登记不支持/宿主 carrier） (Owner: `docs/architecture/nop-compatibility-scope.md` §4.1; Deliverable: GraphQL 横向契约证据 + 订阅边界声明; deps: WI2, nop-service-runtime-compat WI3, nop-service-runtime-compat WI4, nop-service-runtime-compat WI6)

### M2 — REST、JSON-RPC 与分布式/类型化 RPC

- [ ] WI4 REST `/r/{opName}` 调用契约兼容（GET/POST、`@BizQuery`/`@BizMutation`、参数平铺 body、GET query 参数/`@args`、`selection` 参数、`ApiResponse` 包裹、字段类型/默认值/时间戳/字典 label/JSON 组件序列化、状态码/content-type、错误 envelope `{code,msg,status}`、401/500/类型转换失败/未知 biz object/未知 entity 等错误码） (Owner: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`; Deliverable: REST 兼容层 + `http` driver 全量证据; deps: WI2, nop-service-runtime-compat WI2, nop-service-runtime-compat WI3, nop-service-runtime-compat WI5, nop-parity-acceptance WI1)
- [ ] WI5 REST `/p/{opName}[/path]` 内容感知响应兼容（`WebContentBean` 二进制/文件流/自定义 contentType、`PARAM_PATH` 路径后缀、文件下载/Excel 导出/PDF/图片/PageProvider getPage 等外部响应边界） (Owner: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`; Deliverable: `/p/` 兼容证据 + 内容/流式响应边界声明; deps: WI4, nop-engines-formats WI25, nop-engines-formats WI27)
- [ ] WI6 JSON-RPC `/jsonrpc` 信封/错误/HTTP 映射兼容（JSON-RPC 2.0 请求/响应、数字 id 回显为字符串、`result`/`error` 结构、业务错误 `error.errorCode`、未知方法 HTTP 500 空 body、GET 405、anonymous 401；bundled/notify 按声明支持或显式不支持） (Owner: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`; Deliverable: JSON-RPC 兼容证据 + `rpc:jsonrpc` driver 全量证据; deps: WI4, nop-service-runtime-compat WI5, nop-parity-acceptance WI1)
- [ ] WI7 分布式 RPC 代理 `/px/{serviceName}/{opName}` 兼容（serviceName 白名单空表 deny-all/`*`/精确匹配无通配、opName `{bizObj}__{method}` 形态校验、服务发现/远程调用、`nop-svc-target-host`、header 捕获与传播、proxy 响应；远端不可达/单服务宿主按 `not-run(host-unavailable)` 登记；当前 suite 无 `/px/` active case 的缺口按唯一 carrier 登记，正常形态证据须待 Nop 侧扩容通道补录后方能宣称通过） (Owner: `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`; Deliverable: `/px/` 兼容证据 + 宿主 carrier; deps: WI6, nop-data-service WI11, nop-service-runtime-compat WI1, nop-parity-acceptance WI1)
- [ ] WI8 typed RPC 外部契约兼容（`*.api.xml` 生成接口/契约、`IRpcService`/`IRpcServiceInvoker`、`HttpRpcService`/`ClusterRpcServiceInvoker`、实体/DTO 序列化、错误映射、取消/重试/拦截器外部可观察契约） (Owner: `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`; Deliverable: typed RPC 兼容证据 + 契约扩展; deps: WI7, nop-model-compat WI3, nop-data-service WI11)

### M3 — HTTP 宿主与端到端

- [ ] WI9 HTTP 宿主与进程隔离端到端兼容（服务绑定/方法/路径/头/内容协商/文件上传下载、方法不匹配 405/未知路径 404 传输级语义（moonback 无内建 405 的残留按本 WI 落地或显式登记 carrier）；moonback 与 postgres.mbt 调度器互斥期间按「HTTP 进程 + DB 进程经 IPC/HTTP 桥接」形态验收；登录→GraphQL/REST/RPC→ORM→DB 提交/回滚端到端竖切片） (Owner: `docs/architecture/nop-compatibility-scope.md` §4.1; Deliverable: HTTP/进程隔离宿主兼容证据 + 端到端竖切片报告; deps: WI2, WI4, WI5, WI6, WI8, nop-service-runtime-compat WI1)

### M4 — 审核与修复

- [ ] WI10 独立深度审核（GraphQL/REST/JSON-RPC/`/px/`/typed RPC/HTTP 宿主交付）：冷启动独立审计者复核请求/响应/错误/鉴权/事务断言真实性、宿主隔离口径、`not-run` 理由与后端矩阵；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI8, WI9)
- [ ] WI11 按深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)
- [ ] WI12 独立开放式审核：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对抗式审查协议边界遗漏、错误映射漂移、宿主冒充与弱证明；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI11)
- [ ] WI13 按开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI12)

### M5 — 经验沉淀与代码清理

- [ ] WI14 复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI13)

## Framework / Platform Reuse

- `nop-first-batch` 的 `nop-graphql-schema`/`nop-graphql-exec`/`nop-postgres`；`nop-data-service` 的 `nop-biz`/`nop-auth`/`nop-rpc`/`nop-dao`/`nop-query`；`nop-service-runtime-compat` 的装配/BizModel/权限/错误契约。
- `nop-compat` 套件 v1.0.0 的 `graphql`/`http`/`rpc:jsonrpc` 既有 cases 与 driver 契约；Nop 上游固定 pin 的 `api-and-graphql.md`/`service-layer.md`/`rpc-and-distributed-rpc.md` 只读 oracle。
- MoonBit HTTP/网络生态与既有 `nop-postgres` 驱动；宿主 socket/TLS/服务发现/网关实现按 carrier 接入，不重造运行时。GraphQL 支持子集的声明口径复用 `docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md`/`10-graphql-exec.md` 的白名单/排除清单（W4 §2.2/§2.3，重开条件随行）。
- MoonBit 工具链与既有文档门禁脚本。

## Current Baseline

- `nop-graphql-exec` 仅最小 SDL/query 子集，resolver 固定 `@pgpool.GenericClient`；`nop-rpc` 仅路径/白名单/op 形态/header/注册表纯逻辑，无传输宿主；`nop-biz` 未接 GraphQL/REST 完整入口。
- 套件 v1.0.0 活跃 cases：`graphql` 8（请求/响应信封、认证、错误 envelope、ORM/xbiz 投影）、`http:REST` 9（`/r/`/`/p/`、GET query 参数、错误码）、`rpc:jsonrpc` 5（信封/数字 id 字符串化/未知方法 HTTP 500 空 body）；`/px/` 单服务不可达全部 `not-run(host-unavailable)`；typed RPC/xlang/format/protocol 无 active cases。
- `support-matrix.json` 各 surface 仍 `not-run(missing-capability)`；单侧测试或内部单测不构成兼容证据。
- 运行时注记：moonback（core/async）与 `postgres.mbt`（standalone async）同进程互斥；HTTP surface 按进程隔离形态验证，不记为兼容失败（`nop-compatibility-scope.md` §4.1）。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 GraphQL"] --> M2["M2 REST、JSON-RPC 与 RPC"]
  M2 --> M3["M3 HTTP 宿主与端到端"]
  M3 --> M4["M4 审核与修复"]
  M4 --> M5["M5 经验沉淀与代码清理"]
```

## Cross-Cutting

- **入口契约限定**：只测入口路径/方法/参数/类型/默认值/响应包裹/错误码/状态码/鉴权/租户/事务副作用；不测 Controller/BizModel 类名与内部引擎接口。
- **错误 prose 不属契约**：错误码、稳定参数、分类/HTTP 状态与 envelope 属契约，异常栈与日志措辞不比较。
- **宿主边界**：TLS/socket/服务发现/网关/外部服务不可达按 `not-run(host-unavailable)` 与 live carrier 登记；同进程调度器互斥按进程隔离形态验收，不记为兼容失败。
- **套件单向 oracle**：`nop-compat/suite/` 固定只读；扩容/换钉由 `nop-parity-acceptance` 与 Nop 侧流程承载。
- **审核与修复**：独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复；findings 单一 carrier。
- **完成收口**：最后 WI 先沉淀经验再做行为保持清理；需行为变更的问题另立 WI/issue。

## Deep Audit Record
