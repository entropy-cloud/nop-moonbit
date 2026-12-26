# drivers/config/bootstrap.md — 配置面契约（配置叠加解析、覆盖优先级、非法值拒绝；config driver = boot 脚本 + 探活）

## §a 职责与外部边界

本 driver 覆盖 Nop 配置栈的外部可见行为：配置叠加（bootstrap.yaml / application.yaml / application-{profile}.yaml）、启动覆盖（`-D` 系统属性经 `SysPropertyConfigSourceLoader`、环境变量经 `EnvConfigSourceLoader`）的**优先级与可观察效果**，以及非法配置值的**拒绝形态**。可观察面 = 运行中 server 的请求行为（如 `/graphql __schema` 放行/拒绝）与 boot 失败的确定性错误签名。

实测依据（Nop commit `fbfa9a25aa06`，nop-auth-app dev/H2 @8080）：

- **优先级**（`ConfigStarter.doStart`）：`System.env > System.properties > bootstrap.yaml`（注释原文"与 spring 保持一致"）；application.yaml（nop-auth-app `graphql.schema-introspection.enabled: true`）被两者覆盖。实测：默认 boot `__schema` 放行；`-Dnop.graphql.schema-introspection.enabled=false` 后拒绝；env 形式同样拒绝。
- **env 变量名映射**（`StringHelper.envToConfigVar`，双向可逆）：配置名 `.` → `_`、`-` → `__`、`_` → `___`（全小写）。实测：`NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED=false` 生效；单下划线形式（`NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED`）映射到 `nop.graphql.schema.introspection.enabled`，**不生效**——配置面的真实行为边界，如实冻结。
- **boot 脚本约束**：`e2e-server.sh` 的 nop-ib 分支以自身 `jvm_options`（`-Dnop.web.render-mode=flux`）**覆盖** `JAVA_TOOL_OPTIONS`，无法携带覆盖组 → config driver 直接调用 nop-ib dev launcher（见 §b boot 命令），replicate 脚本 nop-ib 分支形态。

不做的事：不测配置热刷新语义、不测配置中心/k8s configmap 来源、不测 MoonBit 配置面实现（MoonBit 无 Nop 配置栈能力，本面 case 全部 `not-run(missing-capability)`）。

## §b action 词汇与 step input/expected 形态（boot 步契约）

**case manifest 声明形态**：config case 的 `profile.config` 块声明覆盖组与 boot 语义（strict JSON，schema 校验）：

```json
"profile": {
  "config": {
    "group": "sysprop-introspection-off",
    "sysProps": { "nop.graphql.schema-introspection.enabled": "false" },
    "env": { "NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED": "false" },
    "bootOutcome": "ready"
  }
}
```

- `group`（必填，kebab-case）：**override 组身份**。相同 `group` 的 case 必须声明**完全相同**的 config 块（verify 分批一致性校验，冲突报 `error`）。
- `sysProps` / `env`（可选，string→string map）：该组 boot 的覆盖注入。`sysProps` 合并为 `JAVA_TOOL_OPTIONS`（固定前缀 `-Dnop.web.render-mode=flux` + 各 `-Dk=v`）；`env` 以原样进程环境注入。两者均省略 = 无覆盖 boot（base 组，仅当确需 config driver 自管 boot 时使用）。
- `bootOutcome`：`ready`（默认，boot 后探活再发探针请求）或 `boot-fail`（预期 boot 失败，见下）。

**boot 命令**（每 override 组一条，driver 按上表组装）：

```
JAVA_TOOL_OPTIONS="-Dnop.web.render-mode=flux -D<sysProps...>" <env overrides> \
  <home>/nop-ib/bin/ib-run-dev nop-auth/nop-auth-app "" \
  --framework quarkus --profile dev --port 8080 --start   (cwd = Nop checkout)
```

stop = `ib-run-dev nop-auth/nop-auth-app --stop`（+ 监听端口兜底回收）。

**分批 boot 语义（per-override-group batching）**：不同 override 组互相冲突 → **每组恰好一次 boot**。verify 流程：先跑全部非 config case（操作员默认 boot 的 server），再按组名排序逐组 `bootGroup → 该组 cases 逐 case verify → stopServer`。全 pass 口径 = 各组批次各自 pass 后聚合。record 为单 case 入口：每次 record 自管该 case 组的 boot/stop。

**step action 词汇**：

- `config.probe`：对已 boot（`ready`）server 发 §4 通用请求信封（method/path/headers/query/body，形态与 http 驱动完全一致，如认证态 `POST /graphql __schema`）；输出 = 通用响应信封 `{status, headers:{content-type}, body}`，comparator `json-normalized`，断言词汇沿 graphql/http 契约。认证探针用 `profile.login`（token 只在内存）。
- `config.boot`：`bootOutcome: "boot-fail"` 组的确定性错误签名步。**不发请求**；driver 等待 boot 不就绪（nop-ib launcher 自身健康预算耗尽退出），然后输出结构化结果：

```json
{ "boot": "boot-fail", "ready": false, "errorCodes": ["nop.err.api.config.var-convert-to-type-fail"] }
```

  `errorCodes` = boot 日志**最后一个 boot 段**（`Picked up JAVA_TOOL_OPTIONS` 最后一次出现之后）中 `errorCode=<token>` 的去重列表（首现顺序）。日志时间戳/堆栈不入 expected —— 快照只钉错误码签名。

**WI11 落地四例**（两覆盖优先级 + 两非法值）：

| case | group | 注入 | 可观察结果 |
| --- | --- | --- | --- |
| `config:bootstrap#sysprop-introspection-disabled` | `sysprop-introspection-off` | `-Dnop.graphql.schema-introspection.enabled=false` | 认证态 `__schema` → 200 + `nop.err.graphql.introspection-not-enabled`（nop-status 400）信封 |
| `config:bootstrap#env-introspection-disabled` | `env-introspection-off` | `NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED=false` | 同上（env 优先级等价证明；单下划线形式无效已实测） |
| `config:bootstrap#error-invalid-boolean-boot-fail` | `invalid-boolean` | `-Dnop.graphql.schema-introspection.enabled=notabool` | boot 失败：`nopGraphQLEngine` init 失败、quarkus 启动失败、端口无监听；签名 = `nop.err.api.config.var-convert-to-type-fail`（Boolean） |
| `config:bootstrap#error-invalid-integer-runtime` | `invalid-integer` | `-Dnop.graphql.max-page-size=abc` | boot 成功（惰性读取）；认证态 `POST /r/NopAuthUser__findPage` → `nop.err.api.config.var-convert-to-type-fail`（Integer）运行时拒绝 |

## §c 断言/codeChecks 适用面

`config.probe` 步沿 graphql/http 契约断言子集（http-status、json-pointer-equals、exists、absent 等）；`config.boot` 步对结构化 boot 结果用 `json-pointer-equals`（errorCodes 逐项）、`array-length`。错误文案（`nop-msg`/`message`）不稳定或 i18n 相关时用 `exists` 而非值断言。

## §d requires/not-run 口径

前提：固定 Nop checkout + nop-ib dev launcher（`<home>/nop-ib/bin/ib-run-dev`）+ `java`；boot 组失败无法就绪（非 `boot-fail` 组）→ 该组 `not-run(host-unavailable)`；boot 日志不可读（`config.boot` 步）→ `error`。非法值 boot 失败是正常快照对照（`pass`/`fail` 判定），不是 not-run。MoonBit 端无配置栈能力 → `not-run(missing-capability)`。
