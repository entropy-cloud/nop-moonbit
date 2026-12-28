# nop-dao/session

显式脏跟踪 Session（INV-S2 投影，Evidence 候选 C）：attach/set 登记脏、flush 生成参数化 `SqlDesc`（仅 INSERT/UPDATE）。INV-SE1~SE5 见 `session.mbt` 头注；排除钉定（ORM 运行时归宿=ISS-0009→moonorm，Non-Goal）：回滚快照/值恢复与 DELETE-marker flush 不落本包；flush 失败信号 = driver 负行数（INV-SE4 降级声明）；`&Driver` trait 字段/参数 = live probe 实态。测试：INV-S2 三分支（成功清脏/失败保脏/窗口内新脏不丢弃）+ 参数化面 + with_tx 组合事务边界，共 8 test。

WI3 增量（`cascade.mbt` INV-CA1~CA6，纯逻辑派发投影——session 状态机本体 = WI2 不落）：version 乐观锁冲突错误投影 `check_version`/`EVersionChanged`（OrmErrors.java L310 逐参）、级联保存/删除派发序（`CascadeGraph` 注入面 + `cascade_save_order`/`cascade_delete_order`/`delete_orphans`，cascade 子先删 owner 最后、孤儿仅 is_orphan 派生）+ dirty check 最小更新集（`diff_fields`/`Session::update_with_baseline`，UPDATE 仅变更列、无变更零脏登记）。测试：冲突投影/保存序/删除序/to-one 未装载/孤儿/最小更新集 + flush UPDATE 列集，共 7 test（包计 15）。
