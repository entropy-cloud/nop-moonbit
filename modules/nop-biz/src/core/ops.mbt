/// nop-biz/ops：CrudBiz 九操作补齐面 + 批量参数上限 + 实体校验/扩展点投影
/// （WI3 DELTA ①②⑦；既有 CrudBiz 五方法面（INV-C1~C6）零重做，本文件为增量面）。
///
/// 上游探针（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`
/// @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，已验 HEAD 祖先；逐文件锚）：
/// - `nop-service-framework/nop-biz/.../CrudBizModel.java`：
///   findList L1718（@BizQuery，query 缺省不分页，List 返回）；findFirst L534；
///   updateByQuery L1561-1570（checkReadOnly → 空 data **先于任何变更** 返回 0 →
///   超限检查 → doUpdateMulti：逐实体 data+PROP_ID 更新，返回命中数）；
///   deleteByQuery L1625（超限检查 → 逐实体删除，返回数）；doUpdateMulti L1650+。
/// - `nop-persistence/nop-orm/.../IOrmTemplate.java`：saveOrUpdate L139（session
///   已存在 → update，否则新建——本侧以 pk 在场性投影）；findListByQuery L190/
///   findFirstByQuery L192（行源=宿主）；deleteById L204（`DELETE ... WHERE id`
///   的 executeUpdate 行数——本侧以 store.delete Bool → 1/0 投影）。
/// - 批量上限 `CrudBizModel.getMaxBatchSize` L474-480 + `checkMaxBatchSize`
///   L482-493：**有效上限 = max(CFG_BIZ_MAX_BATCH_SIZE, 实体级 EXT_MAX_BATCH_SIZE
///   覆写)**——覆写仅在**大于**配置值时抬升（不降限）；超过抛
///   `ERR_BIZ_BATCH_SIZE_EXCEEDS_LIMIT`（param: bizObjName/paramName/size/max）；
///   batchGet L1102-1105 消费位。配置值/实体覆写值 = 注入闭包（config=宿主）。
/// - 拦截器族消费位：pre* 短路 = 操作中止（上游 save/update/delete 前置
///   ProcessResult 检查面），post* 恒执行（见 interceptor.mbt INV-I2/I3）。
/// - 实体校验/扩展点：`invokeDefaultPrepareUpdate`/`invokeDefaultPrepareQuery`
///   钩子位（updateByQuery L1570 prepareUpdate 消费）——prepare 链按 order 升序
///   链式变换 data；校验失败 = prepare 抛 BizError 沿链上行。
///
/// 投影边界：查询过滤/排序（QueryBean/DQL）= 宿主域——by-query 族的命中行集经
/// `matched_ids` 注入闭包承载（纯逻辑面只钉定变更派发语义，闭裁决 (d)）。
///
/// INV-O1：`update_by_query` 空 data → 返回 0 且 **零 store 调用、零拦截器触发**
///   （上游 L1567-1568 no-op 先于超限检查与列表查询）。
/// INV-O2：`update_by_query`/`delete_by_query` 逐命中行派发：update 行 = data ∪
///   {pk: 行id}（doUpdateMulti 逐位）；delete 逐 id store.delete；返回派发行数。
/// INV-O3：`save_or_update`：pk 在场 → update 路径，缺席 → insert 路径
///   （IOrmTemplate.saveOrUpdate 语义投影）；空 data 抛 EEmptyData。
/// INV-O4：`delete_by_id` 返回 Int 行数投影（true→1 / false→0，上游 executeUpdate）。
/// INV-O5：`batch_save`：先 `check_max_batch_size`（超限响亮、零派发），逐行
///   save_or_update 语义派发，返回成功行数。
/// INV-O6：批量上限有效值 = max(配置闭包, 实体覆写闭包非空且更大者)——覆写只升
///   不降（getMaxBatchSize L477-479 逐位）。
/// INV-O7：mutation 族（save_or_update/update_by_query/delete_by_query/
///   delete_by_id/batch_save）派发拦截器：pre 于 store 调用前（Stop = 中止抛
///   EInterceptorAbort），post 于 store 调用后恒执行；query 族不触发 mutation 拦截器。
/// INV-O8：prepare 扩展点链按 order 升序链式变换 data（包内稳定插入排序），
///   异常沿链上行；`apply_entity_prepares` 为纯函数面。

///|
/// BizError 增量变体（WI3）：批量超限 + 拦截器中止（上游错误码
/// ERR_BIZ_BATCH_SIZE_EXCEEDS_LIMIT / ProcessResult 短路面投影）
/// 扩展自 core.mbt BizError（additive；见本文件头注 DELTA ②⑥）。

///|
/// 批量上限闭包面（INV-O6）：max_batch_size = CFG_BIZ_MAX_BATCH_SIZE 注入位；
/// ext_max_batch_size = 实体级 EXT_MAX_BATCH_SIZE 覆写注入位（None = 无覆写）
pub(all) struct BizLimits {
  max_batch_size : () -> Int32
  ext_max_batch_size : () -> Int32?
}

///|
/// 有效批量上限（INV-O6）：覆写仅在大于配置值时抬升
pub fn BizLimits::effective_max_batch_size(self : BizLimits) -> Int32 {
  let base = (self.max_batch_size)()
  match (self.ext_max_batch_size)() {
    Some(ext) => if ext > base { ext } else { base }
    None => base
  }
}

///|
/// checkMaxBatchSize（CrudBizModel L482-493 投影）：size > 有效上限 →
/// EBatchSizeExceedsLimit(bizObjName, paramName, size, max)；零派发前置门。
pub fn check_max_batch_size(
  limits : BizLimits,
  biz_obj_name : String,
  param_name : String,
  size : Int32,
) -> Unit raise Error {
  let max = BizLimits::effective_max_batch_size(limits)
  if size > max {
    raise EBatchSizeExceedsLimit(biz_obj_name, param_name, size, max)
  }
}

///|
/// prepare 扩展点（invokeDefaultPrepare* 钩子位投影）：order 升序链式变换
pub(all) struct EntityPrepare {
  order : Int32
  apply : (Map[String, @vae.Value]) -> Map[String, @vae.Value] raise BizError
}

///|
/// prepare 链应用（INV-O8）：order 升序（稳定插入排序）逐个变换 data；
/// 校验失败 = apply 抛 BizError 沿链上行不吞。
pub fn apply_entity_prepares(
  data : Map[String, @vae.Value],
  prepares : Array[EntityPrepare],
) -> Map[String, @vae.Value] raise BizError {
  let sorted = insertion_sort_by(prepares, fn(p) { p.order })
  let mut acc = data
  for p in sorted {
    acc = (p.apply)(acc)
  }
  acc
}

///|
/// 九操作补齐面：既有 CrudBiz 五方法之外的增量操作族（注入 store + 拦截器族 +
/// 批量上限闭包；真实 SQL 执行 = store 宿主实现，闭裁决 (d)）
pub struct CrudOps {
  /// 实体模型（pk 名取 db_pk_name；entity 名 = 拦截器 entity 维度）
  entity : @mdl.OrmEntityModel
  /// 注入存储（INV-C1 复用同一 trait，零新存储契约）
  store : &BizStore
  /// 拦截器族（INV-O7）
  interceptors : Array[OrmInterceptor]
  /// 批量上限闭包面（INV-O5/O6）
  limits : BizLimits
}

///|
pub fn CrudOps::new(
  entity~ : @mdl.OrmEntityModel,
  store~ : &BizStore,
  interceptors~ : Array[OrmInterceptor] = [],
  limits~ : BizLimits,
) -> CrudOps {
  { entity, store, interceptors, limits, }
}

///|
/// pre 拦截器派发：Stop = 中止抛 EInterceptorAbort（INV-O7）
fn CrudOps::fire_pre(self : CrudOps, event : OrmEvent) -> Unit raise BizError {
  let ok = dispatch_pre_event(self.interceptors, event, self.entity.name)
  if !ok {
    raise EInterceptorAbort(self.entity.name, event_key(event))
  }
}

///|
/// post 拦截器派发：恒全部执行（INV-I3/INV-O7）
fn CrudOps::fire_post(self : CrudOps, event : OrmEvent) -> Unit raise BizError {
  dispatch_post_event(self.interceptors, event, self.entity.name)
}

///|
/// findList（CrudBizModel L1718 投影）：列表返回，不分页语义 = store.query 全量窗
/// （过滤/排序 = 宿主域；无 tx 包裹，@BizQuery 面）
pub fn CrudOps::find_list(
  self : CrudOps,
  offset : Int32,
  limit : Int32,
  ctx : ServiceContext,
) -> Array[Map[String, @vae.Value]] raise Error {
  let _ = ctx
  let (items, _) = BizStore::query(self.store, self.entity.name, offset, limit)
  items
}

///|
/// findFirst（CrudBizModel L534 投影）：首行或 None（单行窗）
pub fn CrudOps::find_first(
  self : CrudOps,
  ctx : ServiceContext,
) -> Map[String, @vae.Value]? raise Error {
  let _ = ctx
  let (items, _) = BizStore::query(self.store, self.entity.name, 0, 1)
  if items.length() == 0 {
    None
  } else {
    Some(items[0])
  }
}

///|
/// findListByQuery（IOrmTemplate L190 投影）：行窗口由调用方显式给定（过滤/
/// 排序 = 宿主域，投影边界见头注）；@BizQuery 面无 tx、无 mutation 拦截器（INV-O7）
pub fn CrudOps::find_list_by_query(
  self : CrudOps,
  offset : Int32,
  limit : Int32,
  ctx : ServiceContext,
) -> Array[Map[String, @vae.Value]] raise Error {
  let _ = ctx
  let (items, _) = BizStore::query(self.store, self.entity.name, offset, limit)
  items
}

///|
/// findFirstByQuery（IOrmTemplate L192 投影）
pub fn CrudOps::find_first_by_query(
  self : CrudOps,
  ctx : ServiceContext,
) -> Map[String, @vae.Value]? raise Error {
  let _ = ctx
  let (items, _) = BizStore::query(self.store, self.entity.name, 0, 1)
  if items.length() == 0 {
    None
  } else {
    Some(items[0])
  }
}

///|
/// updateByQuery（CrudBizModel L1561-1570 + doUpdateMulti 投影）：空 data → 0
/// 且零 store 调用零拦截器（INV-O1）；逐命中行 data ∪ {pk: id} 更新（INV-O2）；
/// pre/post Update 拦截器逐行派发（INV-O7）；返回派发行数。
/// `matched_ids` = 命中行 id 集（宿主查询闭包承载，投影边界见头注）。
pub fn CrudOps::update_by_query(
  self : CrudOps,
  matched_ids : Array[String],
  data : Map[String, @vae.Value],
  ctx : ServiceContext,
) -> Int32 raise Error {
  let _ = ctx
  if data.is_empty() {
    return 0
  }
  let mut n = 0
  for id in matched_ids {
    self.fire_pre(PreUpdate)
    let row : Map[String, @vae.Value] = Map([])
    for k, v in data {
      row[k] = v
    }
    row[self.entity.db_pk_name] = @vae.VStr(id)
    BizStore::update(self.store, self.entity.name, row)
    self.fire_post(PostUpdate)
    n = n + 1
  }
  n
}

///|
/// deleteByQuery（CrudBizModel L1625 投影）：逐命中行 pre/post Delete 拦截器 +
/// store.delete（INV-O2/O7）；返回删除行数。
pub fn CrudOps::delete_by_query(
  self : CrudOps,
  matched_ids : Array[String],
  ctx : ServiceContext,
) -> Int32 raise Error {
  let _ = ctx
  let mut n = 0
  for id in matched_ids {
    self.fire_pre(PreDelete)
    let _ = BizStore::delete(self.store, self.entity.name, id)
    self.fire_post(PostDelete)
    n = n + 1
  }
  n
}

///|
/// saveOrUpdate（IOrmTemplate L139 投影）：pk 在场 → update，缺席 → insert
/// （INV-O3）；空 data 抛 EEmptyData；pre/post Save 拦截器 + 返回落位 data。
pub fn CrudOps::save_or_update(
  self : CrudOps,
  data : Map[String, @vae.Value],
  ctx : ServiceContext,
) -> Map[String, @vae.Value] raise Error {
  let _ = ctx
  if data.is_empty() {
    raise EEmptyData(self.entity.name)
  }
  self.fire_pre(PreSave)
  match data.get(self.entity.db_pk_name) {
    Some(_) => BizStore::update(self.store, self.entity.name, data)
    None => BizStore::insert(self.store, self.entity.name, data)
  }
  self.fire_post(PostSave)
  data
}

///|
/// deleteById（IOrmTemplate L204 投影）：store.delete Bool → 行数 1/0（INV-O4）；
/// pre/post Delete 拦截器（INV-O7）。
pub fn CrudOps::delete_by_id(
  self : CrudOps,
  id : String,
  ctx : ServiceContext,
) -> Int32 raise Error {
  let _ = ctx
  self.fire_pre(PreDelete)
  let deleted = BizStore::delete(self.store, self.entity.name, id)
  self.fire_post(PostDelete)
  if deleted {
    1
  } else {
    0
  }
}

///|
/// batchSaveOrUpdate/batchGet 上限消费位投影（CrudBizModel L1102-1105 +
/// checkMaxBatchSize L482-493）：先批量上限门（INV-O5，超限零派发），逐行
/// save_or_update 语义派发（含拦截器族），返回成功行数。
pub fn CrudOps::batch_save(
  self : CrudOps,
  list : Array[Map[String, @vae.Value]],
  ctx : ServiceContext,
) -> Int32 raise Error {
  let _ = ctx
  check_max_batch_size(self.limits, self.entity.name, "list", list.length())
  let mut n = 0
  for data in list {
    let _ = CrudOps::save_or_update(self, data, ctx)
    n = n + 1
  }
  n
}
