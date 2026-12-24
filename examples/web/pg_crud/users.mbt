/// W7 pg_crud: users table CRUD on a real PostgreSQL pool.
/// Table shape deliberately exercises the SqlDesc read path types:
///   id serial pk | name text | age int8 | active boolean | balance numeric(12,2)

///|
pub(all) struct User {
  id : Int64
  name : String
  age : Int64
  active : Bool
  balance : @vae.Dec
}

///|
/// CREATE TABLE IF NOT EXISTS — idempotent schema bootstrap.
pub async fn ensure_schema(c : &@pgpool.GenericClient, table : String) -> Unit raise {
  ignore(c.execute(
    "create table if not exists \{table} (id serial primary key, name text not null, age int8 not null, active boolean not null default true, balance numeric(12,2) not null)",
  ))
  ()
}

///|
pub async fn drop_table(c : &@pgpool.GenericClient, table : String) -> Unit raise {
  ignore(c.execute("drop table if exists \{table}"))
  ()
}

///|
/// Parameterized insert ($1..$4) with `returning id::int8` so the serial id
/// crosses the wire as int8 (matches Value::VInt / Int64 codec).
pub async fn insert_user(
  c : &@pgpool.GenericClient,
  table : String,
  name : String,
  age : Int64,
  active : Bool,
  balance : @vae.Dec,
) -> Int64 raise {
  let row = c.query_one(
    "insert into \{table} (name, age, active, balance) values ($1, $2, $3, $4) returning id::int8 as id",
    params=[
      name as &@client.ToSql,
      age as &@client.ToSql,
      active as &@client.ToSql,
      DecText::{ value: balance } as &@client.ToSql,
    ],
  )
  row.get(0)
}

///|
pub fn row_to_user(row : @client.Row) -> User raise {
  let bal_text : String = row.get_name("balance")
  let balance = match @vae.dec_parse(bal_text) {
    Some(d) => d
    None => raise PgCrudError::Invalid("bad numeric text: \{bal_text}")
  }
  {
    id: row.get(0),
    name: row.get(1),
    age: row.get(2),
    active: row.get(3),
    balance,
  }
}

///|
/// Primary-key lookup; `None` for a missing id (edge case covered in tests).
pub async fn get_user_by_id(
  c : &@pgpool.GenericClient,
  table : String,
  id : Int64,
) -> User? raise {
  let row = c.query_opt(
    "select id::int8 as id, name, age, active, balance::text as balance from \{table} where id = $1::int8",
    params=[id as &@client.ToSql],
  )
  match row {
    Some(r) => Some(row_to_user(r))
    None => None
  }
}

///|
/// Paged read: LIMIT/OFFSET are $1/$2 (int8) — never string-interpolated.
pub async fn list_paged(
  c : &@pgpool.GenericClient,
  table : String,
  limit : Int64,
  offset : Int64,
) -> Array[User] raise {
  let rows = c.query_all(
    "select id::int8 as id, name, age, active, balance::text as balance from \{table} order by id limit $1::int8 offset $2::int8",
    params=[limit as &@client.ToSql, offset as &@client.ToSql],
  )
  let users : Array[User] = []
  for row in rows {
    users.push(row_to_user(row))
  }
  users
}

///|
/// Parameterized update; returns the affected-row count (0 when id missing).
pub async fn update_user_name_and_age(
  c : &@pgpool.GenericClient,
  table : String,
  id : Int64,
  name : String,
  age : Int64,
) -> UInt64 raise {
  c.execute(
    "update \{table} set name = $1, age = $2 where id = $3::int8",
    params=[name as &@client.ToSql, age as &@client.ToSql, id as &@client.ToSql],
  )
}

///|
/// Parameterized delete; returns the affected-row count.
pub async fn delete_user(c : &@pgpool.GenericClient, table : String, id : Int64) -> UInt64 raise {
  c.execute("delete from \{table} where id = $1::int8", params=[id as &@client.ToSql])
}

///|
pub async fn count_users(c : &@pgpool.GenericClient, table : String) -> Int64 raise {
  let row = c.query_one("select count(*)::int8 as n from \{table}")
  row.get(0)
}
