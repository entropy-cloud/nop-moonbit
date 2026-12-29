/// nop-dao/session/entity_cache：WI2 DELTA ②——identity map 投影。
///
/// 上游锚：`session/OrmSessionEntityCache.java`——LinkedHashMap idToEntities
/// 按 entityName 分桶（插入序 = flush forEachDirty 遍历序）；本面以
/// `Array[SessionEntity]` 插入序承载 LinkedHashMap 语义，(entity_name, id)
/// 复合键 = 上游 (entityName, id) 查取位。
///
/// INV-EC1：同 (entity_name, id) 重复 put 幂等——保留首次插入位次与实体对象
/// （identity map 命中复用，_makeProxy L890-893 cache 命中即返）。
/// INV-EC2：remove/remove_all/clear 对应 evict/evictAll/clear（OrmSessionImpl
/// L331-345）；remove_all 按 entityName 清桶，clear 全清。

///|
/// 会话实体占位：状态机 + 已装载属性面（上游 IOrmEntity 会话侧投影位）
pub(all) struct SessionEntity {
  entity_name : String
  id : String
  mut state : EntityState
  mut props : Map[String, @vae.Value]
  mut inited : Map[String, Bool]
  mut dirty : Bool
}

///|
/// identity map（上游 OrmSessionEntityCache 投影；插入序 = flush 遍历序）
pub struct EntityCache {
  mut entries : Array[SessionEntity]
}

///|
pub fn EntityCache::new() -> EntityCache {
  { entries: [], }
}

///|
/// 按 (entity_name, id) 查取（上游 cache.get(entityName, id) 位）
pub fn EntityCache::get(
  self : EntityCache,
  entity_name : String,
  id : String,
) -> SessionEntity? {
  for e in self.entries {
    if e.entity_name == entity_name && e.id == id {
      return Some(e)
    }
  }
  None
}

///|
/// contains
pub fn EntityCache::contains(
  self : EntityCache,
  entity_name : String,
  id : String,
) -> Bool {
  EntityCache::get(self, entity_name, id) is Some(_)
}

///|
/// 登记（INV-EC1 幂等：命中即保留原对象与位次）
pub fn EntityCache::put(self : EntityCache, e : SessionEntity) -> Unit {
  match EntityCache::get(self, e.entity_name, e.id) {
    Some(_) => ()
    None => self.entries.push(e)
  }
}

///|
/// evict：移除单实体（L336 cache.remove）
pub fn EntityCache::remove(self : EntityCache, e : SessionEntity) -> Bool {
  let kept : Array[SessionEntity] = []
  let mut removed = false
  for x in self.entries {
    if x.entity_name == e.entity_name && x.id == e.id {
      removed = true
    } else {
      kept.push(x)
    }
  }
  self.entries = kept
  removed
}

///|
/// evictAll：按 entityName 清桶（L340 cache.removeAll），返回移除数
pub fn EntityCache::remove_all(
  self : EntityCache,
  entity_name : String,
) -> Int32 {
  let kept : Array[SessionEntity] = []
  let mut removed = 0
  for x in self.entries {
    if x.entity_name == entity_name {
      removed = removed + 1
    } else {
      kept.push(x)
    }
  }
  self.entries = kept
  removed
}

///|
/// clear：全清（L345 cache.clear）
pub fn EntityCache::clear(self : EntityCache) -> Unit {
  self.entries = []
}
