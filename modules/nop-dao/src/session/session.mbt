/// nop-dao/session：显式脏跟踪 Session——Evidence 候选 C「attach/set/flush 生成参数化
/// SqlDesc」面，语义为 05-persistence-boundary.md INV-S2（脏跟踪一致性）的 MoonBit
/// 最小投影（上游对照 `OrmSessionImpl.flush` 第 199-233 行裁定注释）。
///
/// 评审裁决③排除钉定（Non-Goals；ORM 运行时归宿=ISS-0009→moonorm，见 module map §6.3 注）：
/// - 回滚快照/值恢复（INV-S5 `reset` 语义）不落本包——快照/恢复是 porting-difficulties WI9 事务语义表的 `with_tx`
///   失败分支的必达动作，属 ORM session 完整语义；
/// - DELETE-marker flush（mark_deleted/删除出列）不落本包——仅 INSERT/UPDATE。
///
/// live probe 结果（2026-12-29 实测钉定）：`&Driver` trait 作为参数与 struct 字段在
/// 现行工具链均可用（nop-eql `with_tx(d : &Driver, ...)` 实态 + 本包
/// `Session.driver : &@driver.Driver` 编译通过）——Evidence「trait 不能直接作字段/参数类型
/// （须 `D : Driver` 泛型约束）」为 scratch 时代结论，已被实态反证过时。
///
/// INV-SE1（INV-S2 投影）：flush 成功后清空脏标记；flush 中 driver 执行失败时脏标记
///   保持（重试 flush 不被 `!dirty` 短路）；flush 窗口内新产生的脏修改（新表条目或
///   对已 flush 条目的再修改）不得被静默丢弃——按插入序保留至下一次 flush。
/// INV-SE2（INV-S3 投影）：flush 生成的 SqlDesc 全部参数化——占位符计数 ==
///   绑定值个数，值文本永不拼接进 SQL；本包仅生成 INSERT/UPDATE 两类。
/// INV-SE3：每表至多一个脏条目，脏集按首次登记序排列（flush 执行序）。
/// INV-SE4：错误面为有限枚举 `SessionError`（suberror）；driver 失败信号 = 行数
///   返回负值（driver 包 INV-D3 约定；Driver::execute 非 raising，上游 flush 失败
///   = driver 异常的投影降级，README 载）。
/// INV-SE5：表名/列名按安全标识符假定直接拼入文本——标识符引用/转义=方言表面，
///   方言表为后续 WI Non-Goal，本包不吸收方言差异。

///|
/// Session 错误面（INV-SE4）：flush 失败（driver 负行数）；WI3 增量变体见
/// cascade.mbt INV-CA1（version 乐观锁冲突投影）
#derive(Eq, Debug)
pub suberror SessionError {
  EFlushFailed(String)
  /// 上游 ERR_ORM_ENTITY_VERSION_CHANGED（OrmErrors.java L310；entity, id,
  /// oldVersion, newVersion）——WI3 DELTA ③
  EVersionChanged(String, String, Int64, Int64)
}

///|
/// 写入类别：attach 登记=Insert；set 新表登记=Update（见 INV-SE3/裁决③排除 DELETE）
#derive(Eq, Debug)
pub(all) enum WriteKind {
  Insert
  Update
}

///|
/// 脏条目：一表的待写字段集 + 修订号（rev 在每次登记时递增，供 flush 成功后的
/// 「窗口内新脏不丢弃」判定）
#derive(Eq, Debug)
pub(all) struct DirtyEntry {
  table : String
  mut kind : WriteKind
  mut fields : Array[(String, @vae.Value)]
  mut rev : Int32
}

///|
/// 显式脏跟踪 Session（候选 C）：驱动面经 `&Driver` 注入（live probe 实态）
pub struct Session {
  driver : &@driver.Driver
  mut dirty : Array[DirtyEntry]
}

///|
pub fn Session::new(driver : &@driver.Driver) -> Session {
  { driver, dirty: [], }
}

///|
/// 是否存在脏条目（INV-SE1：失败保脏 → 重试 flush 不被本判定短路）
pub fn Session::is_dirty(self : Session) -> Bool {
  self.dirty.length() > 0
}

///|
fn Session::find(self : Session, table : String) -> DirtyEntry? {
  for e in self.dirty {
    if e.table == table {
      return Some(e)
    }
  }
  None
}

///|
/// attach：登记新实体（Insert 语义）。同表重复 attach 覆盖字段集并保持插入位次
/// （INV-SE3），kind 复位 Insert。
pub fn Session::attach(
  self : Session,
  table : String,
  fields : Array[(String, @vae.Value)],
) -> Unit {
  match Session::find(self, table) {
    Some(e) => {
      e.kind = Insert
      e.fields = fields
      e.rev = e.rev + 1
    }
    None =>
      self.dirty.push(DirtyEntry::{ table, kind: Insert, fields, rev: 1, })
  }
}

///|
/// set：登记属性修改（Update 语义）。已存在条目（含 attach 的 Insert 条目）就地
/// 合并字段（同名字段覆盖）并递增 rev；未知表新建 Update 条目（追加插入序尾）。
pub fn Session::set(
  self : Session,
  table : String,
  field : String,
  value : @vae.Value,
) -> Unit {
  match Session::find(self, table) {
    Some(e) => {
      let mut replaced = false
      for i in 0..<e.fields.length() {
        if e.fields[i].0 == field {
          e.fields[i] = (field, value)
          replaced = true
          break
        }
      }
      if !replaced {
        e.fields.push((field, value))
      }
      e.rev = e.rev + 1
    }
    None =>
      self.dirty.push(DirtyEntry::{
        table,
        kind: Update,
        fields: [(field, value)],
        rev: 1,
      })
  }
}

///|
/// 参数化 SqlDesc 生成（INV-SE2）：INSERT INTO t (c1, c2) VALUES (?, ?) /
/// UPDATE t SET c1 = ?, c2 = ?；表/列名安全标识符假定（INV-SE5）
fn build_desc(e : DirtyEntry) -> @eql.SqlDesc {
  let sb = StringBuilder()
  let values : Array[@vae.Value] = []
  let mut qmarks = 0
  if e.kind is Insert {
    sb.write_string("INSERT INTO ")
    sb.write_string(e.table)
    sb.write_string(" (")
    for i, pair in e.fields {
      if i > 0 {
        sb.write_string(", ")
      }
      sb.write_string(pair.0)
      values.push(pair.1)
      qmarks = qmarks + 1
    }
    sb.write_string(") VALUES (")
    for i in 0..<qmarks {
      if i > 0 {
        sb.write_string(", ")
      }
      sb.write_string("?")
    }
    sb.write_string(")")
  } else {
    sb.write_string("UPDATE ")
    sb.write_string(e.table)
    sb.write_string(" SET ")
    for i, pair in e.fields {
      if i > 0 {
        sb.write_string(", ")
      }
      sb.write_string(pair.0)
      sb.write_string(" = ?")
      values.push(pair.1)
    }
  }
  @eql.SqlDesc::{ sql: sb.to_string(), values, }
}

///|
/// flush（INV-SE1）：按插入序逐条执行快照条目；任一条目失败（负行数）立即抛
/// `EFlushFailed` 且脏标记全量保持；全部成功后仅清除「快照时点且 rev 未变」的
/// 条目——flush 窗口内新登记/再修改的条目保留脏标记（不静默丢弃）。
pub fn Session::flush(self : Session) -> Unit raise SessionError {
  let snap : Array[(DirtyEntry, Int32)] = []
  for e in self.dirty {
    snap.push((e, e.rev))
  }
  for pair in snap {
    let rows = @driver.Driver::execute(self.driver, build_desc(pair.0))
    if rows < 0 {
      raise SessionError::EFlushFailed(pair.0.table)
    }
  }
  // 成功：仅清除快照条目且 rev 未在窗口内变化者；新条目/再修改条目保留
  let kept : Array[DirtyEntry] = []
  for e in self.dirty {
    let mut in_snap_unchanged = false
    for pair in snap {
      if pair.0.table == e.table && e.rev == pair.1 {
        in_snap_unchanged = true
        break
      }
    }
    if !in_snap_unchanged {
      kept.push(e)
    }
  }
  self.dirty = kept
}

///|
/// flush 的普通返回包装（测试/调用方判定面）
pub fn Session::try_flush(self : Session) -> Bool {
  try {
    Session::flush(self)
    true
  } catch {
    _ => false
  } noraise {
    _ => true
  }
}
