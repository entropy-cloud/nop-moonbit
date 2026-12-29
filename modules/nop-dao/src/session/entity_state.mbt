/// nop-dao/session/entity_state：WI2 DELTA ①——上游 7 状态机枚举与谓词投影。
///
/// 上游探针（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`
/// @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，已验 HEAD 祖先；逐文件锚）：
/// - `nop-orm/src/main/java/io/nop/orm/OrmEntityState.java`：TRANSIENT/SAVING/
///   PROXY/MANAGED/MISSING/DELETING/DELETED + 谓词 isUnsaved（TRANSIENT|SAVING）/
///   isProxy/isAllowLoad（PROXY|MANAGED|DELETING）/isGone（MISSING|DELETING|
///   DELETED）/isManaged/isTransient/isSaving/isDeleting/isDeleted。
/// - 迁移规则（`session/OrmSessionImpl.java` 逐点）：
///   load→makeProxy 进 PROXY（load ~L462 委派 _makeProxy :886-898，identity map
///   命中即复用）；get：非 proxy 即返（gone→null ~L363）/proxy 走 internalLoad，
///   装载失败 markMissing L457 → MISSING；save 仅 TRANSIENT（L548-551
///   ERR_ORM_SAVE_ENTITY_NOT_TRANSIENT）→SAVING→MANAGED；update 仅 MANAGED
///   （ERR_ORM_UPDATE_ENTITY_NOT_MANAGED L580/603/645）；delete→DELETING→
///   DELETED（internalDelete L1072-1083 / persisterPostDelete L1264）；
///   internalAssemble 跳过 DELETING/DELETED（~L399）+ MANAGED 分支版本变更抛
///   ERR_ORM_ENTITY_VERSION_CHANGED（L414-426）。

///|
/// 上游 OrmEntityState 7 状态逐位投影
#derive(Eq, Debug)
pub(all) enum EntityState {
  Transient
  Saving
  Proxy
  Managed
  Missing
  Deleting
  Deleted
}

///|
/// isUnsaved：TRANSIENT | SAVING
pub fn EntityState::is_unsaved(self : EntityState) -> Bool {
  match self {
    Transient | Saving => true
    _ => false
  }
}

///|
/// isProxy
pub fn EntityState::is_proxy(self : EntityState) -> Bool {
  self is Proxy
}

///|
/// isAllowLoad：PROXY | MANAGED | DELETING
pub fn EntityState::is_allow_load(self : EntityState) -> Bool {
  match self {
    Proxy | Managed | Deleting => true
    _ => false
  }
}

///|
/// isGone：MISSING | DELETING | DELETED
pub fn EntityState::is_gone(self : EntityState) -> Bool {
  match self {
    Missing | Deleting | Deleted => true
    _ => false
  }
}

///|
/// isManaged
pub fn EntityState::is_managed(self : EntityState) -> Bool {
  self is Managed
}

///|
/// isTransient
pub fn EntityState::is_transient(self : EntityState) -> Bool {
  self is Transient
}

///|
/// isSaving
pub fn EntityState::is_saving(self : EntityState) -> Bool {
  self is Saving
}

///|
/// isDeleting
pub fn EntityState::is_deleting(self : EntityState) -> Bool {
  self is Deleting
}

///|
/// isDeleted
pub fn EntityState::is_deleted(self : EntityState) -> Bool {
  self is Deleted
}

///|
/// isMissing
pub fn EntityState::is_missing(self : EntityState) -> Bool {
  self is Missing
}
