// model

xdef 元模型 structs/枚举包（上游 `io.nop.xlang.xdef` 根面 + impl 实体字段面；
探针 HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）。

- `BodyType`（INV-X1）：上游 `XDefBodyType.java` 实态三值 list/union/map +
  `body_type_from_text`（fromText 精确匹配）；节点可无 body-type 以 Option
  缺省承载（绑定①，无 element/value/none 虚构值）。
- `SchemaKind`（INV-X2）：上游 `SchemaKind.java` 独立五值枚举
  simple/list/map/obj/union；`XDefNode::schema_kind` 分类投影 =
  上游 isSimple/isSimpleUnion/isSimpleList/isSimpleMap/isObjSchema 语义。
- `XDefOverride`（INV-X3）：全 8 值 remove/replace/prepend/append/merge/
  merge-replace/bounded-merge/merge-super + text 往返（绑定②不裁剪）。
- `XDefTypeDecl`：前缀布尔四值（deprecated/internal/mandatory/allow_cp_expr）
  + std_domain/domain/options/default_attr_names/default_value（nop-core
  Value 承载）+ `to_text`（上游 toString 镜像，含 quoteIfNecessary 投影：
  字符串含空白才引号）+ `is_compatible_with`（stdDomain+options 全等面）。
- `XDefAttribute`：name/prop_name/type + `is_unknown_attr`（name="*"）+
  `is_mandatory`（派生自 type.mandatory——上游 IXDefAttribute.isMandatory）。
- `XDefProp`：上游 IXDefProp name 面（其余宿主反射面）。
- Check 族 structs（`XDefCheckUnique/CheckRef/CheckMutex/CheckRequire` +
  `CheckScope` document/siblings/global）+ `XDefTypeModel`（def-type 约束面）。
- `XDefNode`（上游 IXDefNode/_XDefNode 投影）：attrs/children 保插入序
  （上游 LinkedHashMap）+ unknown_attr/unknown_tag 声明本体 + body_type/
  value_decl/ref_path/name/default_override/mandatory 等 + 派生面
  （get_child unknown-tag 回落、is_only_ref、has_attr/has_child）。
- `XDefinition`（INV 绑定③）：xdsl_schema/xdsl_transform/xdef_version/
  root_node/xdef_defines/all_ref_schemas/check_ns/prop_ns/default_extends +
  doc 级约束表五族；`get_define`（xdef:name 线性查找）/`is_ref_to`；
  **无 targetXdslType/schemaKind 字段**（schema_kind 仅 rootNode 派生面）。
- `local_ref`：上游 `XDefHelper.getLocalRef`（@ 本体 / '#' 段 / '.' 外部 /
  裸名本体）。
