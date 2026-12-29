/// INV-SL1：sql-lib 面投影（上游 nop-persistence/nop-orm/src/main/java/io/nop/orm/
/// sql_lib/ 包 @5b0e96ca）。上游实名锚：
/// - SqlLibManager.java:113 getSqlItemModel——sqlName 按最后一个 '.' 拆 className.itemName，
///   className → `/…/<classPath>.sql.lib` 路径查 item；无 '.' 即 ERR_SQL_LIB_INVALID_SQL_NAME。
/// - SqlLibManager.java:163 invoke(sqlLibPath, sqlItemName, range, context)——双段直取路由。
/// - SqlLibManager.java:87 buildQueryBean——`<query>` item 经模板渲染出 QueryBean（绑 scope）。
/// - QuerySqlItemModel.java:83 invoke——method 缺省路由（range 有值=findPage 否则 findAll）+
///   findPage offset/limit 回写 + exists 分支。
/// - SqlFiledRowMapper.java mapRow——列名映射（'.' → 复杂属性嵌套）+ compute 字段后置求值。
/// 模板渲染（xpl）= 注入闭包；执行 = 注入 QueryRunner/ModelResolver（exec 包）；
/// 真实 JDBC/ORM 会话 = 宿主。timeout 不在本面透传（INV-QX2 排除钉定，上游 sql-lib
/// 执行链亦不消费 query.timeout）。

///|
/// sql-lib 三种 item 类型（上游 SqlItemModel 子类 QuerySqlItemModel/SqlItemModel type 分派）。
pub(all) enum SqlItemKind {
  KQuery
  KSql
  KEql
}

///|
/// 执行方法（上游 SqlMethod 枚举投影：findAll/findPage/findFirst/exists）。
#derive(Eq, Debug)
pub(all) enum SqlMethod {
  MFindAll
  MFindPage
  MFindFirst
  MExists
}

///|
/// 结果形态（上游 returnType 路由投影：Map 行 / 单列投影 / 实体闭包）。
pub(all) enum ResultShape {
  RMap
  RColumn(String)
  REntity((Map[String, @vae.Value]) -> @vae.Value)
}

///|
/// `<field>` 计算字段（上游 SqlFieldModel：name + as + computeExpr；expr.call2(map, item)
/// → 注入闭包(map)）。
pub(all) struct SqlFieldModel {
  name : String
  as_name : String?
  compute : ((Map[String, @vae.Value]) -> @vae.Value)?
}

///|
/// `<sql>`/`<eql>` 模板渲染产物（宿主 xpl 渲染闭包的返回形：SQL 文本 + 值序 + 列名序投影）。
pub(all) struct TextTemplate {
  desc : @eql.SqlDesc
  columns : Array[String]
}

///|
/// sql-lib item（上游 SqlItemModel/QuerySqlItemModel 投影）。模板渲染为注入闭包——
/// `<query>` 走 query_source（buildQueryBean 面），`<sql>`/`<eql>` 走 text_source；
/// kind 保留类型面（eql 实体翻译/ssql 原生透传的执行器选择 = 宿主适配）。
pub(all) struct SqlItem {
  name : String
  kind : SqlItemKind
  query_source : ((Map[String, @vae.Value]) -> @mdl.QueryBean)?
  text_source : ((Map[String, @vae.Value]) -> TextTemplate)?
  sql_method : SqlMethod?
  result_shape : ResultShape
  fields : Array[SqlFieldModel]
  query_space : String?
}

///|
/// sql-lib 存取注入面（上游 SqlLibModel 资源装载 + SqlItemModel 注册表投影降级）。
pub(open) trait SqlLibStore {
  /// 按库路径 + item 名取模型；None=不存在。
  fn item(Self, lib_path : String, item_name : String) -> SqlItem?
}

///|
/// sql-lib 错误面（上游 NopException ERR_SQL_LIB_INVALID_SQL_NAME / not-found 投影）。
pub(all) suberror SqlLibError {
  EInvalidSqlName(sql_name~ : String)
  ESqlItemNotFound(sql_name~ : String)
  EKindMismatch(sql_name~ : String, kind~ : String)
}

///|
/// INV-SL1（SqlLibManager.java:113）：sqlName 按最后一个 '.' 拆 className.itemName；
/// 无 '.' → EInvalidSqlName。
pub fn split_sql_name(sql_name : String) -> (String, String) raise SqlLibError {
  let parts : Array[String] = []
  for seg in sql_name.split(".") {
    parts.push(seg.to_owned())
  }
  if parts.length() < 2 {
    raise SqlLibError::EInvalidSqlName(sql_name~)
  }
  let sb = StringBuilder()
  for i in 0..<(parts.length() - 1) {
    if i > 0 {
      sb.write_string(".")
    }
    sb.write_string(parts[i])
  }
  (sb.to_string(), parts[parts.length() - 1])
}

///|
/// className → 库路径（上游 buildSqlLibPathFromClassName 同形：a.b.C → /a/b/C.sql.lib）。
pub fn sql_lib_path_from_class(class_name : String) -> String {
  let sb = StringBuilder()
  for seg in class_name.split(".") {
    sb.write_string("/")
    sb.write_string(seg.to_owned())
  }
  sb.write_string(".sql.lib")
  sb.to_string()
}

///|
/// INV-SL1（SqlLibManager.java:113 面）：全名查 item（store 注入）；不存在 →
/// ESqlItemNotFound。
pub fn get_sql_item(
  store : &SqlLibStore,
  sql_name : String,
) -> SqlItem raise SqlLibError {
  let (class_name, item_name) = split_sql_name(sql_name)
  match store.item(sql_lib_path_from_class(class_name), item_name) {
    Some(it) => it
    None => raise SqlLibError::ESqlItemNotFound(sql_name~)
  }
}

///|
/// INV-SL1（SqlLibManager.java:163 面）：双段直取（lib_path + item_name）。
pub fn get_sql_item_at(
  store : &SqlLibStore,
  lib_path : String,
  item_name : String,
) -> SqlItem raise SqlLibError {
  match store.item(lib_path, item_name) {
    Some(it) => it
    None =>
      raise SqlLibError::ESqlItemNotFound(sql_name="\{lib_path}#\{item_name}")
  }
}

///|
/// 缺省方法路由（QuerySqlItemModel.java:83 同形）：method 缺省 → range 有值=findPage
/// 否则 findAll；显式声明优先。
pub fn resolve_method(item_method : SqlMethod?, has_range : Bool) -> SqlMethod {
  match item_method {
    Some(m) => m
    None => if has_range { SqlMethod::MFindPage } else { SqlMethod::MFindAll }
  }
}
