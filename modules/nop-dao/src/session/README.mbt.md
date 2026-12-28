# nop-dao/session

显式脏跟踪 Session（INV-S2 投影，Evidence 候选 C）：attach/set 登记脏、flush 生成参数化 `SqlDesc`（仅 INSERT/UPDATE）。INV-SE1~SE5 见 `session.mbt` 头注；排除钉定（ORM 运行时归宿=ISS-0009→moonorm，Non-Goal）：回滚快照/值恢复与 DELETE-marker flush 不落本包；flush 失败信号 = driver 负行数（INV-SE4 降级声明）；`&Driver` trait 字段/参数 = live probe 实态。测试：INV-S2 三分支（成功清脏/失败保脏/窗口内新脏不丢弃）+ 参数化面 + with_tx 组合事务边界，共 8 test。
