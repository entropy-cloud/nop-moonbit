# dsl/api-model 投影 case（REST 面，WI11）

- 与 graphql:Query#xbiz-active-findpage 同一 xbiz 模型的 REST `/r/` 面投影；两类界面口径分开（drivers/dsl/api-model.md §a）。
- excludePointers `/body/data/items/0/id`、`/body/data/items/0/userId`（per-boot 随机 UUID 主键）与 `.../createTime`、`.../updateTime`（boot 时钟，fresh boot 复测复现 WI9/WI10 观察）——双侧剔除；业务语义由断言钉住（status=0 信封、total=1、items[0].status=1）。
- 注记：`active_findPage` 参数名为 `query`（传 `limit` 顶层键报 `nop.err.graphql.unknown-operation-arg`，实测）；REST findPage 返回 `data` 包裹 + `status:0` 信封。
