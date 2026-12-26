# drivers/http/REST.md — REST 调用面契约（/r/ 与 /p/）

## §a 职责与外部边界

本 driver 覆盖 Nop 平台 REST 调用面的外部可见行为：`/r/{BizObj__op}`（标准 REST 读信封，响应包裹在 `data` 内）与 `/p/{BizObj__op}`（GraphQL 转发的 REST 形态，payload 直接平铺）。包括：HTTP 请求/响应通用信封、认证边界（anonymous 401 与登录放行）、分页/过滤参数形态（query 字符串参数与 body `{"query":{...}}` 过滤器）、Nop 平台错误信封（`code`/`msg`/`status` 的错误响应）。不做的事：不触及内部 BizModel/ORM 实现类；不断言内部异常类名/栈；不覆盖业务实体的全部字段语义（按 feature 扩展归属后续 WI）。

实测证据（WI9，Nop commit `7154bbd9516a`，dev/H2 boot @8080）：`POST /r/NopAuthUser__findPage` 带 bearer 返回 200 `{"data":{...items...}}`；同路径不带凭证返回 401 `{"code":"nop.err.auth.not-authorized",...,"status":401}`；`POST /p/NopAuthUser__findPage` 带 bearer 返回 200 平铺 payload（无 `data` 包裹层）；`GET /r/NopAuthUser__findPage?query={"limit":1}` 支持 query 参数过滤器；非法参数（`limit:"abc"`）→ 500 `nop.err.api.convert-to-type-fail`；未定义业务对象 → 500 `nop.err.biz.unknown-biz-obj-name`（HTTP 层不映射 404，错误以 Nop 错误码区分）；不存在的实体 id → 500 `nop.err.dao.unknown-entity`。

## §b action 词汇与 step input/expected 形态

- `http.request`：向固定 server 发一个 HTTP 请求。
  - `input.entry`：通用请求信封 JSON（默认 `input/request.json`，owner §4）：`method`（`GET`/`POST`）、`path`（`/r/...` 或 `/p/...`）、可选 `headers`、`query`（标量字符串/数字，进 URL 查询串）、`body`（对象/数组按 `application/json` 发送；字符串按原文发送）。
  - `input.params.bearer`：可选显式 bearer token（declarative bindings 绑定值，仅内存传递）；存在时注入 `Authorization: Bearer <value>`。
  - **认证面（WI9 登录绑定）**：case.json 声明可选 `profile.login`（默认 `endpoint: /r/LoginApi__login`、`userField: principalId`、`passwordField: principalSecret`，凭证为固定 %dev 种子账号 nop/123 + `loginType: 1`，runner/recorder 在运行时执行登录、取 `data.accessToken` 并为该 case 的所有步骤注入 bearer——token 只存在于运行时，**绝不**写入 case.json/expected/record-meta）。声明了 `profile.login` 的 case 运行时自动携带凭证；anonymous 拒绝面 case 不声明 `profile.login` 且请求信封不携带 Authorization 头。
  - `expected` 文件：通用响应信封 JSON `{status, headers, body}`，comparator `json-normalized`。`headers` 只保留 `content-type`（`/r/`/`/p/` 为 `application/json;charset=UTF-8`）；body 按 content-type JSON 解析后入快照。
  - **profile.excludePointers（WI9）**：boot 时刻写入的种子行 `createTime`/`updateTime` 跨 boot 不稳定（实测 = boot 时钟），须以 JSON Pointer 双侧剔除（理由记 case `checks/README`），不得整包容忍或静默刷新。

## §c 断言/codeChecks 适用面

本面可用的声明式断言子集：`http-status`（对响应信封 `status`）、`json-pointer-equals`、`exists`、`absent`、`array-length`（对信封/`body` JSON Pointer 求值）、`error-code`（认输出 `code` 或 `error.code`；Nop REST 错误信封直接钉 `/body/code`）。`numeric-close`、`unordered-set-equals` 不适用。无本面定义的 code check ID。

## §d requires/not-run 口径

执行前提：按 case manifest/record-meta 记录的命令 boot 的固定 Nop server（本孵化期：`nop-entropy-e2e/scripts/e2e-server.sh auth start`，nop-auth-app dev/H2 @8080；Nop commit 钉 record-meta）。server 不可达（含登录端点不可达）→ `not-run`，reason `host-unavailable`；MoonBit 端尚无 Nop 平台 REST 层 → `not-run`，reason `missing-capability`（owner §7）。认证语义按 case 显式表达（anonymous 401 或 `profile.login` 放行），不隐含任何默认账号；`/px/` 分布式代理面（需注册远端服务）不属于本契约，见 `drivers/rpc/px.md` 的 reachability 口径。
