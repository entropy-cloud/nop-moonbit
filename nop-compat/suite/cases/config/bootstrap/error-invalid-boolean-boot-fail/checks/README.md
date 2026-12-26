# config 非法值 case（boot 失败签名，WI11）

- override 组 `invalid-boolean`：`-Dnop.graphql.schema-introspection.enabled=notabool` → GraphQLEngine init（bean nopGraphQLEngine）读取配置时 `nop.err.api.config.var-convert-to-type-fail`（targetType=Boolean）→ IOC 启动失败、quarkus 启动失败、端口无监听。
- expected 只钉确定性错误签名：`{boot:"boot-fail", ready:false, errorCodes:["nop.err.api.config.var-convert-to-type-fail"]}`；boot 日志时间戳/堆栈不入快照（drivers/config/bootstrap.md §b boot 段提取规则：最后一个 `Picked up JAVA_TOOL_OPTIONS` 之后的 errorCode= 去重列表）。
- 无 profile.login（boot 失败无 server 可登录）；本 case 是正常快照对照（pass/fail 判定），非 not-run。
