# drivers/rpc/jsonrpc.md — JSON-RPC 面（/jsonrpc）契约

## §a 职责与外部边界

本 driver 覆盖 Nop 平台 `/jsonrpc` 端点的外部可见行为：JSON-RPC 2.0 形态的请求/响应信封（`jsonrpc`/`method`/`params`/`id` → `id`/`jsonrpc`/`result` 或 `error`）、认证门槛（anonymous 401）、业务级错误面（结构化 `error.errorCode` 信封）与传输级拒绝面（未知方法 500 空 body）。不做的事：不触及内部 RPC 分发/序列化实现；不断言内部异常类名/栈；不覆盖批量请求与 notify（无 id）语义（按需后续 WI 扩展）。

实测证据（WI9，Nop commit `7154bbd9516a`，dev/H2 boot @8080）：`POST /jsonrpc` 带 bearer `{"jsonrpc":"2.0","method":"NopAuthUser__findPage","params":{},"id":1}` → 200 `{"id":"1","jsonrpc":"2.0","result":{...}}`（**数字 id 被回显为字符串**）；`method: NopAuthUser__get`（id 不存在）→ 200 `{"error":{"code":-1,"errorCode":"nop.err.dao.unknown-entity","message":...},"id":"9","jsonrpc":"2.0"}`；未知方法 → HTTP 500 且 **body 为空**（无 JSON-RPC error 信封——传输层映射，非业务错误面）；不带凭证 → 401 Nop 认证信封（非 JSON-RPC 形态）；`GET /jsonrpc` → 405。

## §b action 词汇与 step input/expected 形态

- `rpc.request`：向固定 server 的 `/jsonrpc` 发一个 JSON-RPC 请求。
  - `input.entry`：通用请求信封 JSON（默认 `input/request.json`，owner §4）：`method`（POST）、`path`（`/jsonrpc`）、可选 `headers`、`query`、`body`（JSON-RPC 2.0 请求对象；`id` 保持 Nop 原样——数字 id 会被回显为字符串，进入 expected 时按实际回显形态冻结）。
  - **认证面（WI9 登录绑定）**：与 `drivers/http/REST.md` §b 同一口径——case.json 可选 `profile.login`（默认 `/r/LoginApi__login`，principalId/principalSecret，nop/123 + loginType 1），运行时取 `data.accessToken` 注入 `Authorization: Bearer`，token 只存在于运行时。
  - `expected` 文件：通用响应信封 JSON `{status, headers, body}`，comparator `json-normalized`。`headers` 只保留 `content-type`（`/jsonrpc` 为 `application/json`，无 charset）；body 按 content-type JSON 解析后入快照；**空 body 冻结为字符串 `""`**（unknown-method 形态，无 headers 键）。
  - **profile.excludePointers（WI9）**：`result.items/*/createTime`、`updateTime` 为 boot 时钟值，双侧剔除（理由记 case `checks/README`）。

## §c 断言/codeChecks 适用面

本面可用的声明式断言子集：`http-status`、`json-pointer-equals`、`exists`、`absent`、`array-length`、`error-code`（JSON-RPC 业务错误钉 `/body/error/errorCode`；401 面钉 `/body/code`）。`numeric-close`、`unordered-set-equals` 不适用。无本面定义的 code check ID。

## §d requires/not-run 口径

执行前提：同 `drivers/http/REST.md` §d（固定 Nop server boot @8080，Nop commit 钉 record-meta）。server 不可达 → `not-run(host-unavailable)`；MoonBit 端尚无 JSON-RPC 能力 → `not-run(missing-capability)`。注：同 surface 的 `/px/{svc}/{op}` 分布式代理面在单服务 boot 下实测不可达（404 Resource not found，需注册远端 rpc 服务），其正常形态按 `not-run(host-unavailable)` 记录于执行报告/日志，不落 active case；见 `drivers/rpc/px.md`。
