# dsl/api-model 投影 case（WI11 降级分支）

- xbiz 模型（上游 `nop-auth-service/.../NopAuthUser/NopAuthUser.xbiz`，`x:extends=_NopAuthUser.xbiz` + bo:DoFindPage 注入 status=ACTIVE 过滤）的 cli validate 通道不可达（`unknown-model-file-type`，见 drivers/dsl/api-model.md §a）；本 case 钉 xbiz 自定义动作 `active_findPage` 在 GraphQL 面的投影与过滤语义。
- 断言：total=1、items[0].status=1（ACTIVE=1；种子用户 status=1）。selection 只选 total/items{status}，天然稳定。
