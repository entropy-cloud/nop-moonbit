# dsl/orm 投影 case（WI11 降级分支）

- ORM 模型的 DSL 校验通道不可达（同上）；本 case 钉 ORM 实体类型在 GraphQL schema 中的存在性：`__type(name:"NopAuthUser"){name}` → data.__type.name=NopAuthUser。
- 注记：深度 introspection 选择集（如 `queryType{fields{name}}`、`__type{fields{...}}`）实测触发 Nop 服务端 `nop.err.core.lang.ast-node-not-allow-multiple-parent`（AST 多父节点缺陷）——字段清单级 introspection 投影本 build 不可观测，case 取最小稳定选择集，如实记录该边界。
