// sysm 黑盒测试：字典校验/deprecated 过滤、i18n locale 分桶注册与查找、
// Maker-Checker 迁移矩阵 + SoD 守卫、锁租约/fencing 向量（INV-D/I/M/L）。

///|
fn mk_option(
  value~ : String,
  deprecated~ : Bool = false,
  internal~ : Bool = false,
) -> DictOption {
  {
    sid: "sid-" + value,
    dict_id: "d1",
    label: "L-" + value,
    value,
    code_value: None,
    group_name: None,
    is_internal: internal,
    is_deprecated: deprecated,
  }
}

///|
test "validate_dict: duplicate option value rejected (INV-D2)" {
  let dict = {
    dict_name: "YesNo",
    display_name: "是否",
    options: [mk_option(value="Y"), mk_option(value="N")],
  }
  validate_dict(dict)
  let bad = { ..dict, options: [mk_option(value="Y"), mk_option(value="Y")], }
  let err = Ok(validate_dict(bad)) catch { e => Err(e) }
  assert_eq(err, Err(EDuplicateOptionValue("YesNo", "Y")))
}

///|
test "validate_dict: empty dict name rejected (INV-D2)" {
  let dict : Dict = { dict_name: "", display_name: "", options: [], }
  let err = Ok(validate_dict(dict)) catch { e => Err(e) }
  assert_eq(err, Err(EEmptyDictName))
}

///|
test "effective_options: deprecated filtered, internal retained (INV-D3)" {
  let dict = {
    dict_name: "YesNo",
    display_name: "是否",
    options: [
      mk_option(value="Y"),
      mk_option(value="N", deprecated=true),
      mk_option(value="M", internal=true),
    ],
  }
  let eff = effective_options(dict)
  assert_eq(eff.length(), 2)
  assert_eq(eff[0].value, "Y")
  assert_eq(eff[1].value, "M")
  assert_eq(eff[1].is_internal, true)
}

///|
test "I18nBuckets: locale bucket registration + exact lookup (INV-I2/I3)" {
  let buckets = I18nBuckets::new()
  buckets.register([
    { i18n_key: "nop.test.hello", i18n_locale: "zh-CN", value: "你好", },
    { i18n_key: "nop.test.hello", i18n_locale: "en", value: "Hello", },
    { i18n_key: "nop.test.bye", i18n_locale: "zh-CN", value: "再见", },
  ])
  assert_eq(buckets.lookup("zh-CN", "nop.test.hello"), Some("你好"))
  assert_eq(buckets.lookup("en", "nop.test.hello"), Some("Hello"))
  assert_eq(buckets.lookup("zh-CN", "nop.test.bye"), Some("再见"))
  // 缺键 / 缺桶 → None（默认 locale 回退=宿主 I18nMessageManager，不臆造）
  assert_eq(buckets.lookup("en", "nop.test.bye"), None)
  assert_eq(buckets.lookup("ja", "nop.test.hello"), None)
}

///|
test "I18nBuckets: same (locale,key) last-write-wins (INV-I2)" {
  let buckets = I18nBuckets::new()
  buckets.register([{ i18n_key: "k", i18n_locale: "zh-CN", value: "旧", }])
  buckets.register([{ i18n_key: "k", i18n_locale: "zh-CN", value: "新", }])
  assert_eq(buckets.lookup("zh-CN", "k"), Some("新"))
}

///|
test "MakerChecker: submit -> PENDING with 23-prop closed face (INV-M2)" {
  let rec = MakerCheckerRecord::submit(
    sid="r1",
    biz_obj_name="NopSysDict",
    biz_obj_id="d1",
    maker_id="alice",
    maker_name="Alice",
    request_action="update",
    request_data="{}",
    request_time=Some(1000L),
    try_result=Some("ok"),
    cancel_action="cancelUpdate",
  )
  assert_eq(rec.status, Pending)
  assert_eq(rec.try_result, Some("ok"))
  assert_eq(rec.cancel_action, "cancelUpdate")
  assert_eq(rec.version, 0L)
  // 闭面字段逐面读取（23 字段：sid/bizObjName/bizObjId/makerId/makerName/
  // requestAction/requestData/requestTime/checkerId/checkerName/checkTime/
  // tryResult/inputPage/status/cancelAction/cbErrCode/ceErrMsg/version/
  // createdBy/createTime/updatedBy/updateTime/remark）
  let rec2 = {
    ..rec,
    request_time: Some(1000L),
    input_page: Some("page1"),
    create_time: Some(1000L),
    update_time: Some(1000L),
    remark: Some("备注"),
    created_by: "alice",
    updated_by: "alice",
  }
  assert_eq(rec2.request_time, Some(1000L))
  assert_eq(rec2.input_page, Some("page1"))
  assert_eq(rec2.create_time, Some(1000L))
  assert_eq(rec2.remark, Some("备注"))
  assert_eq(rec2.created_by, "alice")
}

///|
test "MakerChecker transition matrix: PENDING -> APPROVED / REJECTED (INV-M4)" {
  let rec = MakerCheckerRecord::submit(
    sid="r2",
    biz_obj_name="NopSysDict",
    biz_obj_id="d1",
    maker_id="alice",
    maker_name="Alice",
    request_action="update",
    request_data="{}",
    request_time=Some(1000L),
    try_result=Some("ok"),
    cancel_action="cancelUpdate",
  )
  let ok = rec.decide(
    checker_id="bob",
    checker_name="Bob",
    approve=true,
    check_time=Some(2000L),
  )
  assert_eq(ok.status, Approved)
  assert_eq(ok.checker_id, Some("bob"))
  assert_eq(ok.version, 1L)
  assert_eq(ok.cancel_callback(), None)
  let no = rec.decide(
    checker_id="bob",
    checker_name="Bob",
    approve=false,
    check_time=Some(2000L),
    cb_err_code="CB-1",
    ce_err_msg="回调失败",
  )
  assert_eq(no.status, Rejected)
  assert_eq(no.cancel_callback(), Some("cancelUpdate"))
  assert_eq(no.cb_err_code, Some("CB-1"))
  assert_eq(no.ce_err_msg, Some("回调失败"))
}

///|
test "MakerChecker: only PENDING decidable — second decide rejected (INV-M4)" {
  let rec = MakerCheckerRecord::submit(
    sid="r3",
    biz_obj_name="X",
    biz_obj_id="x1",
    maker_id="alice",
    maker_name="Alice",
    request_action="update",
    request_data="{}",
    request_time=Some(1000L),
    try_result=Some("ok"),
    cancel_action="cancel",
  )
  let done = rec.decide(
    checker_id="bob",
    checker_name="Bob",
    approve=true,
    check_time=Some(2000L),
  )
  let err = Ok(
    done.decide(
      checker_id="carol",
      checker_name="Carol",
      approve=true,
      check_time=Some(3000L),
    ),
  ) catch {
    e => Err(e)
  }
  assert_eq(err, Err(ENotPending("r3")))
}

///|
test "MakerChecker: SoD guard — maker cannot be checker (INV-M4)" {
  let rec = MakerCheckerRecord::submit(
    sid="r4",
    biz_obj_name="X",
    biz_obj_id="x1",
    maker_id="alice",
    maker_name="Alice",
    request_action="update",
    request_data="{}",
    request_time=Some(1000L),
    try_result=Some("ok"),
    cancel_action="cancel",
  )
  let err = Ok(
    rec.decide(
      checker_id="alice",
      checker_name="Alice",
      approve=true,
      check_time=Some(2000L),
    ),
  ) catch {
    e => Err(e)
  }
  assert_eq(err, Err(ESoDViolation("alice", "alice")))
}

///|
fn mk_lock() -> LockRecord {
  {
    lock_name: "order",
    lock_group: "trade",
    holder_id: "h1",
    expire_at: Some(1000L),
    lock_reason: Some("unit test"),
    lock_time: Some(500L),
    version: 3L,
  }
}

///|
test "LockRecord: resourceId = group + / + name (INV-L2)" {
  assert_eq(mk_lock().resource_id(), "trade/order")
}

///|
test "LockRecord: lease expiry judgment (INV-L3)" {
  let lock = mk_lock()
  assert_eq(lock.is_expired(999L), false)
  assert_eq(lock.is_expired(1000L), false)
  assert_eq(lock.is_expired(1001L), true)
  // expireAt 空 = 无租约约束（-1 空语义投影）
  let no_lease = { ..lock, expire_at: None, }
  assert_eq(no_lease.is_expired(99999L), false)
}

///|
test "LockRecord: renew success bumps version monotonically + rewrites expireAt (INV-L5)" {
  let lock = mk_lock()
  let r1 = lock.renew(holder_id="h1", now=900L, lease_ms=500L)
  assert_eq(r1.version, 4L)
  assert_eq(r1.expire_at, Some(1400L))
  // C2-002：回写后第二次续约继续成功
  let r2 = r1.renew(holder_id="h1", now=1300L, lease_ms=500L)
  assert_eq(r2.version, 5L)
  assert_eq(r2.expire_at, Some(1800L))
  assert_eq(r2.is_holding(holder_id="h1", version=5L), true)
}

///|
test "LockRecord: renew wrong holder rejected (INV-L5 / C2-001)" {
  let err = Ok(mk_lock().renew(holder_id="hacker", now=900L, lease_ms=500L)) catch {
    e => Err(e)
  }
  assert_eq(err, Err(ENotHolder("trade/order", "hacker")))
}

///|
test "LockRecord: renew after lease expiry rejected (INV-L5)" {
  let err = Ok(mk_lock().renew(holder_id="h1", now=1001L, lease_ms=500L)) catch {
    e => Err(e)
  }
  assert_eq(err, Err(ELeaseExpired("trade/order")))
}

///|
test "LockRecord: release wrong holder rejected — zombie old holder cannot delete new holder lock (INV-L6)" {
  // 模拟租约过期后锁行被重建：holderId 已换成 h2、version 归 0
  let rebuilt : LockRecord = { ..mk_lock(), holder_id: "h2", version: 0L, }
  // 旧持有者 h1 按旧凭证释放：holderId 条件不命中
  let e1 = Ok(rebuilt.release(holder_id="h1", version=0L)) catch { e => Err(e) }
  assert_eq(e1, Err(ENotHolder("trade/order", "h1")))
  // holderId 命中但 version 陈旧：条件删除 0 行
  let e2 = Ok(rebuilt.release(holder_id="h2", version=3L)) catch { e => Err(e) }
  assert_eq(e2, Err(EVersionsMismatch(0L, 3L)))
  // 持有者 + version 双匹配：释放成功
  assert_eq(rebuilt.release(holder_id="h2", version=0L), true)
  assert_eq(mk_lock().release(holder_id="h1", version=3L), true)
}

///|
test "LockRecord: is_holding mirrors isHoldingLock (lockerId + version) (INV-L4)" {
  let lock = mk_lock()
  assert_eq(lock.is_holding(holder_id="h1", version=3L), true)
  assert_eq(lock.is_holding(holder_id="h1", version=4L), false)
  assert_eq(lock.is_holding(holder_id="h2", version=3L), false)
}

///|
/// WI5 DELTA（闭裁决 (b) 切片）：Maker-Checker 审批状态机迁移面以注入闭包
/// 先例形观察——注入时钟闭包（checkTime）+ 注入批复策略闭包；整条走查
/// 覆盖 PENDING→APPROVED/REJECTED、终态不可再批复（ENotPending）、
/// REJECTED 回调入口与 version 单调（真实时间/存储=注入闭包，不落宿主）。
test "MakerChecker state machine walk: injected clock + policy closures (INV-M4/M5, WI5 DELTA)" {
  let clock = fn() -> Int64 { 2000L }
  let submit = fn(sid : String) -> MakerCheckerRecord {
    MakerCheckerRecord::submit(
      sid~,
      biz_obj_name="NopSysDict",
      biz_obj_id="d1",
      maker_id="alice",
      maker_name="Alice",
      request_action="update",
      request_data="{}",
      request_time=Some(1000L),
      try_result=Some("ok"),
      cancel_action="cancelUpdate",
    )
  }
  let approve = fn(
    r : MakerCheckerRecord,
  ) -> MakerCheckerRecord raise SysError {
    r.decide(
      checker_id="bob",
      checker_name="Bob",
      approve=true,
      check_time=Some(clock()),
    )
  }
  let reject = fn(r : MakerCheckerRecord) -> MakerCheckerRecord raise SysError {
    r.decide(
      checker_id="bob",
      checker_name="Bob",
      approve=false,
      check_time=Some(clock()),
      cb_err_code="CB-9",
      ce_err_msg="回调失败",
    )
  }
  let r = submit("r10")
  assert_eq(r.status, Pending)
  assert_eq(r.version, 0L)
  assert_eq(r.cancel_callback(), None)
  let ok = approve(r)
  assert_eq(ok.status, Approved)
  assert_eq(ok.version, 1L)
  assert_eq(ok.check_time, Some(2000L))
  // 终态：APPROVED 对任何批复策略都显式抛 ENotPending（状态机闭面）
  let again_a = Ok(approve(ok)) catch { e => Err(e) }
  assert_eq(again_a, Err(ENotPending("r10")))
  let again_r = Ok(reject(ok)) catch { e => Err(e) }
  assert_eq(again_r, Err(ENotPending("r10")))
  // REJECTED 分支：回调入口可见、version 同样单调 +1
  let no = reject(submit("r11"))
  assert_eq(no.status, Rejected)
  assert_eq(no.cancel_callback(), Some("cancelUpdate"))
  assert_eq(no.cb_err_code, Some("CB-9"))
  assert_eq(no.version, 1L)
}

///|
/// WI5 DELTA（闭裁决 (b) 切片）：锁租约边界断言——续约在 now == expireAt
/// 恰好放行（is_expired 严格小于）、过一 tick 显式 ELeaseExpired；续约后
/// 旧 version 凭证释放条件删除 0 行面（holderId+version 双条件）。
test "LockRecord lease boundary: renew at exact expireAt allowed, expired one tick later (INV-L3/L5/L6, WI5 DELTA)" {
  let lock = mk_lock()
  // 边界 now == expireAt：续约放行，version 单调 + expireAt 回写
  assert_eq(lock.is_expired(1000L), false)
  let at = lock.renew(holder_id="h1", now=1000L, lease_ms=400L)
  assert_eq(at.version, 4L)
  assert_eq(at.expire_at, Some(1400L))
  // 旧 version 凭证不再持有新 version 行
  assert_eq(at.is_holding(holder_id="h1", version=3L), false)
  assert_eq(at.is_holding(holder_id="h1", version=4L), true)
  // 真实时钟 = 注入 now 闭包：过一 tick 后续约显式拒绝
  let clock = fn() -> Int64 { 1401L }
  let err = Ok(at.renew(holder_id="h1", now=clock(), lease_ms=400L)) catch {
    e => Err(e)
  }
  assert_eq(err, Err(ELeaseExpired("trade/order")))
  // 续约后旧 version 释放 = 条件删除 0 行面；新 version 释放成功
  let e2 = Ok(at.release(holder_id="h1", version=3L)) catch { e => Err(e) }
  assert_eq(e2, Err(EVersionsMismatch(4L, 3L)))
  assert_eq(at.release(holder_id="h1", version=4L), true)
}
