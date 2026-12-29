/// exec 包白盒测试矩阵：split 划分计数、透传复制矩阵（11 项 + timeout 不透传）、
/// 维度解析三源、合并对齐矩阵（null 保留/IN 分片/空主表跳过/多维度 OR-of-AND）、
/// 聚合 SQL 合成形态、失败路径（④⑤⑥⑦⑧裁决承载）。

///|
fn fld(name : String) -> @mdl.QueryFieldBean {
  {
    owner: None,
    name,
    alias_name: None,
    agg_func: None,
    has_expression: false,
    formula: None,
    internal: false,
  }
}

///|
fn owned(owner : String, name : String) -> @mdl.QueryFieldBean {
  { ..fld(name), owner: Some(owner), }
}

///|
fn grp(name : String) -> @mdl.GroupFieldBean {
  { owner: None, name, }
}

///|
fn default_query() -> @mdl.QueryBean {
  {
    name: None,
    offset: 0L,
    limit: 0,
    cursor: None,
    find_prev: false,
    distinct: false,
    fields: None,
    aggregates: false,
    source_name: Some("t_main"),
    dim_fields: None,
    joins: None,
    left_join_props: None,
    filter: None,
    order_by: None,
    group_by: None,
    timeout: None,
    disable_logical_delete: false,
  }
}

///|
/// 关联解析 stub：主键 id + orders 一对多关联（id → cust_id）
fn resolver() -> StubResolver {
  let rel : EntityRelation = {
    ref_entity_name: "t_orders",
    collection_name: "orders",
    ref_prop_name: "cust",
    joins: [
      { left_prop: Some("id"), right_prop: Some("cust_id"), left_value: None, },
    ],
  }
  { primary: "t_main", pk: ["id"], rels: Map::from_array([("orders", rel)]), }
}

///|
priv struct StubResolver {
  primary : String
  pk : Array[String]
  rels : Map[String, EntityRelation]
}

///|
impl ModelResolver for StubResolver with fn primary_entity_name(self) -> String {
  self.primary
}

///|
impl ModelResolver for StubResolver with fn pk_columns(
  self,
  source_name : String,
) -> Array[String] {
  let _ = source_name
  self.pk
}

///|
impl ModelResolver for StubResolver with fn relation(self, owner_alias : String) -> EntityRelation? {
  self.rels.get(owner_alias)
}

///|
/// 行集 stub：记录 SQL 文本，按调用序弹出预置行集
priv struct StubRunner {
  sqls : Array[String]
  mut queue : Array[Array[Array[@vae.Value]]]
}

///|
impl QueryRunner for StubRunner with fn query(self, desc : @eql.SqlDesc) -> Array[
  Array[@vae.Value],
] {
  self.sqls.push(desc.sql)
  if self.queue.length() == 0 {
    return []
  }
  let first = self.queue[0]
  let rest : Array[Array[Array[@vae.Value]]] = []
  for i in 1..<self.queue.length() {
    rest.push(self.queue[i])
  }
  self.queue = rest
  first
}

///|
fn runner_of(rows : Array[Array[Array[@vae.Value]]]) -> StubRunner {
  { sqls: [], queue: rows, }
}

///|
/// split 错误分类（受检错误捕获 + 提前 return）
fn split_err_kind(q : @mdl.QueryBean, r : &ModelResolver) -> String {
  let _ = split(q, r) catch {
    @mdl.EUnsupportedFieldAttr(..) => return "attr"
    @mdl.EDuplicateFieldLabel(..) => return "dup"
    @mdl.ENoDimFields(..) => return "no-dim"
    @mdl.EDimFieldsMismatch(..) => return "mismatch"
    @mdl.EInvalidJoin(..) => return "invalid-join"
    @mdl.EUnknownRelation(owner_alias=o) => return "unknown-rel:\{o}"
    _ => return "other"
  }
  "ok"
}

///|
fn count_sub(s : String, sep : String) -> Int32 {
  s.split(sep).collect().length() - 1
}

///|
test "split 划分计数：仅主表=1；关系推导=2；显式 join=2；未消费别名跳过" {
  let r = resolver()
  assert_eq(
    split({ ..default_query(), fields: Some([fld("name")]), }, r).length(),
    1,
  )
  assert_eq(
    split(
      {
        ..default_query(),
        fields: Some([fld("name"), owned("orders", "amount")]),
      },
      r,
    ).length(),
    2,
  )
  let src : @mdl.QuerySourceBean = {
    source_name: "t_orders",
    join_alias: "orders",
    filter: None,
    dim_fields: None,
    join_type: None,
    conditions: Some([{ left_field: Some("id"), right_field: Some("cust_id"), }]),
  }
  assert_eq(
    split(
      {
        ..default_query(),
        fields: Some([fld("name"), owned("orders", "amount")]),
        joins: Some([src]),
      },
      r,
    ).length(),
    2,
  )
  let unused : @mdl.QuerySourceBean = {
    source_name: "t_other",
    join_alias: "ghost",
    filter: None,
    dim_fields: None,
    join_type: None,
    conditions: None,
  }
  assert_eq(
    split(
      { ..default_query(), fields: Some([fld("name")]), joins: Some([unused]), },
      r,
    ).length(),
    1,
  )
}

///|
test "透传复制矩阵：11 项逐字 + groupBy 深复制不透传（INV-QX2）" {
  let r = resolver()
  let group_by : Array[@mdl.GroupFieldBean] = [grp("name")]
  let q : @mdl.QueryBean = {
    name: Some("q"),
    offset: 10L,
    limit: 5,
    cursor: Some("c"),
    find_prev: false,
    distinct: true,
    fields: Some([fld("name")]),
    aggregates: false,
    source_name: Some("t_main"),
    dim_fields: None,
    joins: None,
    left_join_props: Some(["p"]),
    filter: Some(@eql.Cond::IsNull(@eql.Expr::Col("name"))),
    order_by: Some([
      { owner: None, name: "name", desc: true, nulls_first: Some(true), },
    ]),
    group_by: Some(group_by),
    timeout: None,
    disable_logical_delete: true,
  }
  let parts = split(q, r)
  assert_eq(parts.length(), 1)
  let main = parts[0]
  assert_eq(main.name, Some("q"))
  assert_eq(main.source_name, "t_main")
  assert_eq(main.filter, Some(@eql.Cond::IsNull(@eql.Expr::Col("name"))))
  assert_eq(main.cursor, Some("c"))
  assert_eq(
    main.order_by,
    Some([{ owner: None, name: "name", desc: true, nulls_first: Some(true), }]),
  )
  assert_eq(main.limit, 5)
  assert_eq(main.offset, 10L)
  assert_eq(main.distinct, true)
  assert_eq(main.left_join_props, Some(["p"]))
  assert_true(main.disable_logical_delete)
  assert_eq(main.group_by, [grp("name")])
  // groupBy 复制语义：split 后原集合追加不影响产物
  group_by.push(grp("extra"))
  assert_eq(main.group_by, [grp("name")])
}

///|
test "timeout 不透传：含/不含 timeout 的执行 SQL 文本逐字相等（INV-QX2）" {
  let r = resolver()
  let base : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name"), owned("orders", "amount")]),
  }
  let with_timeout = { ..base, timeout: Some(9), }
  let run1 = runner_of([[[@vae.VStr("a"), @vae.VInt(1)]]])
  let run2 = runner_of([[[@vae.VStr("a"), @vae.VInt(1)]]])
  let _ = execute(base, r, run1)
  let _ = execute(with_timeout, r, run2)
  assert_eq(run1.sqls, run2.sqls)
}

///|
test "维度推断（split 面）：主键回退 + internal 维度列追加与下标（INV-QX3）" {
  let r = resolver()
  let parts = split({ ..default_query(), fields: Some([fld("name")]), }, r)
  let main = parts[0]
  assert_eq(main.dim_fields, ["id"])
  assert_eq(main.dim_field_indexes, [1])
  assert_eq(main.fields.length(), 2)
  assert_true(main.fields[1].internal)
}

///|
test "子查询维度解析三源：显式 dimFields / conditions 位置对应 / 非聚合回退（INV-QX3）" {
  let r = resolver()
  // 三源一：显式 dim_fields
  let s1 : @mdl.QuerySourceBean = {
    source_name: "t_orders",
    join_alias: "orders",
    filter: None,
    dim_fields: Some(["cust_no"]),
    join_type: None,
    conditions: None,
  }
  let p1 = split(
    {
      ..default_query(),
      fields: Some([fld("name"), owned("orders", "amount")]),
      joins: Some([s1]),
    },
    r,
  )
  assert_eq(p1[1].dim_fields, ["cust_no"])
  // 三源二：conditions 位置对应（主维度 id → cust_id）
  let s2 : @mdl.QuerySourceBean = {
    source_name: "t_orders",
    join_alias: "orders",
    filter: None,
    dim_fields: None,
    join_type: None,
    conditions: Some([{ left_field: Some("id"), right_field: Some("cust_id"), }]),
  }
  let p2 = split(
    {
      ..default_query(),
      fields: Some([fld("name"), owned("orders", "amount")]),
      joins: Some([s2]),
    },
    r,
  )
  assert_eq(p2[1].dim_fields, ["cust_id"])
  // 三源三：非聚合回退（无 dims/conditions，子字段非聚合 → 字段名序列）
  let s3 : @mdl.QuerySourceBean = {
    source_name: "t_orders",
    join_alias: "orders",
    filter: None,
    dim_fields: None,
    join_type: None,
    conditions: None,
  }
  let p3 = split(
    {
      ..default_query(),
      fields: Some([fld("name"), owned("orders", "amount")]),
      joins: Some([s3]),
    },
    r,
  )
  assert_eq(p3[1].dim_fields, ["amount"])
  // 失败：全聚合子表无维度声明 → ENoDimFields
  let s3_base : @mdl.QueryFieldBean = owned("orders", "amount")
  let agg_sub : @mdl.QueryFieldBean = { ..s3_base, agg_func: Some("sum"), }
  let q4 : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name"), agg_sub]),
    joins: Some([s3]),
  }
  assert_eq(split_err_kind(q4, r), "no-dim")
}

///|
test "合并对齐：维度键精确匹配回填全部匹配行（INV-QE4）" {
  let r = resolver()
  let run = runner_of([
    [
      [@vae.VStr("a"), @vae.VInt(1)],
      [@vae.VStr("a2"), @vae.VInt(1)],
      [@vae.VStr("b"), @vae.VInt(2)],
    ],
    [[@vae.VInt(100), @vae.VInt(1)], [@vae.VInt(200), @vae.VInt(2)]],
  ])
  let res = execute(
    {
      ..default_query(),
      fields: Some([fld("name"), owned("orders", "amount")]),
    },
    r,
    run,
  )
  assert_eq(res.length(), 3)
  // 同一维度值多行：子表数据回填所有匹配行
  assert_eq(res[0].get("amount"), Some(@vae.VInt(100)))
  assert_eq(res[1].get("amount"), Some(@vae.VInt(100)))
  assert_eq(res[2].get("amount"), Some(@vae.VInt(200)))
  // internal 维度列不进结果标签
  assert_eq(res[0].get("id"), None)
  assert_eq(res[0].get("cust_id"), None)
  assert_eq(res[0].get("name"), Some(@vae.VStr("a")))
}

///|
test "null 维度保留：键面 NULL≠空串，子查询过滤走 IS NULL 分支（INV-QE2/QE3）" {
  let r = resolver()
  let run = runner_of([
    [[@vae.VStr("a"), @vae.VNull]],
    [[@vae.VInt(7), @vae.VNull]],
  ])
  let q : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name"), owned("orders", "amount")]),
    filter: Some(@eql.Cond::IsNotNull(@eql.Expr::Col("name"))),
  }
  let res = execute(q, r, run)
  assert_eq(res[0].get("amount"), Some(@vae.VInt(7)))
  // filterSub（主查询带过滤）→ 子查询 SQL 含 IS NULL 分支
  assert_true(run.sqls[1].contains("IS NULL"))
}

///|
test "单维度 IN 分片 1000：1500 维度值 → 2 个 IN 分支（INV-QE3）" {
  let r = resolver()
  let main_rows : Array[Array[@vae.Value]] = []
  for i in 1..<1501 {
    main_rows.push([@vae.VStr("n\{i}"), @vae.VInt(i.to_int64())])
  }
  let run = runner_of([main_rows, []])
  let q : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name"), owned("orders", "amount")]),
    filter: Some(@eql.Cond::IsNotNull(@eql.Expr::Col("name"))),
  }
  let _ = execute(q, r, run)
  assert_eq(count_sub(run.sqls[1], " IN ("), 2)
  assert_false(run.sqls[1].contains("IS NULL"))
}

///|
test "多维度：OR-of-AND(eq/isNull)，不走 IN 分片（INV-QE3）" {
  let rel : EntityRelation = {
    ref_entity_name: "t_orders",
    collection_name: "orders",
    ref_prop_name: "cust",
    joins: [
      { left_prop: Some("id"), right_prop: Some("cust_id"), left_value: None, },
      { left_prop: Some("org"), right_prop: Some("org_id"), left_value: None, },
    ],
  }
  let r : StubResolver = {
    primary: "t_main",
    pk: ["id", "org"],
    rels: Map::from_array([("orders", rel)]),
  }
  let run = runner_of([
    [[@vae.VStr("a"), @vae.VInt(1), @vae.VNull]],
    [[@vae.VInt(7), @vae.VInt(1), @vae.VNull]],
  ])
  let q : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name"), owned("orders", "amount")]),
    filter: Some(@eql.Cond::IsNotNull(@eql.Expr::Col("name"))),
  }
  let res = execute(q, r, run)
  assert_eq(res[0].get("amount"), Some(@vae.VInt(7)))
  assert_true(run.sqls[1].contains(" IS NULL"))
  assert_true(run.sqls[1].contains("= ?"))
  assert_false(run.sqls[1].contains(" IN ("))
}

///|
test "空主表跳过全部子查询（INV-QE4）" {
  let r = resolver()
  let run = runner_of([[]])
  let res = execute(
    {
      ..default_query(),
      fields: Some([fld("name"), owned("orders", "amount")]),
    },
    r,
    run,
  )
  assert_eq(res.length(), 0)
  assert_eq(run.sqls.length(), 1)
}

///|
test "子表过滤仅优化：无分页无过滤 → 子查询无 WHERE，未命中子行仍被精确匹配忽略（INV-QE4）" {
  let r = resolver()
  let run = runner_of([
    [[@vae.VStr("a"), @vae.VInt(1)]],
    [[@vae.VInt(100), @vae.VInt(1)], [@vae.VInt(999), @vae.VInt(99)]],
  ])
  let res = execute(
    {
      ..default_query(),
      fields: Some([fld("name"), owned("orders", "amount")]),
    },
    r,
    run,
  )
  assert_eq(res[0].get("amount"), Some(@vae.VInt(100)))
  assert_false(run.sqls[1].contains("WHERE"))
}

///|
test "聚合主查询 SQL 本包合成：agg 列直出 + GROUP BY 维度（INV-QS1 ⑥裁决）" {
  let r = resolver()
  let agg = { ..fld("amount"), agg_func: Some("sum"), }
  let run = runner_of([[]])
  let q : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([agg, fld("org")]),
  }
  let _ = execute(q, r, run)
  assert_true(run.sqls[0].contains("sum(\"amount\")"))
  assert_true(run.sqls[0].contains("FROM \"t_main\""))
  assert_true(run.sqls[0].contains("GROUP BY \"org\""))
  // 主查询聚合 + 子表字段：显式维度走 SELECT 面为非聚合路径，聚合路径子查询仍为非聚合
  assert_false(run.sqls[0].contains("\"sum"))
}

///|
test "聚合查询全聚合形态：无 groupBy 无维度（全局聚合）+ 子表字段声明 → ENoDimFields" {
  let r = resolver()
  let total : @mdl.QueryFieldBean = { ..fld("total"), agg_func: Some("sum"), }
  let q : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([total, owned("orders", "amount")]),
  }
  assert_eq(split_err_kind(q, r), "no-dim")
}

///|
test "聚合查询显式维度并入 GROUP BY（SQL 合法性，③裁决）" {
  let r = resolver()
  let agg = { ..fld("amount"), agg_func: Some("count"), }
  let run = runner_of([[]])
  let q : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([agg]),
    dim_fields: Some(["org"]),
  }
  let _ = execute(q, r, run)
  assert_true(run.sqls[0].contains("count(\"amount\")"))
  assert_true(run.sqls[0].contains("GROUP BY \"org\""))
}

///|
test "失败路径：重复 label / 维度数不匹配 / 未知关联（INV-QX3）" {
  let r = resolver()
  let dup : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("a"), { ..fld("b"), alias_name: Some("a"), }]),
  }
  assert_eq(split_err_kind(dup, r), "dup")
  let s2 : @mdl.QuerySourceBean = {
    source_name: "t_orders",
    join_alias: "orders",
    filter: None,
    dim_fields: Some(["cust_id", "extra"]),
    join_type: None,
    conditions: None,
  }
  let mismatch : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name"), owned("orders", "amount")]),
    joins: Some([s2]),
  }
  assert_eq(split_err_kind(mismatch, r), "mismatch")
  let ghost : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name"), owned("nowhere", "amount")]),
  }
  assert_eq(split_err_kind(ghost, r), "unknown-rel:nowhere")
}

///|
test "非聚合主查询走 nop-eql Select 面：DISTINCT/ORDER BY/分页形态（INV-QS1）" {
  let r = resolver()
  let run = runner_of([[]])
  let q : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name")]),
    distinct: true,
    order_by: Some([
      { owner: None, name: "name", desc: true, nulls_first: None, },
    ]),
    limit: 5,
    offset: 10L,
  }
  let _ = execute(q, r, run)
  assert_true(run.sqls[0].contains("SELECT DISTINCT"))
  assert_true(run.sqls[0].contains("ORDER BY \"name\" DESC"))
  // Postgres 方言分页形态（nop-eql emit_pagination）
  assert_true(run.sqls[0].contains("OFFSET 10 ROWS"))
  assert_true(run.sqls[0].contains("FETCH FIRST 5 ROWS ONLY"))
}

///|
test "count 优化面：count 形与列表形解耦——fields/orderBy/limit/distinct/timeout 不进 count 形（INV-QC1 DaoQueryHelper:274）" {
  let r = resolver()
  let base : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name")]),
    filter: Some(
      @eql.Cond::Compare(
        @eql.Expr::Col("a"),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@vae.VInt(1L)),
      ),
    ),
    left_join_props: Some(["p.sub"]),
    order_by: Some([
      { owner: None, name: "name", desc: true, nulls_first: None, },
    ]),
    limit: 5,
    offset: 10L,
    distinct: true,
    timeout: Some(7),
  }
  let desc = query_to_count_sql(base, r)
  assert_eq(
    desc.sql,
    "select count(1) from \"t_main\" left join o.p.sub where \"a\" = ?",
  )
  assert_eq(desc.values, [@vae.VInt(1L)])
  // timeout/列表形字段不进 count 形：去掉 timeout 后 count 形逐字一致（含值序）
  let no_timeout : @mdl.QueryBean = { ..base, timeout: None, }
  assert_eq(query_to_count_sql(no_timeout, r).sql, desc.sql)
  assert_eq(query_to_count_sql(no_timeout, r).values, desc.values)
  // sourceName 缺省回退 resolver 主实体
  let no_src : @mdl.QueryBean = { ..default_query(), source_name: None, }
  assert_eq(
    query_to_count_sql(no_src, r).sql,
    "select count(1) from \"t_main\"",
  )
}

///|
fn count_err_kind(q : @mdl.QueryBean, r : &ModelResolver) -> String {
  let _ = query_to_count_sql(q, r) catch {
    @mdl.EInvalidPropPath(path=p) => return "bad:\{p}"
    _ => return "other"
  }
  "ok"
}

///|
test "count 优化面：非法 left join prop path 显式报错（Guard.checkArgument 投影）" {
  let r = resolver()
  let bad : @mdl.QueryBean = {
    ..default_query(),
    left_join_props: Some(["a;drop"]),
  }
  assert_eq(count_err_kind(bad, r), "bad:a;drop")
}

///|
test "边界族：timeout 不透传且无 SQL 位 / distinct 进主查询 SQL / disableLogicalDelete 只承载在模型位（宿主 session 语义）" {
  let r = resolver()
  // timeout：split 产物无字段位，执行 SQL 与 timeout=None 逐字一致（INV-QX2 排除钉定）
  let with_timeout : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name")]),
    timeout: Some(5),
  }
  let parts = split(with_timeout, r)
  assert_eq(parts.length(), 1)
  let run_a = runner_of([[]])
  let _ = execute(with_timeout, r, run_a)
  let run_b = runner_of([[]])
  let _ = execute({ ..with_timeout, timeout: None, }, r, run_b)
  assert_eq(run_a.sqls[0], run_b.sqls[0])
  assert_false(@mdl.pass_through_fields().contains("timeout"))
  // distinct：透传清单第 9 项，进主查询 SQL 文本
  let distinct_q : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name")]),
    distinct: true,
  }
  let run_c = runner_of([[]])
  let _ = execute(distinct_q, r, run_c)
  assert_true(run_c.sqls[0].contains("SELECT DISTINCT"))
  // disableLogicalDelete：透传复制到主查询模型位；SQL 文本无承载位（逻辑删除过滤=宿主 session 语义）
  let dld : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name")]),
    disable_logical_delete: true,
  }
  let main = split(dld, r)[0]
  assert_true(main.disable_logical_delete)
  let run_d = runner_of([[]])
  let _ = execute(dld, r, run_d)
  let run_e = runner_of([[]])
  let _ = execute({ ..dld, disable_logical_delete: false, }, r, run_e)
  assert_eq(run_d.sqls[0], run_e.sqls[0])
  // existsByQuery 主查询边界（INV-QX5 OrmEntityDao:591）：子表字段不产生第二次执行
  let ghost : @mdl.QueryBean = {
    ..default_query(),
    fields: Some([fld("name"), owned("orders", "amount")]),
  }
  let run_f = runner_of([[[@vae.VStr("a")]]])
  let exists = exists_by_query(ghost, r, run_f)
  assert_true(exists)
  assert_eq(run_f.sqls.length(), 1)
  assert_false(run_f.sqls[0].contains("t_orders"))
}
