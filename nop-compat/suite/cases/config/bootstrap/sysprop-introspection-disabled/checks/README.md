# config 覆盖优先级 case（sysprop 通道，WI11）

- override 组 `sysprop-introspection-off`（boot 命令见 drivers/config/bootstrap.md §b）：`JAVA_TOOL_OPTIONS` 前缀 `-Dnop.web.render-mode=flux` + `-Dnop.graphql.schema-introspection.enabled=false`，nop-ib dev launcher 直启（e2e-server.sh 会覆盖 JAVA_TOOL_OPTIONS，无法携带覆盖组——实测约束）。
- 语义：SysPropertyConfigSourceLoader 优先级高于 application.yaml（ConfigStarter：env > sysprop > bootstrap.yaml）→ 认证态 `__schema` 从放行（base boot，见 graphql:Query#introspection-authed）变为拒绝：200 + `nop.err.graphql.introspection-not-enabled`（nop-status 400）。
- 探针响应无 token/时间戳字段（错误信封不含 message 值断言，nop-msg 文本不入快照）。
