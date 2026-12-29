# nop-dyn

`entropy-cloud/nop-dyn` 是 nop 平台 MoonBit 移植的动态实体运行时模型与校验
纯逻辑 core module（动态实体三层闭面 + 关系四型 + m2m 两槽位冲突 + 页面
原文面 + 校验投影 + 真/虚表读写投影形状）：上游 `nop-dyn/`（8 maven 子模块
api/codegen/dao/meta/service/web/app/deploy + model/ 目录，src/main java 122 +
test java 29：api 47 / dao 41 / service 45 / web 3 / app 1 / codegen 1）可移植
面为 nop-dyn-dao 内模型闭面与 DynEntityMetaToOrmModel 纯校验谓词
（Closed Adjudication (a)-(d)），其余为宿主面（(f) 排除面确认）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，`git merge-base --is-ancestor` 对上游 HEAD `533c6017304f` OK）。
逐文件探针钉定：

- `nop-dyn-dao/.../entity/_gen/_NopDynEntityMeta.java`（17 字段闭集 :25-109）
- `nop-dyn-dao/.../entity/_gen/_NopDynPropMeta.java`（标量闭面 :25-121）
- `nop-dyn-dao/.../entity/_gen/_NopDynDomain.java`（8 字段闭集 :25-77）
- `nop-dyn-dao/.../entity/_gen/_NopDynPage.java`（7 字段 :25-84）
- `nop-dyn-dao/.../entity/_gen/_NopDynEntityRelationMeta.java`（关系面）
- `nop-dyn-dao/.../model/DynEntityMetaToOrmModel.java`（校验六条源点 +
  真/虚表投影形状）
- `nop-dyn-dao/.../model/OrmModelToDynEntityMeta.java`（逆向回填 :52-99）
- `nop-kernel/nop-commons/.../type/StdSqlType.java`（类型闭集与别名解析）

**关键发现（闭裁决逐项）**：

- **无独立表单模型**（(b)）：上游 `nop-dyn/` 全部 src/main 零 form 模型类
  （"form" 命中均 transform/copyright 字样）；平台 form 模型在 nop-form/
  nop-xui（独立上游模块，不在本 WI 面）。本 module 仅携带 NopDynPage 7 字段
  （pageContent JSON 原样携带、不解析）+ DynPropMeta.uiShow/uiControl 两字段。
- **无字段级枚举校验**（(c)）：dictName 仅作列标注投影（:435 同层），上游
  无枚举值校验逻辑；枚举运行时=宿主 dict 层（nop-sys 已交付面）。
- **xdefs 零消费**（(e)）：`grep -rl "io.nop.xdef"` 全 nop-dyn 零命中，全子
  模块 pom 无 nop-xdefs 依赖；moon.mod 按 owner 行（module map §6.5）声明
  nop-core+nop-xdefs，两包实测**零 import**——按 WI11「声明未消费」口径
  登记（零消费先例成立），module map 行交付订正同落。
- **m2m 两槽位冲突显式抛**（(a)）：`ERR_DYN_MIDDLE_ENTITY_CONFLICT`
  （:100-107 源注释「中间表只有两个关联槽位，第三个关系静默覆盖 relationB
  会导致该关系丢失」）；槽位排序按实体名字典序（:110-121）。
- **校验六条源点**（(c)，全部在 DynEntityMetaToOrmModel.java）：必填投影
  （:429）/ 类型未知名显式抛（:553-558）/ 精度缺省 DECIMAL=38 其余=100
  （:486-490，源注释「避免 VARCHAR(1) 截断」）/ SQL 名白名单（:492-502）/
  默认值五禁符（:504-514，源注释「缺省值按原文拼入 DEFAULT 子句，禁止语句
  分隔符与注释」）/ 虚表 dynPropMapping 校验（:381-385）。
- **实测订正**：闭裁决 (a) 计 `_NopDynPropMeta`「22 字段」为区间计数偏差——
  上游 _gen 标量 PROP_ID 实测 25 个（19 业务 + version + 审计 4 + remark），
  本投影按上游闭面全量携带（偏差登记于 plan Execution + src/model/README）。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/model` | DynEntityMeta/DynPropMeta/DynDomain 闭面 + 关系四型 + m2m 两槽位 + DynPage 原文面 + DynError 六变体 | INV-DY1~DY5 |
| `src/val` | StdSqlType 闭集 + 校验六条投影 + 真/虚表实体投影形状 + m2m 回填 | INV-DV1~DV4 |

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| 三层实体闭面（_gen 三实体 PROP 梯） | `DynEntityMeta`/`DynPropMeta`/`DynDomain` 全量标量闭面 | 保真（DynPropMeta 字段计数偏差已订正登记） |
| 关系四型 + joinOn 单条件 | `RelationType` 四变体 + `DynEntityRelationMeta` left/rightPropName | 保真 |
| m2m 两槽位 + 冲突 + 排序 | `MiddleTableSlots.add_relation`/`sort_slots` + EMiddleEntityConflict | 保真 |
| 校验六条源点（meta→ORM 变换即校验点） | `src/val` resolve/is_valid_sql_name/check_default_value/default_precision/project_column/project_entity | 保真 |
| StdSqlType 枚举 + fromStdName 别名 | `src/val.StdSqlType` 28 成员自建闭集（jdbcType/stdDataType 投影） | 保真（投影闭集，不带 nop-commons） |
| 真/虚表读写投影形状（DynamicOrmEntity/tableView/filters/alias） | `EntityProjection`/`ColumnProjection`/`AliasProjection` 纯 struct | 形状投影（运行时=宿主） |
| 逆向 OrmModelToDynEntityMeta 回填 | `backfill_m2m_relations`（mappingTable→关系对） | 形状投影 |
| NopDynPage + pageContent JSON schema | `DynPage` 原文携带不解析 | 原文面（页面/表单渲染=宿主） |
| **独立表单模型** | **不存在**——上游 nop-dyn 无 form 模型类（form 在 nop-form/nop-xui） | 不移植（闭裁决 (b)） |
| 字段级枚举校验 | **不存在**——dictName 仅标注投影，枚举运行时=宿主 dict 层 | 不移植（闭裁决 (c)） |
| 动态 ORM 运行时（DynOrmModelProvider 租户缓存 + volatile DCL 懒加载） | 宿主（ISS-0009 域） | 宿主 |
| xdef/orm.xml/XDSL 解析、DynCodeGen/GptCodeGen codegen 族 | 宿主或后续 | 宿主 |
| 14 INopDyn*Biz + 14 NopDyn*BizModel CRUD 壳 + 30 api beans + 16 crud 接口 | 宿主 | 宿主 |
| web/app/deploy/meta 模块；NopDynFile/NopDynPatchFile/NopDynSql/NopDynFunctionMeta | 宿主 / 本 WI 不移植 | 排除（闭裁决 (f)） |
| WI5 DELTA 残留：动态表单页面渲染/文件/SQL/codegen | 本 WI 增动态实体 meta 校验 fail-closed 门序块（val_wbtest，对 NopDynEntityMetaBizModel） | 宿主或后续 WI |

**deps 口径（(e)）**：moon.mod 按 owner 行声明 `nop-core`、`nop-xdefs`；
上游实消费（nop-api-core/nop-orm/nop-commons/nop-core）均为变换/宿主载体，
本 module 两包纯逻辑面**零 import**——按 WI11「声明未消费」口径登记。
