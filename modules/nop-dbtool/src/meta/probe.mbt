///|
/// 私有探测 trait（INV-B2，Closed Adjudication ⑤）：catalog/schema/table/column/
/// index 读取 → DataBaseMeta 封闭容器；上游真源 JdbcMetaDiscovery.java（664 行，
/// javax DataSource/Connection/DatabaseMetaData）= JDBC 全宿主，本包只定契约。
/// nop-dao Driver trait（begin/commit/rollback/execute/events）不承载元数据探测
/// ——零消费，moon.pkg 不 import（§6.3 deps cell「声明未消费」注记）。
priv trait DbProbe {
  fn probe(Self) -> DataBaseMeta raise DbToolError
}

///|
/// 探测执行助手（trait 约束消费 DbProbe）
fn[T : DbProbe] probe_with(p : T) -> DataBaseMeta raise DbToolError {
  DbProbe::probe(p)
}

///|
/// 固定目录探测 stub（内存装配面：内存构造即 DataBaseMeta 直接装配，INV-B1——
/// 上游无 InMemoryDbMeta/IDbMeta；priv 面，不进 mbti，JDBC 反向发现后续 WI
/// 宿主落地）
priv struct FixedProbe {
  meta : DataBaseMeta
}

///|
impl DbProbe for FixedProbe with fn probe(self) -> DataBaseMeta raise DbToolError {
  if self.meta.tables.length() == 0 {
    raise DbToolError::EProbe("empty catalog")
  }
  self.meta
}

///|
/// 固定目录探测入口（内存装配 stub 消费点，INV-B1/B2：内存构造即 DataBaseMeta
/// 直接装配——上游无 InMemoryDbMeta/IDbMeta；JDBC 反向发现后续 WI 宿主按
/// DbProbe 契约适配落地；空目录响亮 EProbe）
pub fn probe_fixed(meta : DataBaseMeta) -> DataBaseMeta raise DbToolError {
  probe_with({ meta, })
}
