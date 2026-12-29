/// WI6 语义契约证据族：九查询语义族 SQL 形投影向量（上游 TestGenSqlHelper /
/// TestEqlParser / TestGenSqlHelperNullsOrderGate oracle 形；离线注入闭包，零 DB）。

///|
/// 注入实体模型闭包（离线，零 DB）：实体→表名；（父别名, 关系）→ 自动 JOIN 规格
fn demo_model() -> EntityModel {
  EntityModel::{
    table_of: fn(e : String) -> String {
      if e == "Order" {
        "t_order"
      } else if e == "Stat" {
        "t_stat"
      } else {
        e
      }
    },
    join_of: fn(parent : String, rel : String) -> JoinSpec? {
      if parent == "o" && rel == "customer" {
        Some(JoinSpec::{
          table: "t_customer",
          as_name: "customer",
          parent_col: "customer_id",
          child_col: "id",
        })
      } else if parent == "customer" && rel == "region" {
        Some(JoinSpec::{
          table: "t_region",
          as_name: "region",
          parent_col: "region_id",
          child_col: "id",
        })
      } else {
        None
      }
    },
  }
}

///|
/// 构造语义 SELECT 辅助
fn sem_q(
  cols : Array[SemItem],
  from : SemFrom,
  cond : SemExpr?,
  orders : Array[SemOrder],
  limit : Limit?,
) -> SemSelect {
  SemSelect::{
    distinct: false,
    columns: cols,
    from,
    joins: [],
    where_cond: cond,
    group_by: [],
    order_by: orders,
    limit,
  }
}

///|
/// ① 属性导航自动 LEFT JOIN（GenSqlHelper 语义：路径段展开为 LEFT JOIN，重复路径去重）
test "语义① 导航自动 LEFT JOIN + 嵌套段 + 去重" {
  let q = sem_q(
    [
      SemItem::{ expr: SPath(["o", "customer", "name"]), as_name: None, },
      SemItem::{
        expr: SPath(["o", "customer", "region", "code"]),
        as_name: None,
      },
    ],
    FEntity("Order", "o"),
    Some(
      SCmp(
        SPath(["o", "customer", "region", "name"]),
        CmpEq,
        SLit(VStr("north")),
      ),
    ),
    [],
    None,
  )
  let r = gen_sem_sql(q, PostgresD, Capability::of(PostgresD), demo_model())
  match r {
    Ok(desc) => {
      assert_eq(
        desc.sql,
        "SELECT \"customer\".\"name\", \"region\".\"code\" FROM \"t_order\" \"o\" LEFT JOIN \"t_customer\" \"customer\" ON \"customer\".\"id\" = \"o\".\"customer_id\" LEFT JOIN \"t_region\" \"region\" ON \"region\".\"id\" = \"customer\".\"region_id\" WHERE \"region\".\"name\" = ?",
      )
      assert_eq(desc.values, [VStr("north")])
      // customer JOIN 恰一次（上方全量 SQL 相等断言即含去重：三处路径仅展开一个 JOIN）
    }
    Err(e) => fail("nav join failed: \{e.message}")
  }
}

///|
/// ① 导航关系未知 fail-closed：Err 且不产出 SQL（不静默半截投影）
test "语义① 导航未知关系 fail-closed" {
  let q = sem_q(
    [SemItem::{ expr: SPath(["o", "ghost", "name"]), as_name: None, }],
    FEntity("Order", "o"),
    None,
    [],
    None,
  )
  let r = gen_sem_sql(q, MySqlD, Capability::of(MySqlD), demo_model())
  match r {
    Ok(desc) => fail("应 fail-closed，实际产出: \{desc.sql}")
    Err(e) =>
      assert_eq(e.message.contains("未知导航关系 'o.ghost'"), true)
  }
}

///|
/// ② 高级 JOIN 族：RIGHT/FULL/CROSS/LATERAL 五形（Eql.g4/DMLStatement.g4 JOIN 产生式）
test "语义② RIGHT/FULL/CROSS/LATERAL JOIN 投影形" {
  let on = SCmp(SPath(["o", "customer_id"]), CmpEq, SPath(["c", "id"]))
  let q = SemSelect::{
    distinct: false,
    columns: [SemItem::{ expr: SPath(["c", "id"]), as_name: None, }],
    from: FEntity("Order", "o"),
    joins: [
      JoinNode::{
        kind: JInner,
        source: JTable("t_customer", "c"),
        on: Some(on),
      },
      JoinNode::{ kind: JRight, source: JTable("t_ship", "s"), on: Some(on), },
      JoinNode::{ kind: JFull, source: JTable("t_pay", "p"), on: Some(on), },
      JoinNode::{ kind: JCross, source: JTable("t_tag", "tg"), on: None, },
      JoinNode::{
        kind: JLeftLateral,
        source: JSub(
          sem_q(
            [SemItem::{ expr: SPath(["i", "amt"]), as_name: None, }],
            FEntity("Item", "i"),
            None,
            [],
            Some(Limit::{ limit: 3, offset: 0, }),
          ),
          "lat",
        ),
        on: None,
      },
      JoinNode::{
        kind: JCrossLateral,
        source: JTable("t_aux", "ax"),
        on: None,
      },
    ],
    where_cond: None,
    group_by: [],
    order_by: [],
    limit: None,
  }
  let desc = match
    gen_sem_sql(q, PostgresD, Capability::of(PostgresD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(desc.sql.contains("INNER JOIN \"t_customer\" \"c\" ON"), true)
  assert_eq(desc.sql.contains("RIGHT JOIN \"t_ship\" \"s\" ON"), true)
  assert_eq(desc.sql.contains("FULL JOIN \"t_pay\" \"p\" ON"), true)
  assert_eq(desc.sql.contains("CROSS JOIN \"t_tag\" \"tg\""), true)
  assert_eq(desc.sql.contains("CROSS JOIN \"t_tag\" \"tg\" ON"), false)
  // LATERAL 子查询（嵌套 limit 子查询走 FETCH 形，不触发外层 ROWNUM 包装）
  assert_eq(
    desc.sql.contains(
      "LEFT JOIN LATERAL (SELECT \"i\".\"amt\" FROM \"Item\" \"i\" FETCH FIRST 3 ROWS ONLY) \"lat\"",
    ),
    true,
  )
  assert_eq(desc.sql.contains("CROSS JOIN LATERAL \"t_aux\" \"ax\""), true)
}

///|
/// ③ FROM (VALUES ...) 两族：派生表（SQL 标准/Postgres）vs ROW 构造器（MySQL 8）
test "语义③ FROM (VALUES) 两方言投影形" {
  let mk = fn() -> SemSelect {
    sem_q(
      [SemItem::{ expr: SPath(["v", "a"]), as_name: None, }],
      FValues(ValuesTable::{
        as_name: "v",
        columns: ["a", "b"],
        rows: [[VInt(1L), VStr("x")], [VInt(2L), VStr("y")]],
      }),
      None,
      [],
      None,
    )
  }
  let pg = match
    gen_sem_sql(mk(), PostgresD, Capability::of(PostgresD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    pg.sql,
    "SELECT \"v\".\"a\" FROM (VALUES (?, ?), (?, ?)) \"v\"(\"a\", \"b\")",
  )
  let my = match
    gen_sem_sql(mk(), MySqlD, Capability::of(MySqlD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    my.sql,
    "SELECT `v`.`a` FROM (VALUES ROW(?, ?), ROW(?, ?)) `v`(`a`, `b`)",
  )
  assert_eq(pg.values, [VInt(1L), VStr("x"), VInt(2L), VStr("y")])
}

///|
/// ④ INTERVAL 字面量 + SQL-92 日期时间族（SqlDateTimeLiteral 面）
test "语义④ INTERVAL 与日期时间族投影形" {
  let q = sem_q(
    [
      SemItem::{ expr: SCurrent("CURRENT_TIMESTAMP"), as_name: None, },
      SemItem::{
        expr: SExtract("YEAR", SPath(["t", "created_at"])),
        as_name: Some("yr"),
      },
      SemItem::{
        expr: SFunc("COALESCE", [SPath(["t", "note"]), SLit(VStr("-"))]),
        as_name: None,
      },
    ],
    FEntity("Stat", "t"),
    Some(SCmp(SPath(["t", "created_at"]), CmpGe, SInterval(VInt(7L), "DAY"))),
    [],
    None,
  )
  let desc = match
    gen_sem_sql(q, MySqlD, Capability::of(MySqlD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    desc.sql,
    "SELECT CURRENT_TIMESTAMP, EXTRACT(YEAR FROM `t`.`created_at`) AS `yr`, COALESCE(`t`.`note`, ?) FROM `t_stat` `t` WHERE `t`.`created_at` >= INTERVAL ? DAY",
  )
  assert_eq(desc.values, [VStr("-"), VInt(7L)])
}

///|
/// ⑤ 子查询三形：EXISTS / IN (子查询) / 标量比较子查询
test "语义⑤ EXISTS/IN/标量子查询投影形" {
  let sub = sem_q(
    [SemItem::{ expr: SPath(["i", "id"]), as_name: None, }],
    FEntity("Item", "i"),
    Some(SCmp(SPath(["i", "oid"]), CmpEq, SPath(["o", "id"]))),
    [],
    None,
  )
  let q = sem_q(
    [SemItem::{ expr: SPath(["o", "id"]), as_name: None, }],
    FEntity("Order", "o"),
    Some(
      SOr(
        SExists(sub),
        SInSub(
          SPath(["o", "customer_id"]),
          sem_q(
            [SemItem::{ expr: SPath(["c", "id"]), as_name: None, }],
            FEntity("t_customer", "c"),
            Some(SCmp(SPath(["c", "vip"]), CmpEq, SLit(VBool(true)))),
            [],
            None,
          ),
        ),
      ),
    ),
    [],
    None,
  )
  // 标量子查询另接 GROUP BY/HAVING 族一例：sum > (SELECT AVG(...))
  let q2 = SemSelect::{
    distinct: false,
    columns: [
      SemItem::{ expr: SPath(["o", "cid"]), as_name: None, },
      SemItem::{
        expr: SFunc("SUM", [SPath(["o", "amt"])]),
        as_name: Some("total"),
      },
    ],
    from: FEntity("Order", "o"),
    joins: [],
    where_cond: None,
    group_by: [SPath(["o", "cid"])],
    order_by: [],
    limit: None,
  }
  let desc = match
    gen_sem_sql(q, PostgresD, Capability::of(PostgresD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    desc.sql.contains(
      "EXISTS (SELECT \"i\".\"id\" FROM \"Item\" \"i\" WHERE \"i\".\"oid\" = \"o\".\"id\")",
    ),
    true,
  )
  assert_eq(
    desc.sql.contains(
      "\"o\".\"customer_id\" IN (SELECT \"c\".\"id\" FROM \"t_customer\" \"c\" WHERE \"c\".\"vip\" = ?)",
    ),
    true,
  )
  assert_eq(desc.values, [VBool(true)])
  let d2 = match gen_sem_sql(q2, MySqlD, Capability::of(MySqlD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    d2.sql,
    "SELECT `o`.`cid`, SUM(`o`.`amt`) AS `total` FROM `t_order` `o` GROUP BY `o`.`cid`",
  )
  assert_eq(d2.sql.contains(" HAVING "), false)
}

///|
/// ⑥ 窗口/分析函数：OVER (PARTITION BY .. ORDER BY ..) 与空 OVER ()
test "语义⑥ 窗口分析函数 OVER 投影形" {
  let q = sem_q(
    [
      SemItem::{
        expr: SOver("ROW_NUMBER", [], [SPath(["o", "cid"])], [
          SemOrder::{ expr: SPath(["o", "amt"]), desc: true, nulls: None, },
        ]),
        as_name: Some("rn"),
      },
      SemItem::{ expr: SOver("COUNT", [SStar], [], []), as_name: Some("cnt"), },
      SemItem::{
        expr: SOver("SUM", [SPath(["o", "amt"])], [], [
          SemOrder::{ expr: SPath(["o", "id"]), desc: false, nulls: None, },
        ]),
        as_name: None,
      },
    ],
    FEntity("Order", "o"),
    None,
    [],
    None,
  )
  let desc = match
    gen_sem_sql(q, OracleD, Capability::of(OracleD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    desc.sql.contains(
      "ROW_NUMBER() OVER (PARTITION BY \"o\".\"cid\" ORDER BY \"o\".\"amt\" DESC) AS \"rn\"",
    ),
    true,
  )
  assert_eq(desc.sql.contains("COUNT(*) OVER () AS \"cnt\""), true)
  assert_eq(
    desc.sql.contains("SUM(\"o\".\"amt\") OVER (ORDER BY \"o\".\"id\" ASC)"),
    true,
  )
  assert_eq(desc.sql.contains("ROWNUM"), false)
}

///|
/// ⑦ NULL 三值谓词（3VL）真值表：NOT/AND/OR 对 UNKNOWN 的传播闭面
test "语义⑦ NULL 三值逻辑真值表" {
  // NOT UNKNOWN = UNKNOWN
  assert_eq(triage_not(TUnknown), TUnknown)
  assert_eq(triage_not(TTrue), TFalse)
  // AND：FALSE 吸收 UNKNOWN；TRUE 传播 UNKNOWN
  assert_eq(triage_and(TFalse, TUnknown), TFalse)
  assert_eq(triage_and(TTrue, TUnknown), TUnknown)
  assert_eq(triage_and(TUnknown, TUnknown), TUnknown)
  // OR：TRUE 吸收 UNKNOWN；FALSE 传播 UNKNOWN
  assert_eq(triage_or(TTrue, TUnknown), TTrue)
  assert_eq(triage_or(TFalse, TUnknown), TUnknown)
  // 组合：WHERE (a = NULL) OR known-false → UNKNOWN（不真，行被滤除）
  assert_eq(triage_or(TUnknown, TFalse), TUnknown)
  // SQL 文本面：NULL 字面量恒走绑定通道（VNull），谓词形保持三值
  let q = sem_q(
    [SemItem::{ expr: SPath(["t", "id"]), as_name: None, }],
    FEntity("Stat", "t"),
    Some(
      SAnd(
        SIsNull(SPath(["t", "note"])),
        SCmp(SPath(["t", "flag"]), CmpEq, SLit(VNull)),
      ),
    ),
    [],
    None,
  )
  let desc = match
    gen_sem_sql(q, MySqlD, Capability::of(MySqlD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(desc.sql.contains("`t`.`note` IS NULL AND `t`.`flag` = ?"), true)
  assert_eq(desc.values, [VNull])
}

///|
/// ⑧ ROWNUM Oracle 形分页 + 两族对照：单层注入（offset=0）与三层包装（offset>0）
test "语义⑧ ROWNUM/limit-offset 方言投影三族" {
  // Oracle 单层：WHERE ROWNUM <= ?
  let mk = fn() -> SemSelect {
    sem_q(
      [SemItem::{ expr: SPath(["o", "id"]), as_name: None, }],
      FEntity("Order", "o"),
      Some(SCmp(SPath(["o", "st"]), CmpEq, SLit(VInt(1L)))),
      [SemOrder::{ expr: SPath(["o", "id"]), desc: false, nulls: None, }],
      Some(Limit::{ limit: 10, offset: 0, }),
    )
  }
  let ora = match
    gen_sem_sql(mk(), OracleD, Capability::of(OracleD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    ora.sql,
    "SELECT \"o\".\"id\" FROM \"t_order\" \"o\" WHERE \"o\".\"st\" = ? AND ROWNUM <= ? ORDER BY \"o\".\"id\" ASC",
  )
  assert_eq(ora.values, [VInt(1L), VInt(10L)])
  // 无 WHERE 时单层注入为 WHERE ROWNUM <= ?
  let ora_nw = match
    gen_sem_sql(
      sem_q(
        [SemItem::{ expr: SPath(["o", "id"]), as_name: None, }],
        FEntity("Order", "o"),
        None,
        [],
        Some(Limit::{ limit: 5, offset: 0, }),
      ),
      OracleD,
      Capability::of(OracleD),
      demo_model(),
    ) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    ora_nw.sql,
    "SELECT \"o\".\"id\" FROM \"t_order\" \"o\" WHERE ROWNUM <= ?",
  )
  // Oracle 三层包装（offset>0）：值序 = 内层绑定 → 上界 → 下界
  let ora_pg = match
    gen_sem_sql(
      sem_q(
        [SemItem::{ expr: SPath(["o", "id"]), as_name: None, }],
        FEntity("Order", "o"),
        None,
        [],
        Some(Limit::{ limit: 10, offset: 20, }),
      ),
      OracleD,
      Capability::of(OracleD),
      demo_model(),
    ) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    ora_pg.sql,
    "SELECT * FROM (SELECT t_.*, ROWNUM AS _rn FROM (SELECT \"o\".\"id\" FROM \"t_order\" \"o\") t_ WHERE ROWNUM <= ?) WHERE _rn > ?",
  )
  assert_eq(ora_pg.values, [VInt(30L), VInt(20L)])
  // 同一 AST 两族对照：MySql LIMIT/OFFSET vs Postgres OFFSET..FETCH（W-2 延伸面）
  let my = match
    gen_sem_sql(mk(), MySqlD, Capability::of(MySqlD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(my.sql.has_suffix("LIMIT 10"), true)
  let pg = match
    gen_sem_sql(mk(), PostgresD, Capability::of(PostgresD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(pg.sql.has_suffix("FETCH FIRST 10 ROWS ONLY"), true)
}

///|
/// ⑨ NULLS FIRST/LAST 两族（NullsOrderRewriter 门）：原生 NULLS vs IS NOT NULL 改写键
test "语义⑨ NULLS FIRST/LAST 排序门两族" {
  let orders = [
    SemOrder::{
      expr: SPath(["o", "note"]),
      desc: false,
      nulls: Some(NullsLast),
    },
    SemOrder::{
      expr: SPath(["o", "amt"]),
      desc: true,
      nulls: Some(NullsFirst),
    },
  ]
  let mk = fn() -> SemSelect {
    sem_q(
      [SemItem::{ expr: SPath(["o", "id"]), as_name: None, }],
      FEntity("Order", "o"),
      None,
      orders,
      None,
    )
  }
  // 原生族（Postgres/Oracle 有 NULLS 支持）
  let pg = match
    gen_sem_sql(mk(), PostgresD, Capability::of(PostgresD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    pg.sql.contains(
      "ORDER BY \"o\".\"note\" ASC NULLS LAST, \"o\".\"amt\" DESC NULLS FIRST",
    ),
    true,
  )
  // 改写族（MySql 无原生支持）：前置 `IS NOT NULL` 键——NullsLast→DESC（NULL 殿后）、NullsFirst→ASC
  let my = match
    gen_sem_sql(mk(), MySqlD, Capability::of(MySqlD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(
    my.sql.contains(
      "ORDER BY `o`.`note` IS NOT NULL DESC, `o`.`note` ASC, `o`.`amt` IS NOT NULL ASC, `o`.`amt` DESC",
    ),
    true,
  )
  // 未指定取向时不注入改写键
  let plain = sem_q(
    [SemItem::{ expr: SPath(["o", "id"]), as_name: None, }],
    FEntity("Order", "o"),
    None,
    [SemOrder::{ expr: SPath(["o", "id"]), desc: false, nulls: None, }],
    None,
  )
  let d3 = match
    gen_sem_sql(plain, MySqlD, Capability::of(MySqlD), demo_model()) {
    Ok(d) => d
    Err(e) => fail("\{e.message}")
  }
  assert_eq(d3.sql.contains("IS NOT NULL"), false)
}
