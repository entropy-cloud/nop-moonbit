/// W7 pg_crud: transaction boundary demos.
/// 1. pgpool `with_transaction` Result[T,E]: Ok → COMMIT, Err → ROLLBACK.
/// 2. client-side callback raise → scope rollback (error preserved).
/// 3. client-side CommitRolledBack: manual commit over an aborted transaction —
///    the server answers COMMIT with a ROLLBACK command tag (W3 §3.2 rule 4).

///|
/// Ok branch: callback returns Ok → pool commits.
pub async fn tx_commit_ok(
  pool : @pgpool.Pool,
  table : String,
  name : String,
  age : Int64,
) -> Result[Int64, String] {
  pool.with_transaction(tx => {
    let row = tx.query_one(
      "insert into \{table} (name, age, active, balance) values ($1, $2, true, 0) returning id::int8 as id",
      params=[name as &@client.ToSql, age as &@client.ToSql],
    )
    Ok(row.get(0))
  })
}

///|
/// Err branch: callback returns Err → pool rolls back, Err is returned.
pub async fn tx_rollback_err(
  pool : @pgpool.Pool,
  table : String,
  name : String,
  age : Int64,
) -> Result[Int64, String] {
  pool.with_transaction(tx => {
    let row = tx.query_one(
      "insert into \{table} (name, age, active, balance) values ($1, $2, true, 0) returning id::int8 as id",
      params=[name as &@client.ToSql, age as &@client.ToSql],
    )
    let _ : Int64 = row.get(0)
    Err("intentional business-rule rejection for \{name}")
  })
}

///|
/// Client-side raise branch: a raising callback is rolled back by the scope
/// and the original error reaches the caller.
pub async fn tx_client_raise_rollback(
  client : @client.Client,
  table : String,
  name : String,
) -> Unit {
  client.with_transaction(tx => {
    ignore(
      tx.execute(
        "insert into \{table} (name, age, active, balance) values ($1, 1, true, 0)",
        params=[name as &@client.ToSql],
      ),
    )
    raise PgCrudError::Invalid("intentional rollback trigger (W7 demo)")
  })
}

///|
/// CommitRolledBack branch: abort the transaction with a failing portal
/// execution (no row stream is retained, so nothing is left unfinished), then
/// issue an explicit COMMIT. PostgreSQL answers COMMIT over an aborted
/// transaction with a ROLLBACK command tag, which the driver reports as
/// `ClientError::CommitRolledBack` (never a silent fake commit).
pub async fn tx_client_commit_rolled_back(
  client : @client.Client,
  table : String,
  name : String,
) -> Unit {
  let tx = client.transaction()
  ignore(
    tx.execute(
      "insert into \{table} (name, age, active, balance) values ($1, 2, true, 0)",
      params=[name as &@client.ToSql],
    ),
  )
  // Abort the transaction: division by zero raises a Database error.
  ignore(tx.execute("select 1::int8 / 0 as boom")) catch {
    _ => ()
  }
  // COMMIT over the aborted transaction → server answers ROLLBACK tag.
  tx.commit()
}
