# config 非法值 case（运行时拒绝，WI11）

- override 组 `invalid-integer`：`-Dnop.graphql.max-page-size=abc` → 配置惰性读取（GraphQLConfigs.CFG_GRAPHQL_MAX_PAGE_SIZE，默认 1000），boot 成功；认证态 `POST /r/NopAuthUser__findPage` 触发 getMaxPageSize() → `nop.err.api.config.var-convert-to-type-fail`（targetType=Integer）运行时拒绝（**HTTP 500** + `status:-1` 业务信封，Nop 不在 HTTP 层映射 4xx——沿 WI9 实测口径）。
- 与 boot-fail case 合起来钉住两类非法值拒绝形态：启动期急切读取 vs 运行期惰性读取。
