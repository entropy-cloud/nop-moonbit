# drivers/graphql/Query.md — GraphQL 查询面契约

## §a 职责与外部边界

本 driver 覆盖 Nop 平台 `/graphql` 端点的外部可见行为：HTTP 请求/响应信封、认证门槛（anonymous 拒绝与 bearer 放行的边界）、GraphQL data/errors/extensions 响应结构的可快照面。不做的事：不触及内部 GraphQL 引擎/模型构建 API；不断言内部异常类名或栈；不覆盖具体业务实体的全量查询语义（按 feature 扩展归属后续 WI）。

## §b action 词汇与 step input/expected 形态

- `graphql.request`：向固定 server 的 `/graphql` 发一个 GraphQL 请求。
  - `input.entry`：通用请求信封 JSON（默认 `input/request.json`，owner §4）：`method`（POST）、`path`（如 `/graphql`）、可选 `headers`、`query`、`body`（`{query, variables, operationName}`）。
  - `input.params.bearer`：可选 bearer token（典型由前一步登录的 declarative bindings 从 `/data/accessToken` 绑定，仅内存传递，无文件模板/表达式）；存在时 driver 注入 `Authorization: Bearer <value>`。
  - **认证面（WI9 登录绑定）**：case.json 可选 `profile.login`（默认 `endpoint: /r/LoginApi__login`、`userField: principalId`、`passwordField: principalSecret`，凭证为固定 %dev 种子账号 nop/123 + `loginType: 1`）——runner/recorder 运行时执行登录、取 `data.accessToken` 并为本 case 全部步骤注入 `Authorization: Bearer`；token 只存在于运行时，**绝不**写入 case.json/expected/record-meta。anonymous 拒绝面 case 不声明 `profile.login`。
  - `expected` 文件：通用响应信封 JSON `{status, headers, body}`，comparator 用 `json-normalized`。`headers` 只保留 `content-type`（其余传输头非兼容面）；body 按 content-type JSON 解析后入快照；时间戳/会话 ID/随机 ID 等易变值不得进入 expected。
  - **profile.excludePointers（WI9）**：易变字段（boot 时刻数据、accessToken/exp 等）用 JSON Pointer 在比较前从双侧剔除（missing-after-exclusion 相等），理由记 case `checks/README`；非全局容差。

错误 envelope 面（WI9 实测，Nop commit `7154bbd9516a`，dev/H2 @8080）：GraphQL 端点业务错误以 HTTP 200 + `{data:null, errors:[{locations, message}], extensions:{nop-error-code, nop-status}}` 信封返回；`nop-error-code`/`locations`（列/行号）按请求词法位置确定，跨 boot 稳定（如 `nop.err.graphql.undefined-field`、`nop.err.graphql.undefined-field-arg`），可整包冻结。注意 Nop 平台不把 `__typename` 作为系统对象（`nop.err.graphql.unknown-builtin-type`），introspection 语义以 `__schema`/`__type` 为准（实测 `query{__schema{queryType{name}}}` 登录后返回 `{"data":{"__schema":{"queryType":{"name":"Query"}}}}`）。

## §c 断言/codeChecks 适用面

本面可用的声明式断言子集：`http-status`（对响应信封 `status`）、`json-pointer-equals`、`exists`、`absent`、`array-length`（对信封/`body` JSON Pointer 求值）、`error-code`（认输出 `code` 或 `error.code`；Nop 平台错误信封优先用 `json-pointer-equals` 钉 `/body/extensions/nop-error-code`）。`numeric-close`、`unordered-set-equals` 不适用。无本面定义的 code check ID。

## §d requires/not-run 口径

执行前提：按 case manifest/record-meta 记录的命令 boot 的固定 Nop server（本孵化期：nop-auth dev/ib-run-dev，H2 内存库，端口 8080；Nop commit 钉 record-meta）。server 不可达 → `not-run`，reason `host-unavailable`；MoonBit 端尚无 Nop GraphQL 平台层 → `not-run`，reason `missing-capability`（owner §7）。认证语义按 case 显式表达（anonymous 401 信封或带 bearer 的放行），不隐含任何默认账号。
