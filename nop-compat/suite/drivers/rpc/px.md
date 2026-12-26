# drivers/rpc/px.md — 分布式 RPC 代理面（/px/）契约（reachability 口径）

## §a 职责与外部边界

本 driver 声明 Nop 平台 `/px/{svc}/{op}` 分布式 RPC 代理端点的外部可见行为口径。该端点要求注册远端 rpc 服务（分布式注册中心形态），单服务 boot（nop-auth dev/H2 @8080）不提供其正常形态。不做的事：不触及内部 rpc 注册/发现实现；不为不可达形态臆造期望。

实测证据（WI9，Nop commit `7154bbd9516a`，dev/H2 boot @8080）：`GET /px/NopAuthUser__findPage` 带 bearer → **404** `text/html` `<html><body><h1>Resource not found</h1></body></html>`（Quarkus 层资源不存在——该路径在单服务 boot 未部署）。结论：`/px/` 正常调用形态在本孵化 boot 通道 **host-unavailable**（需远端 rpc 服务注册），按 owner §7 记 `not-run(host-unavailable)` 于执行报告/日志，**不落 active case**（case 必须完整可验证）；待后续 WI 在含 rpc 服务的 boot 通道下按本契约补录。

## §b action 词汇与 step input/expected 形态

- `rpc.request`（预留，尚无 active case 使用）：通用请求信封 `method`/`path`（`/px/{svc}/{op}`）/`headers`/`query`/`body`；`expected` 为通用响应信封 `{status, headers, body}`，comparator `json-normalized`。具体 request/response 形态在首次可达 boot 的 record 后按 §a 证据冻结，本契约不在不可达状态下预写臆测值。
- 认证面：沿用 `profile.login` 运行时绑定口径（`drivers/http/REST.md` §b），token 只存在于运行时。

## §c 断言/codeChecks 适用面

预留：`http-status`、`json-pointer-equals`、`exists`、`absent`、`array-length`、`error-code` 按首个可达形态确定适用子集；`numeric-close`、`unordered-set-equals` 不适用。无本面定义的 code check ID。

## §d requires/not-run 口径

执行前提：**含远端 rpc 服务注册的 Nop boot 通道**（单服务 nop-auth boot 不满足）。当前孵化通道下所有 `/px/` 正常形态 case → `not-run`，reason `host-unavailable`，detail 记录实测 404 证据；MoonBit 端 → `not-run(missing-capability)`。本契约本身不构成可达性承诺。
