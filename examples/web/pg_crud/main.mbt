///|
/// Minimal runnable entry (native): bootstrap a demo table, run one insert +
/// one paged read + the SqlDesc read-path chain against the real database.
///
///   export PG_CRUD_URL=postgres://abc@127.0.0.1:5432/web_frameworks_w7
///   cd examples/web/pg_crud && moon run --target native .
async fn main {
  let table = "pg_crud_demo_users"
  @pgx.with_pool(pg_url(), c => {
    ensure_schema(c, table)
    let zero = @vae.Dec::{ unscaled: 0L, scale: 0, }
    let id = insert_user(c, table, "demo-user", 42, true, @vae.Dec::{
      unscaled: 123400L,
      scale: 2,
    })
    println("inserted id=\{id}")
    let page = list_paged(c, table, 10, 0)
    println("paged rows=\{page.length()}")
    let out = sqldesc_read_demo(c, table, 30, zero)
    println("sqldesc demo values=\{out.length()}")
    ()
  })
}
