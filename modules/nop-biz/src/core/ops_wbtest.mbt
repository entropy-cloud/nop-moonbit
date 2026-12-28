/// ops 测试矩阵（WI3 DELTA ①②⑦）：find_list/find_first/by-query 行窗、
/// update_by_query 空 data no-op（INV-O1）、逐行派发 data∪{pk}（INV-O2）、
/// save_or_update insert/update 分支（INV-O3）、delete_by_id 行数（INV-O4）、
/// batch_save 上限门（INV-O5/O6：覆写只升不降 + 超限零派发）、拦截器
/// pre/post 派发序与中止（INV-O7）、prepare 链 order+异常上行（INV-O8）。
/// 复用同包 core_wbtest 的 StubStore/test_entity/row_of/catch_biz/catch_err。

///|
/// 拦截器记录型 OrmInterceptor（含事件日志，供派发序断言）
fn crud_recording_ic(
  order : Int32,
  tag : String,
  log : Array[String],
  stop_on~ : OrmEvent? = None,
) -> OrmInterceptor {
  {
    order,
    name: tag,
    handle: fn(event, entity) -> ProcessOutcome {
      let _ = entity
      log.push("\{tag}:\{event_key(event)}")
      match stop_on {
        Some(e) => if e == event { return Stop }
        None => ()
      }
      Continue
    },
  }
}

///|
/// BizLimits 构造助手
fn limits_of(base : Int32, ext~ : Int32? = None) -> BizLimits {
  { max_batch_size: fn() { base }, ext_max_batch_size: fn() { ext }, }
}

///|
fn ops_with(
  store : &BizStore,
  ics~ : Array[OrmInterceptor] = [],
  limits~ : BizLimits = limits_of(100),
) -> CrudOps {
  CrudOps::new(entity=test_entity(), store~, interceptors=ics, limits~)
}

///|
test "find_list/find_first：列表与首行投影（DELTA ①）" {
  let st = stub_store()
  st.rows.push(("1", row_of("1")))
  st.rows.push(("2", row_of("2")))
  let ops = ops_with(st)
  let all = CrudOps::find_list(ops, 0, 10, ServiceContext::new())
  assert_eq(all.length(), 2)
  let page = CrudOps::find_list(ops, 1, 1, ServiceContext::new())
  assert_eq(page.length(), 1)
  let first = CrudOps::find_first(ops, ServiceContext::new())
  assert_eq(first, Some(row_of("1")))
}

///|
test "find_list_by_query/find_first_by_query：显式行窗（DELTA ①）" {
  let st = stub_store()
  st.rows.push(("1", row_of("1")))
  let ops = ops_with(st)
  let rows = CrudOps::find_list_by_query(ops, 0, 1, ServiceContext::new())
  assert_eq(rows.length(), 1)
  let f = CrudOps::find_first_by_query(ops, ServiceContext::new())
  assert_eq(f, Some(row_of("1")))
}

///|
test "update_by_query 空 data：返回 0 且零 store 调用零拦截器（INV-O1）" {
  let st = stub_store()
  st.rows.push(("1", row_of("1")))
  let log : Array[String] = []
  let ops = ops_with(st, ics=[crud_recording_ic(0, "ic", log)])
  let empty : Map[String, @vae.Value] = Map([])
  let n = CrudOps::update_by_query(ops, ["1"], empty, ServiceContext::new())
  assert_eq(n, 0)
  assert_eq(st.log, [])
  assert_eq(log, [])
}

///|
test "update_by_query 逐行派发：data∪{pk:id} + pre/post Update 序（INV-O2/O7）" {
  let st = stub_store()
  st.rows.push(("1", row_of("1")))
  st.rows.push(("2", row_of("2")))
  let log : Array[String] = []
  let ops = ops_with(st, ics=[crud_recording_ic(0, "ic", log)])
  let data : Map[String, @vae.Value] = Map([("status", @vae.VStr("off"))])
  let n = CrudOps::update_by_query(ops, ["1", "2"], data, ServiceContext::new())
  assert_eq(n, 2)
  // 拦截器序：逐行 pre→post（行间不交叉）
  assert_eq(log, [
    "ic:preUpdate", "ic:postUpdate", "ic:preUpdate", "ic:postUpdate",
  ])
  // 行内容 = data ∪ {pk: 行id}
  assert_eq(st.rows.length(), 2)
  assert_eq(st.rows[0].1.get("status"), Some(@vae.VStr("off")))
  assert_eq(st.rows[0].1.get("id"), Some(@vae.VStr("1")))
}

///|
test "delete_by_query：逐行删除计数 + pre/post Delete（INV-O2/O7）" {
  let st = stub_store()
  st.rows.push(("1", row_of("1")))
  st.rows.push(("2", row_of("2")))
  let log : Array[String] = []
  let ops = ops_with(st, ics=[crud_recording_ic(0, "ic", log)])
  let n = CrudOps::delete_by_query(ops, ["1", "missing"], ServiceContext::new())
  assert_eq(n, 2)
  assert_eq(st.rows.length(), 1)
  assert_eq(st.rows[0].0, "2")
  assert_eq(log, [
    "ic:preDelete", "ic:postDelete", "ic:preDelete", "ic:postDelete",
  ])
}

///|
test "save_or_update：pk 在场 update / 缺席 insert / 空 data 响亮（INV-O3）" {
  let st = stub_store()
  let ops = ops_with(st)
  let no_pk : Map[String, @vae.Value] = Map([("name", @vae.VStr("n"))])
  let with_pk : Map[String, @vae.Value] = Map([("id", @vae.VStr("9"))])
  let _ = CrudOps::save_or_update(ops, no_pk, ServiceContext::new())
  assert_eq(st.log, ["insert"])
  let _ = CrudOps::save_or_update(ops, with_pk, ServiceContext::new())
  assert_eq(st.log, ["insert", "update"])
  let err = catch_err(fn() -> Unit raise {
    let _ = CrudOps::save_or_update(ops, Map([]), ServiceContext::new())
  })
  match err {
    Some(EEmptyData("User")) => assert_true(true)
    _ => assert_true(false)
  }
}

///|
test "delete_by_id：Bool → 行数 1/0 投影（INV-O4）" {
  let st = stub_store()
  st.rows.push(("1", row_of("1")))
  let ops = ops_with(st)
  assert_eq(CrudOps::delete_by_id(ops, "1", ServiceContext::new()), 1)
  assert_eq(CrudOps::delete_by_id(ops, "1", ServiceContext::new()), 0)
}

///|
test "batch_save 超限响亮且零派发（INV-O5）" {
  let st = stub_store()
  let ops = ops_with(st, limits=limits_of(2))
  let rows = [row_of("1"), row_of("2"), row_of("3")]
  let err = catch_err(fn() -> Unit raise {
    let _ = CrudOps::batch_save(ops, rows, ServiceContext::new())
  })
  match err {
    Some(EBatchSizeExceedsLimit("User", "list", 3, 2)) => assert_true(true)
    _ => assert_true(false)
  }
  assert_eq(st.log, [])
}

///|
test "批量上限有效值 = max(config, ext)：覆写只升不降（INV-O6）" {
  // 覆写 > 配置：抬升
  assert_eq(BizLimits::effective_max_batch_size(limits_of(5, ext=Some(20))), 20)
  // 覆写 <= 配置：不降限，仍取配置值（getMaxBatchSize L477-479 逐位）
  assert_eq(BizLimits::effective_max_batch_size(limits_of(5, ext=Some(3))), 5)
  // 无覆写
  assert_eq(BizLimits::effective_max_batch_size(limits_of(5)), 5)
}

///|
test "拦截器 pre Stop 中止操作：EInterceptorAbort 且 store 零调用（INV-O7）" {
  let st = stub_store()
  let log : Array[String] = []
  let ops = ops_with(st, ics=[
    crud_recording_ic(0, "gate", log, stop_on=Some(PreSave)),
  ])
  let err = catch_err(fn() -> Unit raise {
    let _ = CrudOps::save_or_update(ops, row_of("1"), ServiceContext::new())
  })
  match err {
    Some(EInterceptorAbort("User", "preSave")) => assert_true(true)
    _ => assert_true(false)
  }
  assert_eq(st.log, [])
  assert_eq(log, ["gate:preSave"])
}

///|
test "prepare 扩展点链：order 升序链式变换 + 异常上行（INV-O8）" {
  let add_field = fn(
    order : Int32,
    tag : String,
    log : Array[String],
  ) -> EntityPrepare {
    {
      order,
      apply: fn(data) {
        log.push(tag)
        let out : Map[String, @vae.Value] = Map([])
        for k, v in data {
          out[k] = v
        }
        out[tag] = @vae.VInt(1L)
        out
      },
    }
  }
  let log : Array[String] = []
  let out = apply_entity_prepares(row_of("1"), [
    add_field(10, "second", log),
    add_field(0, "first", log),
  ])
  assert_eq(log, ["first", "second"])
  assert_eq(out.get("first"), Some(@vae.VInt(1L)))
  // 校验失败 = prepare 抛 BizError 沿链上行
  let rejecting : EntityPrepare = {
    order: 0,
    apply: fn(_data) -> Map[String, @vae.Value] raise BizError {
      raise EEmptyData("User")
    },
  }
  let err = catch_biz(fn() -> Unit raise BizError {
    let _ = apply_entity_prepares(row_of("1"), [rejecting])
  })
  assert_eq(err, Some(EEmptyData("User")))
}
