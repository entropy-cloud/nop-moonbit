/// nop-dao/txn/single_session：@SingleSession 会话复用投影（WI4）。
///
/// 上游锚：`nop-kernel/nop-api-core/.../annotations/orm/SingleSession.java` +
/// `nop-persistence/nop-orm/src/main/java/io/nop/orm/utils/SingleSessionFunctionInvoker.java`
/// （方法域单 session 复用：作用域内多次调用共享同一 session，方法边界结束
/// 关闭；Method/Service 拦截器 = ormTemplate.runInSession 包裹）。
///
/// INV-SS1（方法域复用）：作用域内 invoke 复用已开 session（零重复 open）；
/// 首次调用才 open（懒开）；`close` 后再 invoke 重新 open。
/// INV-SS2（作用域边界）：`close` 关闭当前 session（session 句柄 = 宿主注入
/// 闭包 `SessionOpener`，延续 WI2/WI3 注入形；真实 ORM session = session 包
/// WI2 已交付状态机，零重做）。

///|
/// 宿主 session 开启闭包（注入形；返回 session 句柄）
pub(open) trait SessionOpener {
  fn open_session(Self) -> Int32
}

///|
/// mock opener：递增句柄，open 次数可断言（复用证据）
#derive(Eq, Debug)
pub struct MockSessionOpener {
  mut next : Int32
  mut opens : Int32
}

///|
pub fn MockSessionOpener::new() -> MockSessionOpener {
  { next: 1, opens: 0, }
}

///|
pub impl SessionOpener for MockSessionOpener with fn open_session(self) -> Int32 {
  let id = self.next
  self.next = self.next + 1
  self.opens = self.opens + 1
  id
}

///|
/// @SingleSession 调用器（SingleSessionFunctionInvoker 投影）：作用域内复用
/// 单一 session 句柄
pub(all) struct SingleSessionInvoker {
  opener : &SessionOpener
  mut current : Int32?
  mut closes : Int32
}

///|
pub fn SingleSessionInvoker::new(
  opener : &SessionOpener,
) -> SingleSessionInvoker {
  { opener, current: None, closes: 0, }
}

///|
/// 当前 session（懒开：首次访问才 open_session，之后复用，INV-SS1）
pub fn SingleSessionInvoker::session(self : SingleSessionInvoker) -> Int32 {
  match self.current {
    Some(s) => s
    None => {
      let s = SessionOpener::open_session(self.opener)
      self.current = Some(s)
      s
    }
  }
}

///|
/// 作用域调用：方法域内共享同一 session（body 携句柄）
pub fn SingleSessionInvoker::invoke(
  self : SingleSessionInvoker,
  body : (Int32) -> Unit raise Error,
) -> Unit raise Error {
  body(self.session())
}

///|
/// 作用域边界关闭（close 后再 invoke 重新 open，INV-SS2）
pub fn SingleSessionInvoker::close(self : SingleSessionInvoker) -> Unit {
  if self.current is Some(_) {
    self.current = None
    self.closes = self.closes + 1
  }
}
