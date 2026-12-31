/// nop-dao/txn/txn_wbtest：WI4 事务语义契约证据族（闭裁决 (c)——事件序可观察
/// 断言；事务边界 = 注入闭包，零真实连接）。INV-TX1~TX8 / INV-SS1~SS2 /
/// INV-RW1~RW3。

///|

///|
struct Cell {
  mut val : Bool
}

///|
/// INV-TX1：REQUIRED 无活跃事务 → begin→body→commit 事件序；缺省传播入口
/// `run_in_txn` 同形（ITransactionTemplate L53 default REQUIRED）
test "INV-TX1 REQUIRED 缺省传播 begin→commit（run_in_txn 便捷入口）" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  let ran = { val: false, }
  try t.run_in_txn(1, fn() { ran.val = true }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(ran.val, true)
  assert_eq(t.events(), [Begin, Commit, AfterCommit])
}

///|
/// INV-TX1：body 失败 → rollback + 原错上抛（先前事件保留，with_tx 同形）
test "INV-TX1 body 失败 rollback + 原错上抛" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  let rethrown = { val: false, }
  try
    t.run_in_txn(1, fn() raise Error { raise TxError::ETxNoActiveTransaction })
  catch {
    TxError::ETxNoActiveTransaction => rethrown.val = true
    _ => fail("expected original error")
  } noraise {
    _ => ()
  }
  assert_eq(rethrown.val, true)
  assert_eq(t.events(), [Begin, Rollback, AfterRollback])
}

///|
/// INV-TX1/INV-TX4：活跃事务内 REQUIRED → Join，不重复 begin，commit 归外层
/// （同 group 子事务复用外层物理事务）
test "INV-TX4 同 group 子事务 Join 复用外层事务" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try t.run_in_txn(7, fn() raise Error { t.run_in_txn(7, fn() { () }) }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Join, Commit, AfterCommit])
}

///|
/// INV-TX1：跨 group REQUIRED 亦 join 已活跃事务（不 begin 第二物理事务）
test "INV-TX1 活跃事务内跨 group REQUIRED join" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try
    t.run_in_txn(1, fn() raise Error {
      t.run_in_transaction(2, Required, fn() { () })
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Join, Commit, AfterCommit])
}

///|
/// INV-TX2：REQUIRES_NEW 挂起外层 → 内层独立 begin/commit → 恢复外层（全序
/// 事件序断言：Begin→Suspend→Begin→Commit→Resume→Commit）
test "INV-TX2 REQUIRES_NEW suspend→inner→resume 事件序" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try
    t.run_in_txn(1, fn() raise Error {
      t.run_in_transaction(2, RequiresNew, fn() { () })
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [
    Begin,
    Suspend,
    Begin,
    Commit,
    AfterCommit,
    Resume,
    Commit,
    AfterCommit,
  ])
}

///|
/// INV-TX2：内层失败 → 内层 rollback + 外层恢复 + 原错上抛；外层随后自行
/// rollback（外层边界不受内层结果影响——内层错误被外层 catch 后外层正常 commit）
test "INV-TX2 内层失败 rollback 内层 + 恢复外层 + 外层 commit" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try
    t.run_in_txn(1, fn() raise Error {
      try
        t.run_in_transaction(2, RequiresNew, fn() raise Error {
          raise TxError::ETxProhibited
        })
      catch {
        TxError::ETxProhibited => () // 内层错误被外层捕获，外层继续
        _ => fail("expected inner error")
      } noraise {
        _ => ()
      }
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [
    Begin,
    Suspend,
    Begin,
    Rollback,
    AfterRollback,
    Resume,
    Commit,
    AfterCommit,
  ])
}

///|
/// INV-TX3：runWithoutTransaction 挂起活跃事务 → 零事务执行 → 恢复
test "INV-TX3 run_without_transaction 挂起/恢复零事务" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try
    t.run_in_txn(1, fn() raise Error {
      t.run_without_transaction(1, fn() { () })
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Suspend, Resume, Commit, AfterCommit])
}

///|
/// INV-TX3：无活跃事务 run_without_transaction 直跑零 begin；NOT_SUPPORTED 同形
test "INV-TX3 无活跃事务 run_without_transaction / NotSupported 直跑" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try t.run_without_transaction(0, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  try t.run_in_transaction(0, NotSupported, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [])
}

///|
/// INV-TX3：SUPPORTS 活跃事务内 join、无事务直跑（不 begin）
test "INV-TX3 SUPPORTS join / 直跑两分支" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try t.run_in_transaction(1, Supports, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  try
    t.run_in_txn(1, fn() raise Error {
      t.run_in_transaction(1, Supports, fn() { () })
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Join, Commit, AfterCommit])
}

///|
/// INV-TX5：MANDATORY 无活跃事务 → ETxNoActiveTransaction fail-fast
test "INV-TX5 MANDATORY 无活跃事务 fail-fast" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  let rejected = { val: false, }
  try t.run_in_transaction(1, Mandatory, fn() { () }) catch {
    TxError::ETxNoActiveTransaction => rejected.val = true
    _ => fail("expected ETxNoActiveTransaction")
  } noraise {
    _ => ()
  }
  assert_eq(rejected.val, true)
  assert_eq(t.events(), [])
}

///|
/// INV-TX5：NEVER 有活跃事务 → ETxProhibited fail-fast；无事务直跑
test "INV-TX5 NEVER 活跃事务拒绝 / 无事务直跑" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  let rejected = { val: false, }
  try
    t.run_in_txn(1, fn() raise Error {
      try t.run_in_transaction(1, Never, fn() { () }) catch {
        TxError::ETxProhibited => rejected.val = true
        _ => fail("expected ETxProhibited")
      } noraise {
        _ => ()
      }
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(rejected.val, true)
  try t.run_in_transaction(0, Never, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Commit, AfterCommit])
}

///|
/// INV-TX6：afterCommit 仅成功 commit 之后触发（事件序 Commit→AfterCommit），
/// 且回滚路径不触发 afterCommit
test "INV-TX6 afterCommit 仅成功 commit 后（Commit→AfterCommit 序）" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  let log : Array[TxEvent] = []
  let l = MockListener::new(log)
  t.register_listener(l)
  try t.run_in_txn(1, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Commit, AfterCommit])
  assert_eq(l.commit_calls, 1)
  assert_eq(l.rollback_calls, 0)
}

///|
/// INV-TX6：rollback 路径触发 afterRollback（事件序 Rollback→AfterRollback），
/// afterCommit 零调用（AbstractTransaction L440 vs L379/393）
test "INV-TX6 rollback 路径 AfterRollback（afterCommit 零触发）" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  let log : Array[TxEvent] = []
  let l = MockListener::new(log)
  t.register_listener(l)
  try t.run_in_txn(1, fn() raise Error { raise TxError::ETxProhibited }) catch {
    _ => ()
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Rollback, AfterRollback])
  assert_eq(l.commit_calls, 0)
  assert_eq(l.rollback_calls, 1)
}

///|
/// INV-TX6：多监听注册序 = 触发序（注册表最小投影）
test "INV-TX6 多监听注册序 = 触发序" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  let log : Array[TxEvent] = []
  let l1 = MockListener::new(log)
  let l2 = MockListener::new(log)
  t.register_listener(l1)
  t.register_listener(l2)
  try t.run_in_txn(1, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Commit, AfterCommit])
  assert_eq(l1.commit_calls, 1)
  assert_eq(l2.commit_calls, 1)
}

///|
/// INV-TX7：@Tx 注解在位 → 按注解传播包事务；注解缺位 → body 直跑零事务
test "INV-TX7 @Tx 注解在位/缺位两分支" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try
    transactional_method_intercept(t, Some(TxAnnotation::default()), 1, fn() {
      ()
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  try transactional_method_intercept(t, None, 1, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Commit, AfterCommit])
}

///|
/// INV-TX7：@Tx 携 REQUIRES_NEW 按注解传播（挂起/恢复序同 INV-TX2）
test "INV-TX7 @Tx REQUIRES_NEW 按注解传播" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try
    t.run_in_txn(1, fn() raise Error {
      transactional_method_intercept(
        t,
        Some(TxAnnotation::of(RequiresNew)),
        2,
        fn() { () },
      )
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [
    Begin,
    Suspend,
    Begin,
    Commit,
    AfterCommit,
    Resume,
    Commit,
    AfterCommit,
  ])
}

///|
/// INV-TX8：服务级声明在位 → REQUIRED 包裹；缺位 → 直跑
test "INV-TX7 服务级 txn 声明两分支" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  try transaction_service_intercept(t, true, 1, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  try transaction_service_intercept(t, false, 1, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Commit, AfterCommit])
}

///|
/// INV-TX8：mutation 默认事务（TransactionActionDecoratorCollector L53-55）——
/// Mutation → 包事务；Query/Other → 直跑
test "INV-TX8 mutation 默认事务 / query-other 直跑" {
  let res = MockTxResource::new()
  let t = TxTemplate::new(res)
  assert_eq(default_transactional(Mutation), true)
  assert_eq(default_transactional(Query), false)
  assert_eq(default_transactional(Other("custom")), false)
  try transaction_action_decorate(t, Mutation, 1, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  try transaction_action_decorate(t, Query, 1, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  try transaction_action_decorate(t, Other("job"), 1, fn() { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(t.events(), [Begin, Commit, AfterCommit])
}

///|
/// INV-SS1：方法域单 session 复用——多次 invoke 零重复 open，句柄一致
test "INV-SS1 SingleSession 复用单句柄" {
  let opener = MockSessionOpener::new()
  let inv = SingleSessionInvoker::new(opener)
  let seen : Array[Int32] = []
  try inv.invoke(fn(s) { seen.push(s) }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  try inv.invoke(fn(s) { seen.push(s) }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(seen, [1, 1])
  assert_eq(opener.opens, 1)
}

///|
/// INV-SS2：close 后再 invoke 重新 open（作用域边界）
test "INV-SS2 close 后重新 open" {
  let opener = MockSessionOpener::new()
  let inv = SingleSessionInvoker::new(opener)
  try inv.invoke(fn(_) { () }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  inv.close()
  try inv.invoke(fn(s) raise Error { assert_eq(s, 2) }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(opener.opens, 2)
  assert_eq(inv.closes, 1)
  // 幂等 close：无活跃 session 时零计数
  inv.close()
  assert_eq(inv.closes, 2)
}

///|
/// INV-RW1：PRIMARY/UNSET hint 恒写库（L109-110 fail-safe 面：显式强制主库/
/// 写语句/语义未知）
test "INV-RW1 PRIMARY/UNSET → 写库" {
  let lb = MockLoadBalancer::new(["replica-1"])
  let r = ReadWriteRouter::new(lb)
  assert_eq(r.route(Primary), "write")
  assert_eq(r.route(Unset), "write")
}

///|
/// INV-RW1/RW3：读 hint → available 副本集上负载均衡 pick（冷却副本跳过，
/// 永不落写库——WI13 OA-3 重钉）
test "INV-RW3 ReadOnly hint 经负载均衡器选副本" {
  let lb = MockLoadBalancer::new(["replica-1"])
  let r = ReadWriteRouter::new(lb)
  ReadWriteRouter::register_replica(r, "replica-1")
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-1")
}

///|
/// INV-RW2（WI13 OA-3 重钉，上游 ReplicaChannel 逐谓词）：per-replica 冷却
/// 状态机——失败达阈值 → 冷却；冷却副本跳过（不落写库）取下一可用副本；
/// 时间半开（期满可探测）→ 探测成功恢复；半开探测失败立即重新冷却
test "INV-RW2 per-replica 冷却/阈值/时间半开/全冷却显式失败" {
  let lb = MockLoadBalancer::new(["replica-1", "replica-2"])
  let r = ReadWriteRouter::new(lb)
  ReadWriteRouter::register_replica(r, "replica-1")
  ReadWriteRouter::register_replica(r, "replica-2")
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-1")
  // 阈值下失败仅累积计数，不冷却（recordFailure threshold 位）
  ReadWriteRouter::set_threshold(r, 2)
  ReadWriteRouter::set_cooldown_nanos(r, 100L)
  let mut t : Int64 = 0L
  ReadWriteRouter::set_clock(r, fn() { t })
  ReadWriteRouter::report_failure(r, "replica-1")
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-1")
  // 达阈值 → replica-1 冷却；读路由跳过它取 replica-2（永不落写库）
  ReadWriteRouter::report_failure(r, "replica-1")
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-2")
  // replica-2 也达阈值 → 全冷却显式失败（错误码字面，零写库回落）
  ReadWriteRouter::report_failure(r, "replica-2")
  ReadWriteRouter::report_failure(r, "replica-2")
  let mut hit = false
  try r.route(ReadOnlyChannel("ch-a")) catch {
    TxError::ETxNoReplicaAvailable(msg) => {
      assert_eq(msg.contains("ERR_ORM_NO_REPLICA_AVAILABLE"), true)
      hit = true
    }
    _ => fail("unexpected error")
  } noraise {
    _ => fail("all-cooled must raise, not fall back to write")
  }
  assert_eq(hit, true)
  // 时间半开：冷却期满后副本可探测（isHalfOpen now >= cooldown_until）
  t = 100L
  assert_eq(r.is_half_open("replica-1", t), true)
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-1")
  // 半开探测失败 → 立即重新冷却（recordFailure 半开分支：不累积计数）
  ReadWriteRouter::report_failure(r, "replica-1")
  assert_eq(r.is_cooling("replica-1", t), true)
  assert_eq(r.is_half_open("replica-1", t), false)
  // replica-2 亦期满探测态可选（路由恢复非写库面）
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-2")
  // 半开探测成功 → recordSuccess 计数清零 + 冷却撤除（replica-2 演示）
  ReadWriteRouter::report_success(r, "replica-2")
  assert_eq(r.is_half_open("replica-2", t), false)
  // 期满后再探：replica-1 再次半开可探测
  t = 200L
  assert_eq(r.is_half_open("replica-1", t), true)
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-1")
  ReadWriteRouter::report_success(r, "replica-1")
  assert_eq(r.is_half_open("replica-1", t), false)
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-1")
}

///|
/// INV-RW2 谓词①：per-replica 冷却互不影响（副本名键控，非全局单槽——
/// WI13 OA-3 单冷却槽漂移修正）
test "INV-RW2 冷却按副本键控互不影响" {
  let lb = MockLoadBalancer::new(["replica-1", "replica-2"])
  let r = ReadWriteRouter::new(lb)
  ReadWriteRouter::register_replica(r, "replica-1")
  ReadWriteRouter::register_replica(r, "replica-2")
  ReadWriteRouter::set_threshold(r, 1)
  ReadWriteRouter::set_cooldown_nanos(r, 50L)
  ReadWriteRouter::set_clock(r, fn() { 0L })
  ReadWriteRouter::report_failure(r, "replica-1")
  assert_eq(r.is_cooling("replica-1", 0L), true)
  assert_eq(r.is_cooling("replica-2", 0L), false)
  assert_eq(r.route(ReadOnlyChannel("ch-a")), "replica-2")
  assert_eq(r.route(ReadOnlyChannel("ch-b")), "replica-2")
}

///|
/// INV-RW2 谓词⑤：副本池空 = 显式失败（上游 noReplicaAvailable「read pool
/// is empty」摘要位），零静默写库回落
test "INV-RW3 空副本池显式失败" {
  let lb = MockLoadBalancer::new([])
  let r = ReadWriteRouter::new(lb)
  let mut hit = false
  try r.route(ReadOnlyChannel("ch-a")) catch {
    TxError::ETxNoReplicaAvailable(msg) => {
      assert_eq(msg.contains("read pool is empty"), true)
      hit = true
    }
    _ => fail("unexpected error")
  } noraise {
    _ => fail("empty pool must raise")
  }
  assert_eq(hit, true)
}
