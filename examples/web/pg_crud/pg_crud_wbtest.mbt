/// W7 pg_crud: real-PostgreSQL integration tests (wbtest).
/// No mocks: every op asserts actual database state. Table isolation: each
/// test owns a uniquely named table (dropped first, so reruns are clean) —
/// the W6 module-level test-run precedent forbids shared mutable tables.
/// Test-data side effects that must survive for the psql cross-check write to
/// the dedicated `pg_crud_proof` table.
///
/// Gate (ISS-0001 / V-03): every live test early-returns unless
/// `NOP_PG_LIVE_TESTS=1`, before `pg_url()` / `with_pool` / `with_client` —
/// default `moon test --target all` passes with no PostgreSQL running.

///|
async test "insert + get_by_id roundtrip; missing id returns None" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_users_ins_rt"
  @pgx.with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_schema(pool, table)
    let bal = @vae.Dec::{ unscaled: 123456L, scale: 2, }
    let id = insert_user(pool, table, "alice", 30, true, bal)
    assert_true(id > 0)
    let u = get_user_by_id(pool, table, id).unwrap()
    assert_eq(u.name, "alice")
    assert_eq(u.age, 30)
    assert_eq(u.active, true)
    assert_eq(@vae.dec_to_string(u.balance), "1234.56")
    // edge: missing id
    assert_true(get_user_by_id(pool, table, 999_999L) is None)
    // edge: actual DB state — exactly one row
    assert_eq(count_users(pool, table), 1L)
    drop_table(pool, table)
  })
}

///|
async test "list_paged honors limit/offset; empty page past end" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_users_paged"
  @pgx.with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_schema(pool, table)
    let zero = @vae.Dec::{ unscaled: 0L, scale: 0, }
    for i in 0..<5 {
      let _ = insert_user(pool, table, "u\{i}", i.to_int64(), true, zero)
    }
    let page1 = list_paged(pool, table, 2, 0)
    assert_eq(page1.length(), 2)
    assert_eq(page1[0].name, "u0")
    assert_eq(page1[1].name, "u1")
    let page3 = list_paged(pool, table, 2, 4)
    assert_eq(page3.length(), 1)
    assert_eq(page3[0].name, "u4")
    // edge: offset past end → empty page
    let empty = list_paged(pool, table, 2, 100)
    assert_eq(empty.length(), 0)
    drop_table(pool, table)
  })
}

///|
async test "update affects exactly the target row; missing id affects 0" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_users_update"
  @pgx.with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_schema(pool, table)
    let zero = @vae.Dec::{ unscaled: 0L, scale: 0, }
    let id = insert_user(pool, table, "before", 20, true, zero)
    let affected = update_user_name_and_age(pool, table, id, "after", 21)
    assert_eq(affected, 1UL)
    let u = get_user_by_id(pool, table, id).unwrap()
    assert_eq(u.name, "after")
    assert_eq(u.age, 21)
    // edge: missing id → 0 rows
    assert_eq(update_user_name_and_age(pool, table, 424_242L, "ghost", 1), 0UL)
    assert_eq(count_users(pool, table), 1L)
    drop_table(pool, table)
  })
}

///|
async test "delete removes the row; repeat delete affects 0" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_users_delete"
  @pgx.with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_schema(pool, table)
    let zero = @vae.Dec::{ unscaled: 0L, scale: 0, }
    let id = insert_user(pool, table, "doomed", 40, false, zero)
    assert_eq(count_users(pool, table), 1L)
    assert_eq(delete_user(pool, table, id), 1UL)
    assert_true(get_user_by_id(pool, table, id) is None)
    assert_eq(count_users(pool, table), 0L)
    // edge: second delete → 0
    assert_eq(delete_user(pool, table, id), 0UL)
    drop_table(pool, table)
  })
}

///|
async test "pgpool with_transaction Ok commits (row visible outside tx)" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_users_tx_ok"
  @pgx.with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_schema(pool, table)
    let r = tx_commit_ok(pool, table, "committed", 33)
    let id = match r {
      Ok(id) => id
      Err(e) => fail("expected Ok, got Err(\{e})")
    }
    // committed state is visible on a separate checkout
    let u = get_user_by_id(pool, table, id).unwrap()
    assert_eq(u.name, "committed")
    assert_eq(count_users(pool, table), 1L)
    drop_table(pool, table)
  })
}

///|
async test "pgpool with_transaction Err rolls back (data unchanged)" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_users_tx_err"
  @pgx.with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_schema(pool, table)
    let r = tx_rollback_err(pool, table, "doomed", 34)
    assert_true(r is Err(_))
    // rollback actually happened: DB state unchanged
    assert_eq(count_users(pool, table), 0L)
    drop_table(pool, table)
  })
}

///|
async test "client raise → rollback, then commit-over-abort raises CommitRolledBack" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_users_client_tx"
  @pgx.with_client(pg_url(), client => {
    ignore(client.execute("drop table if exists \{table}"))
    ignore(
      client.execute(
        "create table \{table} (id serial primary key, name text not null, age int8 not null, active boolean not null default true, balance numeric(12,2) not null)",
      ),
    )
    // branch 1: callback raise → scope rollback
    let outcome1 : Result[Unit, Error] = Ok(
      tx_client_raise_rollback(client, table, "rollback-me"),
    ) catch {
      e => Err(e)
    }
    assert_true(outcome1 is Err(_))
    let n : Int64 = client
      .query_one("select count(*)::int8 as n from \{table}")
      .get(0)
    assert_eq(n, 0L)
    // branch 2: manual commit over aborted transaction → CommitRolledBack
    let outcome2 : Result[Unit, Error] = Ok(
      tx_client_commit_rolled_back(client, table, "aborted"),
    ) catch {
      e => Err(e)
    }
    // error payload is the driver's CommitRolledBack (never a fake commit)
    match outcome2 {
      Ok(_) => fail("expected CommitRolledBack")
      Err(e) =>
        match e {
          @client.CommitRolledBack => ()
          @client.Database(db) =>
            fail("expected CommitRolledBack, got Database: \{db.message}")
          @client.Closed(m) =>
            fail("expected CommitRolledBack, got Closed: \{m}")
          @client.Protocol(m) =>
            fail("expected CommitRolledBack, got Protocol: \{m}")
          @client.CommitOutcomeUnknown =>
            fail("expected CommitRolledBack, got CommitOutcomeUnknown")
          _ => fail("expected CommitRolledBack, got other error")
        }
    }
    // both attempts left zero rows
    let n2 : Int64 = client
      .query_one("select count(*)::int8 as n from \{table}")
      .get(0)
    assert_eq(n2, 0L)
    ignore(client.execute("drop table if exists \{table}"))
  })
}

///|
async test "pg_crud proof marker row for psql cross-check" {
  if !pg_live_tests_enabled() {
    return
  }
  @pgx.with_pool(pg_url(), pool => {
    ensure_schema(pool, "pg_crud_proof")
    let id = insert_user(pool, "pg_crud_proof", "w7-proof-row", 7, true, @vae.Dec::{
      unscaled: 9900L,
      scale: 2,
    })
    assert_true(id > 0)
    let u = get_user_by_id(pool, "pg_crud_proof", id).unwrap()
    assert_eq(u.name, "w7-proof-row")
    assert_eq(@vae.dec_to_string(u.balance), "99.00")
  })
}

///|
/// Opaque @client.Row cannot be constructed in tests; run a live psql query
/// instead? No — this demo runs the full SqlDesc chain against the real DB.
async test "sqldesc read-path demo on real DB (Select → $n → Value roundtrip)" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_users_sqldesc"
  @pgx.with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_schema(pool, table)
    let zero = @vae.Dec::{ unscaled: 0L, scale: 0, }
    let _ = insert_user(pool, table, "young", 18, true, zero)
    let _ = insert_user(pool, table, "rich", 50, true, @vae.Dec::{
      unscaled: 250000L,
      scale: 2,
    })
    let _ = insert_user(pool, table, "old_poor", 60, true, zero)
    // demo chain: Select with `?` → $n rewrite → Value boxing → unbox
    let out = sqldesc_read_demo(pool, table, 30, @vae.Dec::{
      unscaled: 10000L,
      scale: 2,
    })
    assert_eq(out.length(), 4)
    assert_eq(out[0], @vae.VStr("rich"))
    assert_eq(out[1], @vae.VInt(50))
    assert_eq(out[2], @vae.VBool(true))
    assert_eq(out[3], @vae.VDec(@vae.Dec::{ unscaled: 250000L, scale: 2, }))
    // the generated text really used $1..$n and kept values out of SQL
    let desc = @eql.gen_sql(
      build_select(table, 30, @vae.Dec::{ unscaled: 10000L, scale: 2, }),
      @eql.Dialect::Postgres,
    )
    // pre-rewrite: `?` placeholders, values separated (INV-S6)
    assert_true(desc.sql.contains("?"))
    assert_eq(desc.values.length(), 2)
    // post-rewrite: postgres positional parameters
    let dollar_sql = @pgx.rewrite_placeholders(desc.sql)
    assert_true(dollar_sql.contains("$1"))
    assert_true(dollar_sql.contains("$2"))
    assert_false(dollar_sql.contains("?"))
    // gap demos: VList / VMap boxing raises (W3 §6.3 items ②③)
    let list_boxed : Result[&@client.ToSql, Error] = Ok(
      @pgx.box_value(@vae.VList([@vae.VInt(1)])),
    ) catch {
      e => Err(e)
    }
    assert_true(list_boxed is Err(_))
    let map_boxed : Result[&@client.ToSql, Error] = Ok(
      @pgx.box_value(@vae.VMap(Map::from_array([("k", @vae.VInt(1))]))),
    ) catch {
      e => Err(e)
    }
    assert_true(map_boxed is Err(_))
    drop_table(pool, table)
  })
}
