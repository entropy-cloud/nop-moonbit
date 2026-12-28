# model 包

动态实体模型三层闭面投影包：实体/属性/域字段定义+类型+约束源闭集
（INV-DY1~DY3）+ 关系四型与 m2m 中间表两槽位冲突（INV-DY4）+
NopDynPage 页面原文面（INV-DY5）。契约来源：
`nop-dyn/nop-dyn-dao/src/main/java/io/nop/dyn/dao/` 下
entity/_gen/_NopDynEntityMeta.java、_NopDynPropMeta.java、_NopDynDomain.java、
_NopDynPage.java、_NopDynEntityRelationMeta.java + model/DynEntityMetaToOrmModel.java
（探针 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。

- `DynEntityMeta`（INV-DY1）：17 字段闭集；`is_virtual` 按 storeType=="VIRTUAL"
  投影（DynEntityMetaToOrmModel.java:214-216）。聚合面（module/propMetas/
  relationMetas/functionMetas）=宿主装载面，不落（闭裁决 (f)）。
- `DynPropMeta`（INV-DY2）：标量闭面全量携带；`mandatory()` 投影
  `Boolean.TRUE.equals(isMandatory)`（:429，运行时必填校验=宿主）。
  实测订正：闭裁决计「22 字段」为区间计数偏差——上游 _gen 标量 PROP_ID
  实测 25 个（19 业务 + version + 审计 4 + remark），偏差已入 module README/Execution。
- `DynDomain`（INV-DY3）：8 字段闭集；`DynPage`（INV-DY5）：pageContent JSON
  原样携带不解析（闭裁决 (b)）。
- 关系四型 O2O/O2M/M2O/M2M + `MiddleTableSlots` 两槽位（INV-DY4b）：
  第三关系显式抛 `EMiddleEntityConflict`（ERR_DYN_MIDDLE_ENTITY_CONFLICT，
  :100-107 源注释「静默覆盖 relationB 会导致关系丢失」）；`sort_slots`
  按实体名字典序（:110-121）。
- 错误面 `DynError` 六变体（NopDynDaoErrors 投影）+ `mk_*` 构造助手
  （跨包只读面——nop-tcc model/exec 先例形）。

零 import（闭裁决 (e)：纯逻辑面，moon.mod 按 owner 行声明 nop-core+nop-xdefs，
零消费按 WI11 口径登记「声明未消费」）。
