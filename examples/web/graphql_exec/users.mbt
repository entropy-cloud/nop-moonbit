/// W10 graphql_exec: postgres resolver 原型（users 表）。
/// 读路径 = SqlDesc 投影（query_sqldesc：Select → gen_sql → `?`→`$n` →
/// Value 装箱 → 真库 → 按 shape 解箱）；写路径 = 原生参数化 SQL + Value
/// 绑定（INSERT/UPDATE/DELETE 超出 eql_subset Select 子集，W4 §4.2 边界）。
/// 表 DDL 用 `bigserial`（id int8）以贴合 Value::VInt(Int64) 通道。
/// resolver 装配 = 宿主显式构造注册表并逐键 register（W5 §5.1 第 3 层）。

///|
/// users 子集 schema（W9 文法面）。约定：`balance` 以 Float 标量声明，
/// Value 通道出口侧保 VDec 定点（leaf 标量不参与运行期类型检查，W4 白名单面）。
pub let users_schema_text : String = "type User { id: Int! name: String! age: Int! active: Boolean! balance: Float! } type Query { user(id: Int!): User users(limit: Int = 10, offset: Int = 0): [User!] } type Mutation { createUser(name: String!, age: Int!, active: Boolean = true, balance: Float = 0): User! updateUser(id: Int!, name: String, age: Int): User deleteUser(id: Int!): Boolean! }"

///|
/// 每列期望形状（SqlDesc 投影列序：id name age active balance）。
fn user_shape() -> Array[@vae.Value] {
  [
    @vae.VInt(0L),
    @vae.VStr(""),
    @vae.VInt(0L),
    @vae.VBool(true),
    @vae.VDec(@vae.Dec::{ unscaled: 0L, scale: 0, }),
  ]
}

///|
/// 幂等建表（每测试唯一表名，先 drop 后 create——W7 隔离口径）。
pub async fn ensure_users_schema(
  c : &@pgpool.GenericClient,
  table : String,
) -> Unit {
  ignore(
    c.execute(
      "create table if not exists \{table} (id bigserial primary key, name text not null, age int8 not null, active boolean not null default true, balance numeric(12,2) not null default 0)",
    ),
  )
  ()
}

///|
pub async fn drop_table(c : &@pgpool.GenericClient, table : String) -> Unit {
  ignore(c.execute("drop table if exists \{table}"))
  ()
}

///|
pub async fn count_users(c : &@pgpool.GenericClient, table : String) -> Int64 {
  let row = c.query_one("select count(*)::int8 as n from \{table}")
  row.get(0)
}

///|
/// GValue 参数包解箱（校验后的具名参数，缺省已在校验期回填）。
fn g_int(args : Map[String, @gql.GValue], name : String) -> Int64? {
  match args.get(name) {
    Some(@gql.VInt(v)) => Some(v.to_int64())
    _ => None
  }
}

///|
fn g_string(args : Map[String, @gql.GValue], name : String) -> String? {
  match args.get(name) {
    Some(@gql.VString(s)) => Some(s)
    _ => None
  }
}

///|
fn g_bool(args : Map[String, @gql.GValue], name : String) -> Bool? {
  match args.get(name) {
    Some(@gql.VBool(b)) => Some(b)
    _ => None
  }
}

///|
fn g_double(args : Map[String, @gql.GValue], name : String) -> Double? {
  match args.get(name) {
    Some(@gql.VFloat(d)) => Some(d)
    Some(@gql.VInt(i)) => Some(i.to_double())
    _ => None
  }
}

///|
/// 解箱后单行 cells → User VMap（Value 出口树叶子对象）。
fn user_value(cells : Array[@vae.Value]) -> @vae.Value {
  @vae.VMap(
    Map([
      ("id", cells[0]),
      ("name", cells[1]),
      ("age", cells[2]),
      ("active", cells[3]),
      ("balance", cells[4]),
    ]),
  )
}

///|
/// SqlDesc 投影 get：where id = ?（绑定值）→ 单行 VMap 或 VNull。
async fn user_get(
  c : &@pgpool.GenericClient,
  table : String,
  id : Int64,
) -> Result[@vae.Value, String] {
  let sel : @eql.Select = {
    distinct: false,
    columns: ["id", "name", "age", "active", "balance"],
    entity: table,
    where_cond: Some(
      @eql.Cond::Compare(
        @eql.Expr::Col("id"),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@vae.VInt(id)),
      ),
    ),
    order_by: [],
    limit: None,
  }
  let rows = @pgx.query_sqldesc(c, sel, user_shape())
  if rows.is_empty() {
    Ok(@vae.VNull) // schema `user: User`（可空）——miss 直通 null
  } else {
    Ok(user_value(rows[0]))
  }
}

///|
/// SqlDesc 投影 list：order by id + limit/offset 分页（eql Limit 尾缀）。
async fn user_list(
  c : &@pgpool.GenericClient,
  table : String,
  limit : Int64,
  offset : Int64,
) -> Result[@vae.Value, String] {
  let sel : @eql.Select = {
    distinct: false,
    columns: ["id", "name", "age", "active", "balance"],
    entity: table,
    where_cond: None,
    order_by: [{ col: "id", desc: false, }],
    limit: Some({ limit: limit.to_int(), offset: offset.to_int(), }),
  }
  let rows = @pgx.query_sqldesc(c, sel, user_shape())
  let items : Array[@vae.Value] = []
  for cells in rows {
    items.push(user_value(cells))
  }
  Ok(@vae.VList(items))
}

///|
/// 写路径 insert（原生参数化 SQL，值永不进文本）；回读新行整行 VMap。
async fn user_insert(
  c : &@pgpool.GenericClient,
  table : String,
  name : String,
  age : Int64,
  active : Bool,
  balance : @vae.Dec,
) -> Result[@vae.Value, String] {
  let row = c.query_one(
    "insert into \{table} (name, age, active, balance) values ($1, $2, $3, $4) returning id",
    params=[
      name as &@client.ToSql,
      age as &@client.ToSql,
      active as &@client.ToSql,
      @pgx.DecText::{ value: balance, } as &@client.ToSql,
    ],
  )
  let id : Int64 = row.get(0)
  user_get(c, table, id)
}

///|
/// 写路径 update（动态 set 面按提供参数生成，全参数化）；回读更新后整行。
async fn user_update(
  c : &@pgpool.GenericClient,
  table : String,
  id : Int64,
  name : String?,
  age : Int64?,
) -> Result[@vae.Value, String] {
  let sets : Array[String] = []
  let values : Array[@vae.Value] = []
  match name {
    Some(n) => {
      sets.push("name = ?")
      values.push(@vae.VStr(n))
    }
    None => ()
  }
  match age {
    Some(a) => {
      sets.push("age = ?")
      values.push(@vae.VInt(a))
    }
    None => ()
  }
  if sets.is_empty() {
    return Err("updateUser requires at least one of name/age")
  }
  values.push(@vae.VInt(id))
  let affected = @pgx.exec_values(
    c,
    "update \{table} set \{join_comma(sets)} where id = ?",
    values,
  )
  if affected == 0UL {
    return Err("user not found: id=\{id}")
  }
  user_get(c, table, id)
}

///|
fn join_comma(parts : Array[String]) -> String {
  let sb = StringBuilder()
  for i in 0..<parts.length() {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(parts[i])
  }
  sb.to_string()
}

///|
/// 写路径 delete；affected 计数直出（UInt64 计数面，见裁决表）。
async fn user_delete(
  c : &@pgpool.GenericClient,
  table : String,
  id : Int64,
) -> Result[@vae.Value, String] {
  let affected = @pgx.exec_values(c, "delete from \{table} where id = ?", [
    @vae.VInt(id),
  ])
  Ok(@vae.VBool(affected == 1UL))
}

///|
/// resolver 本体（命名 async fn；注册表内以单表达式闭包适配 ResolverFn）。
async fn resolve_user_get(
  c : &@pgpool.GenericClient,
  args : Map[String, @gql.GValue],
  table : String,
) -> Result[@vae.Value, String] {
  match g_int(args, "id") {
    Some(id) => user_get(c, table, id)
    None => Err("missing argument `id`")
  }
}

///|
async fn resolve_user_list(
  c : &@pgpool.GenericClient,
  args : Map[String, @gql.GValue],
  table : String,
) -> Result[@vae.Value, String] {
  let limit = match g_int(args, "limit") {
    Some(l) => l
    None => 10L
  }
  let offset = match g_int(args, "offset") {
    Some(o) => o
    None => 0L
  }
  if limit < 0L || offset < 0L {
    return Err("limit/offset must be non-negative")
  }
  user_list(c, table, limit, offset)
}

///|
async fn resolve_user_create(
  c : &@pgpool.GenericClient,
  args : Map[String, @gql.GValue],
  table : String,
) -> Result[@vae.Value, String] {
  let name = match g_string(args, "name") {
    Some(n) => n
    None => return Err("missing argument `name`")
  }
  let age = match g_int(args, "age") {
    Some(a) => a
    None => return Err("missing argument `age`")
  }
  let active = match g_bool(args, "active") {
    Some(b) => b
    None => true
  }
  let balance = match g_double(args, "balance") {
    Some(d) => @pgx.double_to_dec2(d)
    None => @vae.Dec::{ unscaled: 0L, scale: 0, }
  }
  user_insert(c, table, name, age, active, balance)
}

///|
async fn resolve_user_update(
  c : &@pgpool.GenericClient,
  args : Map[String, @gql.GValue],
  table : String,
) -> Result[@vae.Value, String] {
  let id = match g_int(args, "id") {
    Some(i) => i
    None => return Err("missing argument `id`")
  }
  user_update(c, table, id, g_string(args, "name"), g_int(args, "age"))
}

///|
async fn resolve_user_delete(
  c : &@pgpool.GenericClient,
  args : Map[String, @gql.GValue],
  table : String,
) -> Result[@vae.Value, String] {
  match g_int(args, "id") {
    Some(id) => user_delete(c, table, id)
    None => Err("missing argument `id`")
  }
}

///|
fn must_register(
  reg : @gqlx.ResolverRegistry,
  key : String,
  fn_ : @gqlx.ResolverFn,
) -> Unit raise {
  match reg.register(key, fn_) {
    Ok(_) => ()
    Err(m) => raise GqlExecError::Invalid(m)
  }
}

///|
/// 装配 users resolver 注册表（键 = `Type.field`；duplicate-reject 由
/// register 保证——同一注册表二次装配即 Err）。
pub fn make_users_registry(table : String) -> @gqlx.ResolverRegistry raise {
  let reg = @gqlx.ResolverRegistry::new()
  let t = table
  must_register(reg, "Query.user", async fn(c, args) {
    resolve_user_get(c, args, t)
  })
  must_register(reg, "Query.users", async fn(c, args) {
    resolve_user_list(c, args, t)
  })
  must_register(reg, "Mutation.createUser", async fn(c, args) {
    resolve_user_create(c, args, t)
  })
  must_register(reg, "Mutation.updateUser", async fn(c, args) {
    resolve_user_update(c, args, t)
  })
  must_register(reg, "Mutation.deleteUser", async fn(c, args) {
    resolve_user_delete(c, args, t)
  })
  reg
}
