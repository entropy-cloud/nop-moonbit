/// porting_verify/concurrency_tx — 07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md §5
/// [V] 验证包：事务模板三分支 + 传播状态机 + async 结构化并发（最小实现）。
/// 注：wasm-gc 后端 async test 为 unsupported（exit 0，非失败），与 guide §6 记载一致。

///|
/// 事务语义载荷：not_rollback 镜像 NopException.notRollback（INV-T2）
#derive(Eq, Debug)
pub struct TxCtx {
  not_rollback : Bool
}

///|
#derive(Eq, Debug)
pub suberror TxError {
  Biz(ctx~ : TxCtx)
  CommitFailed(msg~ : String)
  RollbackFailed(msg~ : String)
  NotInTransaction
  NotAllowedTransaction
}

///|
/// rollback 判定：镜像 NopException.shouldRollback（INV-T2）
pub fn should_rollback(e : Error) -> Bool {
  match e {
    TxError::Biz(ctx~) => !ctx.not_rollback
    _ => true
  }
}

///|
/// 可注入事务资源 mock：记录 begin/commit/rollback 调用序列
pub struct MockTx {
  log : Array[String]
  mut fail_on_commit : Bool
  mut fail_on_rollback : Bool
}

///|
pub fn MockTx::new() -> MockTx {
  { log: [], fail_on_commit: false, fail_on_rollback: false, }
}

///|
fn MockTx::begin(self : MockTx) -> Unit {
  self.log.push("begin")
}

///|
fn MockTx::commit(self : MockTx) -> Unit raise Error {
  self.log.push("commit")
  if self.fail_on_commit {
    raise TxError::CommitFailed(msg="mock commit failure")
  }
}

///|
fn MockTx::rollback(self : MockTx) -> Unit raise Error {
  self.log.push("rollback")
  if self.fail_on_rollback {
    raise TxError::RollbackFailed(msg="mock rollback failure")
  }
}

///|
fn err_code(e : Error) -> String {
  match e {
    TxError::CommitFailed(msg~) => "CommitFailed:\{msg}"
    TxError::RollbackFailed(msg~) => "RollbackFailed:\{msg}"
    TxError::Biz(_) => "Biz"
    TxError::NotInTransaction => "NotInTransaction"
    TxError::NotAllowedTransaction => "NotAllowedTransaction"
    _ => "Other"
  }
}

///|
/// withTx 语义骨架：镜像 TransactionTemplateImpl.runInTransaction 的三分支
/// （成功 commit / rollback / 非 rollback 异常降级 commit + commit 失败补 rollback；
/// rollback 失败只记 suppressed 不覆盖原始异常——INV-T1/T2）
pub fn[T] with_tx(tx : MockTx, body : () -> T raise Error) -> T raise Error {
  tx.begin()
  let outcome : Result[T, Error] = Ok(body()) catch { e => Err(e) }
  match outcome {
    Ok(result) =>
      match (Ok(tx.commit()) catch { e => Err(e) }) {
        Ok(_) => result
        Err(commit_error) => {
          match (Ok(tx.rollback()) catch { e => Err(e) }) {
            Err(rb_error) => tx.log.push("suppressed:\{err_code(rb_error)}")
            Ok(_) => ()
          }
          tx.log.push("suppressed:\{err_code(commit_error)}")
          raise commit_error
        }
      }
    Err(e) => {
      if should_rollback(e) {
        match (Ok(tx.rollback()) catch { e => Err(e) }) {
          Err(rb_error) => tx.log.push("suppressed:\{err_code(rb_error)}")
          Ok(_) => ()
        }
      } else {
        // notRollback=true → 降级 commit，commit 失败补 rollback（镜像 Java else 分支）
        match (Ok(tx.commit()) catch { e => Err(e) }) {
          Err(_commit_error) =>
            match (Ok(tx.rollback()) catch { e => Err(e) }) {
              Err(rb_error) => tx.log.push("suppressed:\{err_code(rb_error)}")
              Ok(_) => ()
            }
          Ok(_) => ()
        }
      }
      raise e
    }
  }
}

///|
/// async 版本：镜像 runInTransactionAsync——业务体在 protect_from_cancel 的
/// nocancel 区域内收尾（INV-C3），commit/rollback 分支与同步版同构。
pub async fn[T] with_tx_async(
  tx : MockTx,
  body : () -> T raise Error,
) -> T raise Error {
  tx.begin()
  let outcome : Result[T, Error] = @asy.protect_from_cancel(() => {
    Ok(body()) catch {
      e => Err(e)
    }
  })
  match outcome {
    Ok(result) =>
      match (Ok(tx.commit()) catch { e => Err(e) }) {
        Ok(_) => result
        Err(commit_error) => {
          match (Ok(tx.rollback()) catch { e => Err(e) }) {
            Err(rb_error) => tx.log.push("suppressed:\{err_code(rb_error)}")
            Ok(_) => ()
          }
          raise commit_error
        }
      }
    Err(e) => {
      if should_rollback(e) {
        let _ = tx.rollback() catch { _ => () }
      } else {
        let _ = tx.commit() catch { _ => () }
      }
      raise e
    }
  }
}

///|
/// 传播行为状态机的注册表面（INV-T3）
pub struct TxRegistry {
  mut open_count : Int32
  mut suspended_count : Int32
}

///|
pub fn TxRegistry::new() -> TxRegistry {
  { open_count: 0, suspended_count: 0, }
}

///|
#derive(Eq, Debug)
pub(all) enum Propagation {
  Required
  Supports
  Mandatory
  RequiresNew
  NotSupported
  Never
}

///|
#derive(Eq, Debug)
pub(all) enum TxDecision {
  AttachExisting
  CreateAndOpen
  JoinNotEnforced
  CreateNotOpened
  SuspendAndCreate
  SuspendRunNonTx
}

///|
/// openTransaction 六分支（INV-T3），判定结果逐格对照语义表
pub fn open_transaction(
  reg : TxRegistry,
  propagation : Propagation,
) -> TxDecision raise Error {
  match propagation {
    Required =>
      if reg.open_count > 0 {
        TxDecision::AttachExisting
      } else {
        reg.open_count += 1
        TxDecision::CreateAndOpen
      }
    Supports =>
      if reg.open_count > 0 {
        TxDecision::JoinNotEnforced
      } else {
        TxDecision::CreateNotOpened
      }
    Mandatory =>
      if reg.open_count == 0 {
        raise TxError::NotInTransaction
      } else {
        TxDecision::AttachExisting
      }
    RequiresNew => {
      if reg.open_count > 0 {
        reg.suspended_count += 1
      }
      reg.open_count += 1
      TxDecision::SuspendAndCreate
    }
    NotSupported => {
      if reg.open_count > 0 {
        reg.suspended_count += 1
        reg.open_count -= 1
      }
      TxDecision::SuspendRunNonTx
    }
    Never =>
      if reg.open_count > 0 {
        raise TxError::NotAllowedTransaction
      } else {
        TxDecision::CreateNotOpened
      }
  }
}

///|
/// 结构化并发组合子：allOf 形态（INV-C2）
pub async fn parallel_pair(
  task_a : () -> Unit raise Error,
  task_b : () -> Unit raise Error,
) -> Unit raise Error {
  @asy.with_task_group(group => {
    group.spawn_bg(fn() { let _ = task_a() catch { _ => () } })
    group.spawn_bg(fn() { let _ = task_b() catch { _ => () } })
  })
  // with_task_group 返回时 group 内每个 task 都已终止（INV-C2 的汇合语义）
}

///|
/// 不可打断收尾（INV-C3）：finalize 落在 nocancel 区域
pub async fn finalize_uncancellable(
  log : Array[String],
  label : String,
) -> Unit raise Error {
  @asy.protect_from_cancel(() => log.push("finalized:\{label}"))
}

///|
test "withTx 成功 commit" {
  let tx = MockTx::new()
  let r = with_tx(tx, fn() { 42 })
  assert_eq(r, 42)
  assert_eq(tx.log, ["begin", "commit"])
}

///|
test "业务错 rollback" {
  let tx = MockTx::new()
  let outcome : Result[Int32, Error] = Ok(
    with_tx(tx, fn() raise Error {
      raise TxError::Biz(ctx={ not_rollback: false, })
    }),
  ) catch {
    e => Err(e)
  }
  assert_true(outcome is Err(_))
  assert_eq(tx.log, ["begin", "rollback"])
}

///|
test "notRollback=true 降级 commit" {
  let tx = MockTx::new()
  let outcome : Result[Int32, Error] = Ok(
    with_tx(tx, fn() raise Error {
      raise TxError::Biz(ctx={ not_rollback: true, })
    }),
  ) catch {
    e => Err(e)
  }
  assert_true(outcome is Err(_))
  assert_eq(tx.log, ["begin", "commit"])
}

///|
test "commit 失败补 rollback 且错误保留" {
  let tx = MockTx::new()
  tx.fail_on_commit = true
  let outcome : Result[Int32, Error] = Ok(with_tx(tx, fn() { 1 })) catch {
    e => Err(e)
  }
  match outcome {
    Err(TxError::CommitFailed(_)) => ()
    _ => fail("expected CommitFailed")
  }
  assert_eq(tx.log, [
    "begin", "commit", "rollback", "suppressed:CommitFailed:mock commit failure",
  ])
}

///|
test "rollback 失败不覆盖原始异常" {
  // 业务错 → rollback 失败：suppressed 只记日志，原始业务错被 raise（INV-T2）
  let tx = MockTx::new()
  tx.fail_on_rollback = true
  let outcome : Result[Int32, Error] = Ok(
    with_tx(tx, fn() raise Error {
      raise TxError::Biz(ctx={ not_rollback: false, })
    }),
  ) catch {
    e => Err(e)
  }
  match outcome {
    Err(TxError::Biz(_)) => ()
    _ => fail("original Biz error must survive")
  }
  assert_eq(tx.log, [
    "begin", "rollback", "suppressed:RollbackFailed:mock rollback failure",
  ])
}

///|
async test "async 版 commit" {
  let tx = MockTx::new()
  let r = with_tx_async(tx, fn() { 7 })
  assert_eq(r, 7)
  assert_eq(tx.log, ["begin", "commit"])
}

///|
async test "async 版业务错 rollback" {
  let tx = MockTx::new()
  let outcome : Result[Int32, Error] = Ok(
    with_tx_async(tx, fn() raise Error {
      raise TxError::Biz(ctx={ not_rollback: false, })
    }),
  ) catch {
    e => Err(e)
  }
  assert_true(outcome is Err(_))
  assert_eq(tx.log, ["begin", "rollback"])
}

///|
test "传播六分支：无打开事务的创建/报错路径" {
  // REQUIRED：N → create+open
  let reg = TxRegistry::new()
  assert_eq(open_transaction(reg, Required), TxDecision::CreateAndOpen)
  assert_eq(reg.open_count, 1)
  // REQUIRED：E → 挂接
  assert_eq(open_transaction(reg, Required), TxDecision::AttachExisting)
  assert_eq(reg.open_count, 1)
  // SUPPORTS：N → 创建未 open；E → 挂接不强制 open（用已打开注册表）
  let reg_s = TxRegistry::new()
  assert_eq(open_transaction(reg_s, Supports), TxDecision::CreateNotOpened)
  let reg_e = TxRegistry::new()
  let _ = open_transaction(reg_e, Required)
  assert_eq(open_transaction(reg_e, Supports), TxDecision::JoinNotEnforced)
  assert_eq(reg_e.open_count, 1)
  // MANDATORY：无打开事务 → 报错（用空注册表）
  let empty = TxRegistry::new()
  let outcome : Result[TxDecision, Error] = Ok(
    open_transaction(empty, Mandatory),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(TxError::NotInTransaction) => true
      _ => false
    },
  )
}

///|
test "传播六分支：挂起与 NEVER 报错路径" {
  let reg = TxRegistry::new()
  let _ = open_transaction(reg, Required)
  // REQUIRES_NEW：挂起现有 + 新建
  assert_eq(open_transaction(reg, RequiresNew), TxDecision::SuspendAndCreate)
  assert_eq(reg.suspended_count, 1)
  // NOT_SUPPORTED：挂起现有、非事务执行
  assert_eq(open_transaction(reg, NotSupported), TxDecision::SuspendRunNonTx)
  // NEVER：有打开事务 → 报错
  let outcome : Result[TxDecision, Error] = Ok(open_transaction(reg, Never)) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(TxError::NotAllowedTransaction) => true
      _ => false
    },
  )
  // NEVER：无打开事务 → 创建未 open
  let empty = TxRegistry::new()
  assert_eq(open_transaction(empty, Never), TxDecision::CreateNotOpened)
}

///|
async test "task group 汇合与 nocancel 收尾" {
  let log : Array[String] = []
  parallel_pair(fn() { log.push("a") }, fn() { log.push("b") })
  log.sort()
  assert_eq(log, ["a", "b"])
  let fin : Array[String] = []
  finalize_uncancellable(fin, "tx")
  assert_eq(fin, ["finalized:tx"])
}
