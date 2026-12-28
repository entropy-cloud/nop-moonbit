/// interceptor 测试矩阵（WI3 DELTA ⑥）：order 升序分发 + 稳定序（INV-I1）、
/// pre 族首 Stop 短路（INV-I2）、post 族恒全部执行（INV-I3）、异常上行（INV-I4）、
/// XPL loader 分组+逐 entity order 排序 + isEmpty + 事件分发（INV-I5）。

///|
/// 事件捕获助手：拦截器 handle 包装为日志写入（供分发序断言）
fn recording_ic(
  order : Int32,
  name : String,
  log : Array[String],
  stop_on~ : OrmEvent? = None,
) -> OrmInterceptor {
  {
    order,
    name,
    handle: fn(event, entity) -> ProcessOutcome {
      let _ = entity
      log.push("\{name}:\{event_key(event)}")
      match stop_on {
        Some(e) => if e == event { return Stop }
        None => ()
      }
      Continue
    },
  }
}

///|
test "pre 族 order 升序分发且同 order 稳定（INV-I1）" {
  let log : Array[String] = []
  let ics = [
    recording_ic(10, "b", log),
    recording_ic(0, "a", log),
    recording_ic(10, "c", log),
  ]
  let ok = dispatch_pre_event(ics, PreSave, "User")
  assert_eq(ok, true)
  assert_eq(log, ["a:preSave", "b:preSave", "c:preSave"])
}

///|
test "pre 族首个 Stop 短路：后续拦截器不执行（INV-I2）" {
  let log : Array[String] = []
  let ics = [
    recording_ic(0, "a", log),
    recording_ic(5, "stopper", log, stop_on=Some(PreUpdate)),
    recording_ic(9, "c", log),
  ]
  let ok = dispatch_pre_event(ics, PreUpdate, "User")
  assert_eq(ok, false)
  assert_eq(log, ["a:preUpdate", "stopper:preUpdate"])
}

///|
test "post 族恒全部执行不短路（INV-I3）" {
  let log : Array[String] = []
  let ics = [
    recording_ic(0, "a", log, stop_on=Some(PostDelete)),
    recording_ic(1, "b", log),
  ]
  let _ = dispatch_post_event(ics, PostDelete, "User")
  assert_eq(log, ["a:postDelete", "b:postDelete"])
}

///|
test "拦截器异常沿链上行不吞（INV-I4）" {
  let boom : OrmInterceptor = {
    order: 0,
    name: "boom",
    handle: fn(_event, _entity) -> ProcessOutcome raise BizError {
      raise EUnknown("boom")
    },
  }
  let err = catch_biz(fn() -> Unit raise BizError {
    let _ = dispatch_pre_event([boom], PreSave, "User")
  })
  assert_eq(err, Some(EUnknown("boom")))
}

///|
test "XPL loader：event→entity 分组 + 逐 entity order 稳定排序（INV-I5）" {
  let log : Array[String] = []
  let mk = fn(order : Int32, tag : String) -> InterceptorAction {
    {
      event: PreSave,
      entity: "User",
      order,
      run: fn(entity) {
        let _ = entity
        log.push(tag)
      },
    }
  }
  let ic = load_xpl_interceptor([mk(10, "late"), mk(1, "early"), mk(5, "mid")])
  assert_eq(ic.is_empty(), false)
  let _ = XplOrmInterceptor::dispatch(ic, PreSave, "User")
  assert_eq(log, ["early", "mid", "late"])
}

///|
test "XPL loader：entity 维度精确分发 + 空表 isEmpty（INV-I5）" {
  let log : Array[String] = []
  let acts : Array[InterceptorAction] = [
    {
      event: PostLoad,
      entity: "Order",
      order: 0,
      run: fn(entity) {
        let _ = entity
        log.push("order-loaded")
      },
    },
  ]
  let ic = load_xpl_interceptor(acts)
  assert_eq(ic.is_empty(), false)
  // 其他实体/其他事件：零触发
  let _ = XplOrmInterceptor::dispatch(ic, PostLoad, "User")
  let _ = XplOrmInterceptor::dispatch(ic, PreSave, "Order")
  assert_eq(log, [])
  let _ = XplOrmInterceptor::dispatch(ic, PostLoad, "Order")
  assert_eq(log, ["order-loaded"])
  // 空条目流 = 空 XPL 拦截器（XplOrmInterceptor.isEmpty 逐层判定）
  assert_eq(load_xpl_interceptor([]).is_empty(), true)
}

///|
test "XPL 拦截器聚合为通用拦截器：pre 恒 Continue，动作仍编排（INV-I5 收尾）" {
  let log : Array[String] = []
  let ic = load_xpl_interceptor([
    {
      event: PreSave,
      entity: "User",
      order: 0,
      run: fn(entity) {
        let _ = entity
        log.push("xpl:\{entity}")
      },
    },
  ])
  let wrapped = XplOrmInterceptor::to_interceptor(ic, 5)
  assert_eq(wrapped.order, 5)
  let ok = dispatch_pre_event([wrapped], PreSave, "User")
  assert_eq(ok, true)
  assert_eq(log, ["xpl:User"])
}
