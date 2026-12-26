/// W10 graphql_exec: resolver 显式注册表（承袭 state_machine PredicateRegistry
/// 范式：字符串键 register/lookup + **duplicate-reject**——plan Phase 1 第 3 项
/// 要求冲突注册报错，较 state_machine 的静默覆盖更强；装配时机 = 编译期
/// 宿主显式构造（W5 §5.1 三层注册面的第 3 层）。

///|
/// resolver 契约：首参 = 当前 postgres 会话面（`&GenericClient` 对象类型：
/// query = pool 会话面，mutation = 文档级统一 Transaction 面——缺口⑥裁决：
/// 每个操作文档一次 with_transaction，文档内全部根 mutation 字段同一事务）；
/// 二参 = 参数包（schema 校验后的具名 GValue，含默认值回填）；返回 async
/// Result[Value, String]（Err = 字段级错误，进响应 errors 数组）。
pub type ResolverFn = async (&@pgpool.GenericClient, Map[String, @gql.GValue]) -> Result[
  @vae.Value,
  String,
]

///|
pub(all) struct ResolverRegistry {
  resolvers : Map[String, ResolverFn]
}

///|
pub fn ResolverRegistry::new() -> ResolverRegistry {
  ResolverRegistry::{ resolvers: Map([]), }
}

///|
/// 键 = `"<Type>.<field>"`（如 `Query.users`、`Mutation.createUser`）。
/// 重复注册 → Err（duplicate-reject，不静默覆盖）。
pub fn ResolverRegistry::register(
  self : ResolverRegistry,
  key : String,
  fn_ : ResolverFn,
) -> Result[Unit, String] {
  match self.resolvers.get(key) {
    Some(_) => Err("duplicate resolver registration: \{key}")
    None => {
      self.resolvers.set(key, fn_)
      Ok(())
    }
  }
}

///|
/// fail-closed 查表：miss 由 executor 上报字段错误（schema 校验阶段亦反查）。
pub fn ResolverRegistry::lookup(
  self : ResolverRegistry,
  key : String,
) -> ResolverFn? {
  self.resolvers.get(key)
}

///|
pub fn ResolverRegistry::size(self : ResolverRegistry) -> Int32 {
  self.resolvers.length()
}
