/// nop-biz/crud：CrudBizModel 五方法最小面（裁决④）+ 注入 BizStore trait + tx 包裹（裁决⑤）。
///
/// 上游探锚（同 core.mbt 钉定 commit）：`nop-biz/src/main/java/io/nop/biz/crud/CrudBizModel.java`
/// 逐行——`get` L1068（@BizQuery，按 id 取）；`save` L584-586（@BizMutation，按主键
/// 存在性 insert-or-update，空 data 抛 ERR_BIZ_EMPTY_DATA_FOR_SAVE/UPDATE L149/151）；
/// `update` L898（@BizMutation，仅更新路径）；`delete` L1141-1142（@BizMutation，
/// 返回 Bool）；`findPage` L344-403（@BizQuery，PageBean{items, offset, limit, total}）。
/// 事务包裹：@BizMutation 经 `TransactionActionDecorator.decorate` 包
/// ITransactionTemplate.runInTransaction（L37-48）→ 本侧复用 nop-dao `Driver::with_tx`。
/// ORM session 域 = ISS-0009 外（ISS-0009→moonorm）。
///
/// INV-C1：存储经注入 `BizStore` trait（pub(open)，host/测试实现跨包可行）；
///   本包零具体存储实现。
/// INV-C2：`get` 按 id 取，未命中返回 None。
/// INV-C3：`save` 按 pk 在场性 insert-or-update；空 data 抛 EEmptyData。
/// INV-C4：`update` 仅更新路径（pk 必须在场；空 data 或 pk 缺失抛 EEmptyData）。
/// INV-C5：Mutation 三方法（save/update/delete）经 nop-dao `with_tx` 包裹；
///   body 失败 → rollback 且原始错误上行（INV-D2 复用）。
/// INV-C6：`delete` 返回 Bool；`find_page` 返回 PageBean{items, offset, limit, total}。

///|
/// 存储行类型：属性名 → 值（上游 Map<String,Object> data 面投影）。
/// BizStore trait：注入存储契约（INV-C1）。方法可抛 Error（存储失败沿链上行，
/// tx 包裹据此回滚；BizError 变体直接上行，上游 NopException 面投影）。
pub(open) trait BizStore {
  fn get(Self, String, String) -> Map[String, @vae.Value]? raise Error
  fn insert(Self, String, Map[String, @vae.Value]) -> Unit raise Error
  fn update(Self, String, Map[String, @vae.Value]) -> Unit raise Error
  fn delete(Self, String, String) -> Bool raise Error
  fn query(Self, String, Int32, Int32) -> (
    Array[Map[String, @vae.Value]],
    Int32,
  ) raise Error
}

///|
/// PageBean：findPage 分页形（上游 PageBean{items, offset, limit, total} 投影）。
#derive(Eq, Debug)
pub(all) struct PageBean {
  items : Array[Map[String, @vae.Value]]
  offset : Int32
  limit : Int32
  total : Int32
}

///|
/// CrudBiz：五方法最小面，实体模型 + 注入 store + 注入 driver（tx 面）。
pub struct CrudBiz {
  /// 实体模型（nop-orm-model typing；pk 名取 db_pk_name）
  entity : @mdl.OrmEntityModel
  /// 注入存储（INV-C1）
  store : &BizStore
  /// 注入事务面（nop-dao Driver，INV-C5）
  driver : &@drv.Driver
}

///|
pub fn CrudBiz::new(
  entity~ : @mdl.OrmEntityModel,
  store~ : &BizStore,
  driver~ : &@drv.Driver,
) -> CrudBiz {
  { entity, store, driver, }
}

///|
/// tx 包裹：body 经 nop-dao with_tx（INV-C5）；body 结果经 holder 带出（闭包可变
/// 捕获显式化）；body 失败 → with_tx rollback 并上行原始错误。
fn[T] CrudBiz::tx_wrap(
  self : CrudBiz,
  body : () -> T raise Error,
) -> T raise Error {
  let out : Array[T] = []
  @drv.with_tx(self.driver, fn() -> Unit raise Error {
    let v = body()
    out.push(v)
  })
  if out.length() == 0 {
    raise EUnknown("tx body produced no result")
  }
  out[0]
}

///|
/// get（上游 L1068 @BizQuery）：按 id 取，未命中 None（INV-C2）。无 tx 包裹。
pub fn CrudBiz::get(
  self : CrudBiz,
  id : String,
  ctx : ServiceContext,
) -> Map[String, @vae.Value]? raise Error {
  let _ = ctx
  BizStore::get(self.store, self.entity.name, id)
}

///|
/// save（上游 L584-586 @BizMutation）：空 data 抛 EEmptyData；按 pk 在场性
/// insert-or-update（INV-C3）；with_tx 包裹（INV-C5）。
pub fn CrudBiz::save(
  self : CrudBiz,
  data : Map[String, @vae.Value],
  ctx : ServiceContext,
) -> Map[String, @vae.Value] raise Error {
  let _ = ctx
  if data.is_empty() {
    raise EEmptyData(self.entity.name)
  }
  self.tx_wrap(fn() -> Map[String, @vae.Value] raise Error {
    match data.get(self.entity.db_pk_name) {
      Some(_) => BizStore::update(self.store, self.entity.name, data)
      None => BizStore::insert(self.store, self.entity.name, data)
    }
    data
  })
}

///|
/// update（上游 L898 @BizMutation）：仅更新路径——空 data 或 pk 缺失抛 EEmptyData
///（INV-C4）；with_tx 包裹（INV-C5）。
pub fn CrudBiz::update(
  self : CrudBiz,
  data : Map[String, @vae.Value],
  ctx : ServiceContext,
) -> Map[String, @vae.Value] raise Error {
  let _ = ctx
  if data.is_empty() {
    raise EEmptyData(self.entity.name)
  }
  if data.get(self.entity.db_pk_name) is None {
    raise EEmptyData(self.entity.name)
  }
  self.tx_wrap(fn() -> Map[String, @vae.Value] raise Error {
    BizStore::update(self.store, self.entity.name, data)
    data
  })
}

///|
/// delete（上游 L1141-1142 @BizMutation）：返回 Bool（INV-C6）；with_tx 包裹（INV-C5）。
pub fn CrudBiz::delete(
  self : CrudBiz,
  id : String,
  ctx : ServiceContext,
) -> Bool raise Error {
  let _ = ctx
  self.tx_wrap(fn() -> Bool raise Error {
    BizStore::delete(self.store, self.entity.name, id)
  })
}

///|
/// findPage（上游 L344-403 @BizQuery）：PageBean{items, offset, limit, total}
///（INV-C6）。无 tx 包裹。
pub fn CrudBiz::find_page(
  self : CrudBiz,
  offset : Int32,
  limit : Int32,
  ctx : ServiceContext,
) -> PageBean raise Error {
  let _ = ctx
  let (items, total) = BizStore::query(
    self.store,
    self.entity.name,
    offset,
    limit,
  )
  { items, offset, limit, total, }
}
