# nop-dao/driver

kernel 最小驱动契约面（Evidence 候选 C）：`Driver` trait + `DriverEvent` + `MockDriver` + `with_tx`。五面自 nop-eql 迁出（首例跨模块抽取，方案 b 所有权移转；nop-eql pub face 移除 = 文档化破坏性变更）。INV-D1~D4 见 `driver.mbt` 头注；真实驱动 = host 适配层。测试：with_tx 成功/失败事件序列（迁移等价断言逐字节保留）+ MockDriver 事件面，共 4 test。
