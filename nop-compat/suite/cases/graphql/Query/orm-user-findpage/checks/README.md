# dsl/orm 投影 case（WI11 降级分支）

- ORM 聚合模型（上游 `nop-auth-dao/.../nop/auth/orm/app.orm.xml` + `nop-auth/model/nop-auth.orm.xml`）的 cli validate 通道不可达（`unknown-model-file-type`，见 drivers/dsl/orm.md §a）；本 case 以 ORM 模型驱动的 server 投影替代：ORM 实体 NopAuthUser → GraphQL 标准查询 `NopAuthUser__findPage`。
- 断言钉稳定语义：total=1（%dev 种子 1 用户）、items[0].userName=nop。items[0].id/userId（per-boot UUID）与 createTime/updateTime（boot 时钟）不入断言也不入快照（selection 只选 total/items{userName}，天然稳定）。
- 通道：http（dev/H2 boot @8080，认证态 profile.login，token 只在内存）。
