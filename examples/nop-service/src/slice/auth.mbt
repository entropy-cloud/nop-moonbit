/// nop-service-example/slice/auth.mbt — 权限挂接（裁决①b）。
///
/// 组装契约（Draft Review Record ①）：
/// - 操作权限：`is_action_permitted_sc` 挂 `BizModel::invoke` 入口前
///   （两 _sc 变体直取 ServiceContext，不手工 extract_user_ctx）（INV-A1）。
/// - 数据权限：`apply_data_auth_sc` 挂查询路径——注入 `ObjDataAuth` 后返回
///   过滤后 Select（谓词经 Cond::And 与既有 where_cond 叠加）（INV-A2）。
/// - 拒绝信号：本示例以本地 `SliceError::AuthDenied` 投影（nop-biz BizError
///   构造子跨包只读；上游 403/ERR 形 = 宿主传输层，Non-Goal）（INV-A3）。

/// INV-A1：invoke 入口先判 is_action_permitted_sc，deny → 不进入 handler。
/// INV-A2：查询路径 Select 先过 apply_data_auth_sc，谓词叠加后进入执行链。
/// INV-A3：deny → SliceError::AuthDenied(action, "auth-denied") 单一错误面。

///|
/// 本示例错误面：deny 信号（BizError 构造子跨包只读，pg_crud 先例同形）。
pub suberror SliceError {
  AuthDenied(String, String)
  StoreFailed(String)
}

///|
/// 权限门挂接：action 判定（is_action_permitted_sc，admin-skip 参数投影）先于
/// BizModel::invoke（INV-A1）；deny → AuthDenied（INV-A3）。
/// permission 缺省回退 action 名；上游 permission="实体.动作" 形 → 显式传 permission。
pub fn gate_invoke(
  model : @core.BizModel,
  action : String,
  data : @value.Value,
  ctx : @core.ServiceContext,
  roles : Array[@acauth.ResourceRoles],
  admin_skip~ : Bool = false,
  permission~ : String = "",
) -> @value.Value raise Error {
  let perm = if permission == "" { action } else { permission }
  if !@acauth.is_action_permitted_sc(perm, ctx, roles, admin_skip~) {
    raise AuthDenied(action, "auth-denied")
  }
  @core.BizModel::invoke(model, action, data, Some(ctx))
}

///|
/// 查询路径挂接：Select 经 apply_data_auth_sc（ObjDataAuth 注入）返回过滤后
/// Select（INV-A2）。谓词叠加语义全在 nop-auth 既有面，示例零自实现。
pub fn authed_select(
  sel : @eql.Select,
  ctx : @core.ServiceContext,
  auths : Array[@acauth.ObjDataAuth],
) -> @eql.Select raise @acauth.AuthError {
  @acauth.apply_data_auth_sc(ctx, sel, auths)
}
