/// nop-dao/txn/interceptor：@Tx 注解拦截面 + mutation 默认事务投影（WI4
/// INV-TX7/INV-TX8）。
///
/// 上游锚：`nop-dao/.../txn/interceptor/TransactionalMethodInterceptor.java`
/// （读注解 → runInTransaction，缺省 REQUIRED）+
/// `interceptor/TransactionServiceInterceptor.java`（服务级声明面）+
/// `nop-service-framework/nop-biz/.../decorator/TransactionActionDecoratorCollector.java`
/// L53-55（`BIZ_ACTION_TYPE_MUTATION` → defaultTransactional；本包为该边界投影，
/// nop-biz 源零触碰——闭裁决 (b) DELIVERED 划界）。

///|
/// @Tx 注解投影（方法级缺省事务注解；缺省传播 REQUIRED）
#derive(Eq, Debug)
pub struct TxAnnotation {
  propagation : TxPropagation
}

///|
pub fn TxAnnotation::default() -> TxAnnotation {
  { propagation: Required, }
}

///|
pub fn TxAnnotation::of(p : TxPropagation) -> TxAnnotation {
  { propagation: p, }
}

///|
/// 业务动作类型闭集（TransactionActionDecoratorCollector L53-55 投影：
/// mutation → defaultTransactional = true；query/其它 → false，INV-TX8）
#derive(Eq, Debug)
pub(all) enum BizActionType {
  Mutation
  Query
  Other(String)
}

///|
/// mutation 默认事务判定（TransactionActionDecoratorCollector L53-55 逐分支）
pub fn default_transactional(t : BizActionType) -> Bool {
  match t {
    Mutation => true
    Query => false
    Other(_) => false
  }
}

///|
/// 方法级 @Tx 拦截（TransactionalMethodInterceptor 投影）：注解在位 → 按注解
/// 传播 runInTransaction；注解缺位 → body 直跑零事务（INV-TX7）
pub fn transactional_method_intercept(
  t : TxTemplate,
  ann : TxAnnotation?,
  group : Int32,
  body : () -> Unit raise Error,
) -> Unit raise Error {
  match ann {
    Some(a) => t.run_in_transaction(group, a.propagation, body)
    None => body()
  }
}

///|
/// 服务级事务声明拦截（TransactionServiceInterceptor 投影）：服务声明
/// `<txn>` 在位 → REQUIRED 事务包裹；缺位 → 直跑
pub fn transaction_service_intercept(
  t : TxTemplate,
  txn_declared : Bool,
  group : Int32,
  body : () -> Unit raise Error,
) -> Unit raise Error {
  if txn_declared {
    t.run_in_transaction(group, Required, body)
  } else {
    body()
  }
}

///|
/// mutation 默认事务装饰（TransactionActionDecorator 投影）：动作类型
/// defaultTransactional → 事务包裹，否则直跑；传播缺省 REQUIRED
pub fn transaction_action_decorate(
  t : TxTemplate,
  action : BizActionType,
  group : Int32,
  body : () -> Unit raise Error,
) -> Unit raise Error {
  if default_transactional(action) {
    t.run_in_transaction(group, Required, body)
  } else {
    body()
  }
}
