/// nop-dao/shard 分片契约测试（WI5 证据形，闭裁决 (e)：注入闭包/事件序
/// 可观察断言，零真实数据源）。

///|
/// 分片实体模型（shard_prop 消费 WI1 OrmEntityModel 字段）
fn shard_model() -> @mdl.OrmEntityModel {
  let m = @mdl.OrmEntityModel::new("Order", "t_order")
  { ..m, shard_prop: "order_id", }
}

///|
test "wi5 MissingShardPolicy 四值闭集 + 错误码字面" {
  assert_eq(SHARD_CONDITION_MISSING, "ERR_ORM_SHARD_CONDITION_MISSING")
  // WI13 OA-2：fanout 资格越界错误码字面（上游 OrmErrors L358 define
  // `nop.err.orm.shard.fanout-not-support` 名面投影）
  assert_eq(SHARD_FANOUT_NOT_SUPPORT, "ERR_ORM_SHARD_FANOUT_NOT_SUPPORT")
  let policies = [
    ShardMissingPolicy::PolicyNone,
    ShardMissingPolicy::Fail,
    ShardMissingPolicy::DefaultShard,
    ShardMissingPolicy::Fanout,
  ]
  assert_eq(policies.length(), 4)
}

///|
test "wi5 shard_key 命中 → selector 单分片（单 querySpace 约束）" {
  let m = shard_model()
  let selector = ForcedShardSelector::new("t_order_3", "qs_a")
  match
    resolve_shard(
      m,
      ShardMissingPolicy::Fail,
      selector,
      Some(@vae.Value::VInt(7L)),
      [],
    ) {
    ShardRoute::Single(sel) => {
      assert_eq(sel.shard_table, "t_order_3")
      assert_eq(sel.query_space, "qs_a")
    }
    _ => assert_eq(true, false)
  }
}

///|
test "wi5 缺分片键 + FAIL fail-fast ERR_ORM_SHARD_CONDITION_MISSING" {
  let m = shard_model()
  let selector = ForcedShardSelector::new("t_order_3", "default")
  let mut hit = false
  try resolve_shard(m, ShardMissingPolicy::Fail, selector, None, []) catch {
    ShardError::EShardConditionMissing(code) => {
      assert_eq(code, "ERR_ORM_SHARD_CONDITION_MISSING")
      hit = true
    }
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(hit, true)
}

///|
test "wi5 缺分片键 + DEFAULT_SHARD 回落缺省分片（逻辑表名位）" {
  let m = shard_model()
  let selector = ForcedShardSelector::new("t_order_3", "default")
  match resolve_shard(m, ShardMissingPolicy::DefaultShard, selector, None, []) {
    ShardRoute::Single(sel) => {
      assert_eq(sel.shard_table, "t_order")
      assert_eq(sel.query_space, "default")
    }
    _ => assert_eq(true, false)
  }
}

///|
test "wi5 缺分片键 + NONE 按逻辑表执行（无分片语义）" {
  let m = shard_model()
  let selector = ForcedShardSelector::new("t_order_3", "default")
  match resolve_shard(m, ShardMissingPolicy::PolicyNone, selector, None, []) {
    ShardRoute::Logical(table) => assert_eq(table, "t_order")
    _ => assert_eq(true, false)
  }
}

///|
test "wi13 OA-2 缺分片键 + FANOUT 空全集 fail-closed（零静默降级）" {
  let m = shard_model()
  let selector = ForcedShardSelector::new("t_order_3", "default")
  // 上游 MissingShardPolicy FANOUT 位：空分片全集 = 资格越界，抛
  // ERR_ORM_SHARD_FANOUT_NOT_SUPPORT fail-closed（不静默降级单逻辑表）
  let mut hit = false
  try resolve_shard(m, ShardMissingPolicy::Fanout, selector, None, []) catch {
    ShardError::EShardFanoutNotSupport(code) => {
      assert_eq(code, "ERR_ORM_SHARD_FANOUT_NOT_SUPPORT")
      hit = true
    }
    _ => fail("unexpected error")
  } noraise {
    _ => fail("empty physical set must fail closed")
  }
  assert_eq(hit, true)
}

///|
test "wi13 OA-2 缺分片键 + FANOUT 非空全集真展开（N 表，上游实名锚）" {
  let m = shard_model()
  let selector = ForcedShardSelector::new("t_order_3", "default")
  // MissingShardPolicy.java FANOUT「按分片全集展开执行」+ ShardDdlHelper
  // N 表展开语义（经 WI2 `@ddl.shard_table_names` 面消费）
  match
    resolve_shard(m, ShardMissingPolicy::Fanout, selector, None, [
      "t_order_0", "t_order_1", "t_order_2",
    ]) {
    ShardRoute::Fanout(plan) =>
      assert_eq(plan.table_names, ["t_order_0", "t_order_1", "t_order_2"])
    _ => assert_eq(true, false)
  }
}

///|
test "wi5 fanout_plan wire 消费 WI2 shardTableName ?? tableName 回退面" {
  let m = shard_model()
  // 空物理名数组 → 回退逻辑表名（WI2 INV-DE3）
  let fallback = fanout_plan(m, [])
  assert_eq(fallback.table_names, ["t_order"])
  // 显式 N 表展开（ShardDdlHelper N 表展开语义经 WI2 面消费）
  let multi = fanout_plan(m, ["t_order_0", "t_order_1"])
  assert_eq(multi.table_names, ["t_order_0", "t_order_1"])
}

///|
test "wi5 WI2 fail-closed 面消费：重复物理名 loud（零重建）" {
  let m = shard_model()
  let mut hit = false
  try fanout_plan(m, ["t", "t"]) catch {
    @mdl.OrmModelError::EUnsupportedOp(_) => hit = true
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(hit, true)
}

///|
test "wi5 ForcedShardSelector 恒选强制物理表" {
  let selector = ForcedShardSelector::new("t_order_9", "qs_b")
  let sel = ShardSelector::select_shard(
    selector,
    "Order",
    Some(@vae.Value::VInt(1L)),
  )
  assert_eq(sel.shard_table, "t_order_9")
  assert_eq(sel.query_space, "qs_b")
  // shard_key None 亦恒选（强制语义）
  let sel2 = ShardSelector::select_shard(selector, "Order", None)
  assert_eq(sel2.shard_table, "t_order_9")
}
