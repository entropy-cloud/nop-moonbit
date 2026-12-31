/// nop-dao/slice：WI8 DELTA ③——端到端竖切片桥接 DB（注入 Driver + 确定性内存
/// 桥，MockDriver 先例形；duckdb tabular 为可选形态非强制——裁定 3）。
///
/// 上游锚（@ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）：
/// - `nop-persistence/nop-orm/src/main/java/io/nop/orm/impl/...` 会话读写路径
///   （WI2 OrmSessionImpl 实名锚沿用）——本面复用既有 session/txn/tenant 面，
///   只补桥接底座，零第二套语义。
/// - 桥接形 = 裁定 3：注入 `Driver`（nop-dao kernel 面正源）+ 确定性内存桥
///   （`BridgeDriver` 解析 session flush 派发的参数化 SqlDesc 落内存行集 +
///   脚本化 SELECT 结果集）；`nop-duckdb` tabular 桥为可选形态，本面不消费。
/// - live DB 键不设（裁定 5：NOP_PG_LIVE_TESTS 不设，live 面归 db-schema 矩阵）。
///
/// INV-SL1（确定性）：桥对同一 SqlDesc 序产生同一内存状态——INSERT/UPDATE 按
/// session 生成的参数化 SQL 文本前缀解析表名与列位；SELECT 按脚本化结果集
/// 精确匹配（sql 文本全等）返回。
/// INV-SL2（错误投影注入）：`fail_rows` 注入负行数（driver 包 INV-D3 失败信号
/// 约定），flush 失败错误投影经既有 `SessionError::EFlushFailed` 承载。
/// INV-SL3（WI9 carrier 消费兑现）：二级缓存/失效/事件投影/批量一致性已由
/// WI9 交付（`src/cache` 包 + `src/cache/README.mbt.md`）；`WI9_CACHE_CARRIER`
/// 占位声明升级为真实 face 披露（占位→实现差异：WI8 时点仅声明不实现，WI9
/// 落 region/键形态/读写穿透/失效/fence-CAS/租户与逻辑删除交互/批量一致性/
/// 宿主边界登记表，wire 消费 nop-cache `Cache` trait）；竖切片缓存可观察位
/// 经 `slice_cached_props` 走真实二级缓存面（一级命中优先 + 读穿透）。
/// INV-SL4（case 表双承载）：case 表权威面在 `modules/nop-dao/README.mbt.md`
/// 竖切片节（裁定 4），计划存摘要；本包测试逐 case 逐字可观察断言。

///|
/// WI9 缓存可观察位（INV-SL3 消费兑现：占位→真实 face 披露）
pub const WI9_CACHE_CARRIER : String = "WI9 cache delivered: src/cache region/key/read-through/invalidation face (placeholder consumed)"

///|
/// 竖切片二级缓存读位（INV-SL3 wire 消费 src/cache 面）：store 按模型位 +
/// 显式开关取 region；一级命中优先（session identity map 命中投影即返）；
/// 未命中走 region 读穿透（键形态 cache_key：租户前缀复合键 /
/// isGlobalUniqueId 免前缀）；region 关（None）直接 loader。
pub fn slice_cached_props(
  store : @cache.GlobalCacheStore,
  bits : @cache.EntityCacheModelBits,
  session_hit : Map[String, @vae.Value]?,
  tenant_id : String?,
  global_unique_id : Bool,
  id_string : String,
  loader : (String) -> Map[String, @vae.Value]?,
) -> Map[String, @vae.Value]? {
  let key = @cache.cache_key(id_string, tenant_id, global_unique_id)
  match @cache.GlobalCacheStore::region_for(store, bits) {
    Some(r) => @cache.resolve_props(session_hit, Some(r), key, loader)
    None => loader(key)
  }
}

///|
/// 确定性内存桥 Driver（INV-SL1）：解析 INSERT/UPDATE 落内存行集 + 脚本化
/// SELECT 结果集 + 负行数失败注入（INV-SL2）。
pub struct BridgeDriver {
  log : Array[@driver.DriverEvent]
  /// 表→行集（内存桥存储；行 = 列名→值）
  store : Map[String, Array[Map[String, @vae.Value]]]
  /// 脚本化 SELECT 结果集（sql 文本全等 → 行集）
  scripted : Map[String, Array[Map[String, @vae.Value]]]
  /// 负行数失败注入（sql 前缀 → 返回行数；INV-SL2）
  fail_rows : Map[String, Int32]
}

///|
pub fn BridgeDriver::new() -> BridgeDriver {
  { log: [], store: Map([]), scripted: Map([]), fail_rows: Map([]), }
}

///|
/// 脚本化 SELECT 结果集注册（读路径桥接注入面）
pub fn BridgeDriver::script(
  self : BridgeDriver,
  sql : String,
  rows : Array[Map[String, @vae.Value]],
) -> Unit {
  self.scripted[sql] = rows
}

///|
/// 失败注入（INV-SL2：sql 前缀命中 → execute 返回该负行数）
pub fn BridgeDriver::fail_on(
  self : BridgeDriver,
  sql_prefix : String,
  rows : Int32,
) -> Unit {
  self.fail_rows[sql_prefix] = rows
}

///|
/// 桥内行集读出（测试观察面）
pub fn BridgeDriver::rows(
  self : BridgeDriver,
  table : String,
) -> Array[Map[String, @vae.Value]] {
  match self.store.get(table) {
    Some(r) => r
    None => []
  }
}

///|
/// 子串定位（-1 = 缺失；工具链事实先例：nop-ai metrics.mbt 码元比较形，
/// String::indexOf 面 w 朴自承载）
fn str_index(haystack : String, needle : String) -> Int32 {
  let n = needle.length()
  let h = haystack.length()
  if n == 0 {
    return 0
  }
  if n > h {
    return -1
  }
  for i in 0..<=(h - n) {
    let mut ok = true
    for j in 0..<n {
      if haystack[i + j].to_int() != needle[j].to_int() {
        ok = false
        break
      }
    }
    if ok {
      return i
    }
  }
  -1
}

///|
/// 子串切片（码元区间 [start, end)）
fn str_slice(s : String, start : Int32, end : Int32) -> String {
  let sb = StringBuilder()
  for i in start..<end {
    match s[i].to_char() {
      Some(c) => sb.write_char(c)
      None => ()
    }
  }
  sb.to_string()
}

///|
/// 解析 INSERT 表名/列名（session `build_desc` 确定性文本形：
/// `INSERT INTO t (c1, c2) VALUES (?, ?)`）
fn parse_insert(sql : String) -> (String, Array[String])? {
  if str_index(sql, "INSERT INTO ") != 0 {
    return None
  }
  let paren = str_index(sql, " (")
  if paren < 0 {
    return None
  }
  let table = str_slice(sql, 12, paren)
  let close = str_index(sql, ") VALUES (")
  if close < 0 {
    return None
  }
  let cols_text = str_slice(sql, paren + 2, close)
  let cols : Array[String] = []
  for part in cols_text.split(", ") {
    cols.push(part.to_owned())
  }
  Some((table, cols))
}

///|
/// 解析 UPDATE 表名/列名（session 确定性文本形：`UPDATE t SET c1 = ?, c2 = ?`）
fn parse_update(sql : String) -> (String, Array[String])? {
  if str_index(sql, "UPDATE ") != 0 {
    return None
  }
  let set = str_index(sql, " SET ")
  if set < 0 {
    return None
  }
  let table = str_slice(sql, 7, set)
  let rest = str_slice(sql, set + 5, sql.length())
  let cols : Array[String] = []
  for part in rest.split(", ") {
    // 每 part 形如 `c = ?`
    let part = part.to_owned()
    let eq = str_index(part, " = ?")
    if eq < 0 {
      return None
    }
    cols.push(str_slice(part, 0, eq))
  }
  Some((table, cols))
}

///|
pub impl @driver.Driver for BridgeDriver with fn begin(self) -> Unit {
  self.log.push(TxBegin)
}

///|
pub impl @driver.Driver for BridgeDriver with fn commit(self) -> Unit {
  self.log.push(TxCommit)
}

///|
pub impl @driver.Driver for BridgeDriver with fn rollback(self) -> Unit {
  self.log.push(TxRollback)
}

///|
pub impl @driver.Driver for BridgeDriver with fn execute(
  self,
  desc : @eql.SqlDesc,
) -> Int32 {
  self.log.push(Exec(desc))
  // 失败注入优先（INV-SL2）
  for prefix, rows in self.fail_rows {
    if str_index(desc.sql, prefix) == 0 {
      return rows
    }
  }
  // SELECT 脚本化结果集精确匹配
  if str_index(desc.sql, "SELECT ") == 0 {
    match self.scripted.get(desc.sql) {
      Some(rows) => return rows.length()
      None => return 0
    }
  }
  // INSERT/UPDATE 落内存行集
  match parse_insert(desc.sql) {
    Some((table, cols)) => {
      let row : Map[String, @vae.Value] = Map([])
      for i, c in cols {
        if i < desc.values.length() {
          row[c] = desc.values[i]
        }
      }
      let table_rows = match self.store.get(table) {
        Some(r) => r
        None => {
          let r : Array[Map[String, @vae.Value]] = []
          self.store[table] = r
          r
        }
      }
      table_rows.push(row)
      return 1
    }
    None => ()
  }
  match parse_update(desc.sql) {
    Some((table, cols)) => {
      let table_rows = match self.store.get(table) {
        Some(r) => r
        None => []
      }
      // 确定性桥：UPDATE 无 WHERE（session 确定性文本形）→ 全行应用
      for row in table_rows {
        for i, c in cols {
          if i < desc.values.length() {
            row[c] = desc.values[i]
          }
        }
      }
      return table_rows.length()
    }
    None => ()
  }
  0
}

///|
pub impl @driver.Driver for BridgeDriver with fn events(self) -> Array[
  @driver.DriverEvent,
] {
  self.log
}

///|
/// 派发 SQL 序观察面（case 表「操作序→SQL 派发序」断言位）
pub fn BridgeDriver::dispatched_sqls(self : BridgeDriver) -> Array[String] {
  let out : Array[String] = []
  for ev in self.log {
    match ev {
      Exec(desc) => out.push(desc.sql)
      _ => ()
    }
  }
  out
}

///|
/// 桥接行装载器（读路径桥：OrmRowLoader 注入形——WI2 宿主闭包位经内存桥承载）
pub struct BridgeRowLoader {
  /// 实体名→（表名，主键列）
  tables : Map[String, (String, String)]
  driver : BridgeDriver
}

///|
pub fn BridgeRowLoader::new(
  tables : Map[String, (String, String)],
  driver : BridgeDriver,
) -> BridgeRowLoader {
  { tables, driver, }
}

///|
pub impl @session.OrmRowLoader for BridgeRowLoader with fn load_row(
  self,
  entity_name : String,
  id : String,
) -> Array[(String, @vae.Value)]? raise Error {
  match self.tables.get(entity_name) {
    None => None
    Some((table, pk)) => {
      for row in BridgeDriver::rows(self.driver, table) {
        match row.get(pk) {
          Some(@vae.Value::VInt(n)) if n.to_string() == id => {
            let out : Array[(String, @vae.Value)] = []
            for k, v in row {
              out.push((k, v))
            }
            return Some(out)
          }
          Some(@vae.Value::VStr(s)) if s == id => {
            let out : Array[(String, @vae.Value)] = []
            for k, v in row {
              out.push((k, v))
            }
            return Some(out)
          }
          _ => ()
        }
      }
      None
    }
  }
}

///|
/// 竖切片会话装配（写路径：显式脏跟踪 Session over BridgeDriver）
pub fn open_write_session(d : BridgeDriver) -> @session.Session {
  @session.Session::new(d as &@driver.Driver)
}

///|
/// 竖切片组合面：租户过滤注入（写/读两路共用；wire 消费 WI5 tenant 面）
pub fn slice_tenant_filter(
  model : @mdl.OrmEntityModel,
  p : &@tenant.TenantProvider,
  disabled : Bool,
  conds : Array[String],
) -> Unit raise Error {
  @tenant.apply_tenant_filter(model, p, disabled, conds)
}

///|
/// 竖切片组合面：逻辑删除读计划（wire 消费 WI5 logical_delete 面）
pub fn slice_delete_flag_plan(
  model : @mdl.OrmEntityModel,
  disable : Bool,
  conds : Array[String],
) -> @ldel.CompiledSql {
  // WI13 compile_sql 面扩形（租户 eq 注入缝）：切片组合位租户关（与既有
  // 行为零差异；租户注入切片位归 slice 租户既有 apply_tenant_filter 面）
  @ldel.compile_sql(
    model,
    conds,
    disable,
    true,
    @tenant.MockTenantProvider::new(None),
  ) catch {
    _ => { text: "", disable_logical_delete: disable, tenant_param: None, }
  }
}

///|
/// 竖切片组合面：动态实体 → 同一 session 面（wire 消费 WI8 dynamic 面）
pub fn slice_dyn_entity(
  model : @mdl.OrmEntityModel,
) -> @dynamic.DynamicOrmEntity {
  @dynamic.DynamicOrmEntity::new(model)
}
