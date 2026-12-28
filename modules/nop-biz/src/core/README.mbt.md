# nop-biz/core

服务框架纯逻辑面单包：`ServiceContext` 最小投影（INV-B1）+ `ActionKind` 注册表 + `BizModel` 注册/调度（fail-fast 重名 INV-B2；解析序与两上游错误 INV-B3，对应 `BizObjectImpl.method_invoke` L252-297）+ `BizDecorator`/`apply_decorators` order 装饰链（短路+透传 INV-B4）+ `BizStore` trait/`PageBean`/`CrudBiz` 五方法（INV-C1~C6，上游 `CrudBizModel.java` L344-403/L584-586/L898/L1068/L1141-1142）+ mutation `tx_wrap` 复用 nop-dao `with_tx`。测试矩阵：注册/重名/调度/链序/短路/透传/五方法 stub/tx 事件/错误路径，共 15 test。
