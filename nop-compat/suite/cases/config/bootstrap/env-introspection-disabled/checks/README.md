# config 覆盖优先级 case（env 通道，WI11）

- override 组 `env-introspection-off`：env `NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED=false`（EnvConfigSourceLoader；env 变量名映射 `.`→`_`、`-`→`__`，StringHelper.envToConfigVar 双向可逆）。
- 与 sysprop case 同一可观察结果（`nop.err.graphql.introspection-not-enabled`）→ env 与 sysprop 均覆盖 application.yaml。实测注记：单下划线形式 `NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED` 映射为 `nop.graphql.schema.introspection.enabled`，不生效——真实边界，不落 case 只记于此与契约。
