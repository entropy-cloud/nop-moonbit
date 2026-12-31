// nop-dao/logical_delete
//
// WI5 DELTA ②——逻辑删除语义投影（上游 @ pin
// `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 逐文件实名锚，cite 见
// `logical_delete.mbt` 包头注）：
//
// - `on_save_init`（LogicalDeleteHelper onSave + EntityPersisterImpl L308
//   调用位）：persist 前删除标志空初始化 `DELETE_FLAG_NO`(0)、删除版本空
//   初始化 0；已有值不覆盖。
// - `on_delete_convert`（LogicalDeleteHelper onDelete + EntityPersisterImpl
//   L338-339 delete→UPDATE 判定）：逻辑删除生效且未绕过 → UPDATE 写集
//   （flag=1 + newDeleteVersion；flag/version 同列仅写版本）；绕过
//   `orm_disableLogicalDelete`（IOrmEntity L737-743/L307-309）或非逻辑
//   删除模型 → 物理 DELETE。终态 DELETED 归 WI2 状态机（闭裁决 (c)，
//   session/orm_session.mbt 零重做零触碰）。
// - `delete_flag_filter`（EntityPersisterImpl L838-839 + GenSqlHelper
//   L495）：查询自动补 `flag = 0` 过滤，注入与否可观察。
// - `compile_sql`（IOrmSessionFactory.compileSql disableLogicalDelete 形）：
//   disable 位随计划承载并驱动过滤注入；租户 eq 注入（TENANT_PARAM 参数槽，
//   WI13 OA-1 编译缝最小交付）——勘误：旧表述「编译期默认过滤本体
//   （EqlTransformVisitor.collectDefaultEntityFilter）归 WI6/WI7」路由目标
//   不存在，上游本体在 nop-orm-eql 模型感知编译层，port 对应 = 本包
//   compile_sql 缝；一般 EQL AST 注入残余面归 ISS-0059。
// - `DeleteVersionGenerator` 注入 trait = `env.newDeleteVersion()` 闭包面
//   （闭裁决 (e)）；`CrudBizModel.findLogicalDeleted()` = service 层
//   Non-Goal。
//
// 投影边界：真实 SQL 执行/版本持久化 = 宿主；实体模型面消费 WI1 已交付
// `nop-orm-model` OrmEntityModel 逻辑删除字段（wire-not-rebuild）。
