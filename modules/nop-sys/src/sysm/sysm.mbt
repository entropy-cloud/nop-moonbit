///|
/// 系统支撑模型投影：数据字典 / i18n / Maker-Checker / 分布式锁。
/// 契约来源（path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 下
/// nop-sys/nop-sys-dao/src/main/java/io/nop/sys/dao/：
/// entity/_gen/_NopSysDict.java、entity/_gen/_NopSysDictOption.java、
/// entity/_gen/_NopSysI18n.java、entity/_gen/_NopSysMakerCheckerRecord.java、
/// entity/_gen/_NopSysLock.java、dict/SysDictLoader.java、
/// i18n/SysI18nMessageLoader.java、lock/EntityResourceLockState.java、
/// lock/SysDaoResourceLockManager.java。

///|
/// SysError suberror 面（NopSysErrors + 投影守卫）。
#derive(Eq, Debug)
pub(all) suberror SysError {
  /// 字典名校验（PK 列 mandatory）。
  EEmptyDictName
  /// 重复 option value——value 倒序装载下重复值=装载歧义，显式拒绝。
  EDuplicateOptionValue(String, String)
  /// Maker-Checker：仅 PENDING 可批复（投影守卫——上游无状态 enum）。
  ENotPending(String)
  /// SoD maker≠checker 守卫（上游研究档 1.4 决策 2 硬约束）。
  ESoDViolation(String, String)
  /// 锁租约已过期（expireAt vs 注入 now）。
  ELeaseExpired(String)
  /// holderId 条件不满足（C2-001 源注释：重建行 version 恒 0，仅 version
  /// 条件会被旧持有者互斥无声破坏——续约/释放必须带 holderId 条件）。
  ENotHolder(String, String)
  /// version 条件不满足（条件更新 0 行投影）。
  EVersionsMismatch(Int64, Int64)
}

///|
/// INV-D1 Dict 扁平两层闭面（闭裁决 (b)）：_NopSysDict = dictName(PK)/
/// displayName（无 parentId——字典本体无层级）；groupName 为组内分组标签
/// 非父子层级。
#derive(Eq, Debug)
pub(all) struct DictOption {
  sid : String
  dict_id : String
  label : String
  value : String
  code_value : String?
  group_name : String?
  is_internal : Bool
  is_deprecated : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct Dict {
  dict_name : String
  display_name : String
  options : Array[DictOption]
}

///|
/// INV-D2 校验投影：dict_name 必填 + option value 唯一（SysDictLoader
/// value 倒序装载投影——重复值装载歧义显式拒绝）。
pub fn validate_dict(dict : Dict) -> Unit raise SysError {
  if dict.dict_name.length() == 0 {
    raise EEmptyDictName
  }
  let seen : Map[String, Bool] = Map([])
  for option in dict.options {
    if seen.contains(option.value) {
      raise EDuplicateOptionValue(dict.dict_name, option.value)
    }
    seen.set(option.value, true)
  }
}

///|
/// INV-D3 deprecated 过滤投影（SysDictLoader 映射 DictOptionBean.deprecated
/// 语义 + StringHelper.isYes 布尔投影）：isDeprecated=true 的选项不出现在
/// 有效选项集。
pub fn effective_options(dict : Dict) -> Array[DictOption] {
  let out : Array[DictOption] = []
  for option in dict.options {
    if !option.is_deprecated {
      out.push(option)
    }
  }
  out
}

///|
/// INV-I1 i18n 三元组闭面（闭裁决 (c)）：_NopSysI18n PK=(i18nKey,i18nLocale)
/// 复合键 + value，无嵌套命名空间结构。
#derive(Eq, Debug)
pub(all) struct I18nEntry {
  i18n_key : String
  i18n_locale : String
  value : String
}

///|
/// locale 分桶注册表（SysI18nMessageLoader.init :21-35 投影：
/// findAll → Map[locale][key]=value → 逐 locale registerMessages）。
#derive(Eq, Debug)
pub(all) struct I18nBuckets {
  buckets : Map[String, Map[String, String]]
}

///|
pub fn I18nBuckets::new() -> I18nBuckets {
  { buckets: Map([]), }
}

///|
/// INV-I2 注册投影：同 (locale,key) 后写覆盖（Map.put 语义，上游
/// map.put(i18nKey, value) 同形）。
pub fn I18nBuckets::register(
  self : I18nBuckets,
  entries : Array[I18nEntry],
) -> Unit {
  for entry in entries {
    let bucket = match self.buckets.get(entry.i18n_locale) {
      Some(b) => b
      None => {
        let b : Map[String, String] = Map([])
        self.buckets.set(entry.i18n_locale, b)
        b
      }
    }
    bucket.set(entry.i18n_key, entry.value)
  }
}

///|
/// INV-I3 按 locale 解析键：精确 locale 桶查找，缺键/缺桶返回 None。
/// 缺 locale → 默认 locale 回退语义 = 上游 I18nMessageManager 宿主单例
/// （README 降级注记，不臆造）。
pub fn I18nBuckets::lookup(
  self : I18nBuckets,
  locale : String,
  key : String,
) -> String? {
  match self.buckets.get(locale) {
    Some(bucket) => bucket.get(key)
    None => None
  }
}

///|
/// INV-M1 Maker-Checker 状态投影（闭裁决 (d)）：上游 status 为裸 int 列
/// （_app.orm.xml:241 仅「审批状态」INTEGER mandatory，无状态 enum、无显式
/// 迁移表）；checker 批复侧上游未实现。三态最小闭环=裁决投影。
#derive(Eq, Debug)
pub(all) enum MakerCheckerStatus {
  Pending
  Approved
  Rejected
}

///|
/// INV-M2 记录字段闭面：NopSysMakerCheckerRecord PROP 常量梯 23 字段
/// （sid/bizObjName/bizObjId/makerId/makerName/requestAction/requestData/
/// requestTime/checkerId/checkerName/checkTime/tryResult/inputPage/status/
/// cancelAction/cbErrCode/ceErrMsg/version/createdBy/createTime/updatedBy/
/// updateTime/remark）。
#derive(Eq, Debug)
pub(all) struct MakerCheckerRecord {
  sid : String
  biz_obj_name : String
  biz_obj_id : String
  maker_id : String
  maker_name : String
  request_action : String
  request_data : String
  request_time : Int64?
  checker_id : String?
  checker_name : String?
  check_time : Int64?
  try_result : String?
  input_page : String?
  status : MakerCheckerStatus
  cancel_action : String
  cb_err_code : String?
  ce_err_msg : String?
  version : Int64
  created_by : String
  create_time : Int64?
  updated_by : String
  update_time : Int64?
  remark : String?
}

///|
/// 提交投影：try 语义已执行（MakerCheckerTryServiceAction.invoke 实际执行
/// 业务 action :40-69），落审批表 = PENDING。
pub fn MakerCheckerRecord::submit(
  sid~ : String,
  biz_obj_name~ : String,
  biz_obj_id~ : String,
  maker_id~ : String,
  maker_name~ : String,
  request_action~ : String,
  request_data~ : String,
  request_time~ : Int64?,
  try_result~ : String?,
  cancel_action~ : String,
  input_page~ : String? = None,
) -> MakerCheckerRecord {
  {
    sid,
    biz_obj_name,
    biz_obj_id,
    maker_id,
    maker_name,
    request_action,
    request_data,
    request_time,
    checker_id: None,
    checker_name: None,
    check_time: None,
    try_result,
    input_page,
    status: Pending,
    cancel_action,
    cb_err_code: None,
    ce_err_msg: None,
    version: 0L,
    created_by: maker_id,
    create_time: request_time,
    updated_by: maker_id,
    update_time: request_time,
    remark: None,
  }
}

///|
/// INV-M4 批复投影（PENDING→APPROVED/REJECTED）：守卫 ①仅 PENDING 可批复
/// ②SoD maker≠checker（上游研究档 1.4 决策 2 硬约束）。REJECTED 携带
/// 回调错误面 cbErrCode/ceErrMsg（ORM _app.orm.xml:243-250 源注释）。
pub fn MakerCheckerRecord::decide(
  self : MakerCheckerRecord,
  checker_id~ : String,
  checker_name~ : String,
  approve~ : Bool,
  check_time~ : Int64?,
  cb_err_code? : String,
  ce_err_msg? : String,
) -> MakerCheckerRecord raise SysError {
  if !(self.status == Pending) {
    raise ENotPending(self.sid)
  }
  if checker_id == self.maker_id {
    raise ESoDViolation(self.maker_id, checker_id)
  }
  let status = if approve { Approved } else { Rejected }
  {
    ..self,
    checker_id: Some(checker_id),
    checker_name: Some(checker_name),
    check_time,
    status,
    cb_err_code,
    ce_err_msg,
    version: self.version + 1L,
    updated_by: checker_id,
    update_time: check_time,
  }
}

///|
/// INV-M5 拒绝回调投影：REJECTED 触发 cancelAction 回调（cancelAction 列；
/// 回调执行本身=宿主，此处仅投影回调入口名），APPROVED 无回调。
pub fn MakerCheckerRecord::cancel_callback(
  self : MakerCheckerRecord,
) -> String? {
  if self.status == Rejected {
    Some(self.cancel_action)
  } else {
    None
  }
}

///|
/// INV-L1 锁记录闭面（闭裁决 (e)）：_NopSysLock lockName+lockGroup 复合 PK
/// （PK_PROP_NAMES :81）/lockTime/expireAt/lockReason/holderId/holderAdder/
/// appId/version——lease=holderId+expireAt，fencing=version 单调。
#derive(Eq, Debug)
pub(all) struct LockRecord {
  lock_name : String
  lock_group : String
  holder_id : String
  expire_at : Int64?
  lock_reason : String?
  lock_time : Int64?
  version : Int64
}

///|
/// INV-L2 resourceId = lockGroup + "/" + lockName
/// （EntityResourceLockState.getResourceId :19-21）。
pub fn LockRecord::resource_id(self : LockRecord) -> String {
  let buf = StringBuilder()
  buf.write_string(self.lock_group)
  buf.write_char('/')
  buf.write_string(self.lock_name)
  buf.to_string()
}

///|
/// INV-L3 租约过期判定：expireAt 非空且 < now（expireAt 空 = 无租约约束，
/// EntityResourceLockState -1 空语义 :34-37 投影）。
pub fn LockRecord::is_expired(self : LockRecord, now : Int64) -> Bool {
  match self.expire_at {
    Some(expire_at) => expire_at < now
    None => false
  }
}

///|
/// INV-L4 isHoldingLock 投影（SysDaoResourceLockManager :252-262）：
/// lockerId 相等 && version 相等。
pub fn LockRecord::is_holding(
  self : LockRecord,
  holder_id~ : String,
  version~ : Int64,
) -> Bool {
  self.holder_id == holder_id && self.version == version
}

///|
/// INV-L5 条件续约投影（tryResetLease :229-255）：条件 =
/// (lockName, lockGroup, holderId, version)；不满足 holderId → ENotHolder
/// （C2-001：重建行 version 恒 0，仅 version 条件会被旧持有者无声续约——
/// holderId 条件必带）；version 不匹配 → 条件更新 0 行 = EVersionsMismatch；
/// 租约已过期 → ELeaseExpired；成功 → version+1 单调、expireAt=now+lease
/// 回写内存实体（C2-002 :248-250：不回写则第二次续约必败）。
pub fn LockRecord::renew(
  self : LockRecord,
  holder_id~ : String,
  now~ : Int64,
  lease_ms~ : Int64,
) -> LockRecord raise SysError {
  if self.is_expired(now) {
    raise ELeaseExpired(self.resource_id())
  }
  if self.holder_id != holder_id {
    raise ENotHolder(self.resource_id(), holder_id)
  }
  { ..self, version: self.version + 1L, expire_at: Some(now + lease_ms), }
}

///|
/// INV-L6 条件释放投影（releaseLock :264-281）：删除条件 =
/// (lockName, lockGroup, holderId, version) 双条件；holderId 不匹配 →
/// ENotHolder（源注释：租约过期后旧持有者 unlock 会删掉新持有者的锁——
/// 互斥破坏，必须带 holderId 条件）；version 不匹配 → 条件删除 0 行 =
/// EVersionsMismatch；匹配 → 行删除成功。
pub fn LockRecord::release(
  self : LockRecord,
  holder_id~ : String,
  version~ : Int64,
) -> Bool raise SysError {
  if self.holder_id != holder_id {
    raise ENotHolder(self.resource_id(), holder_id)
  }
  if self.version != version {
    raise EVersionsMismatch(self.version, version)
  }
  true
}
