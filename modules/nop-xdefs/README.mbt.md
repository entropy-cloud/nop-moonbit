// nop-xdefs

`entropy-cloud/nop-xdefs` 是 nop 平台 MoonBit 移植的 xdef 元模型定义/解析/校验
纯数据+树 module：`XDefinition/XDefNode/XDefAttribute/XDefProp` 元模型 structs
（绑定①BodyType = 上游 XDefBodyType 实态三值 list/union/map、SchemaKind 独立
五值枚举 simple/list/map/obj/union；绑定②Override 全 8 值 remove/replace/
prepend/append/merge/merge-replace/bounded-merge/merge-super 不裁剪；绑定③
XDefinition 字段 = 上游实态 xdslSchema/xdslTransform/refSchemas/xdefVersion/
rootNode/xdefDefines/checkNs/propNs/defaultExtends + doc 级约束表
checkUniques/CheckRefs/CheckMutexs/CheckRequires/DefTypes——无
targetXdslType/schemaKind 字段）+ XNode→元模型解析（绑定④schema 绑定命名空间
解析，绝不硬编码 `xdef:` 字面——`<xdef-meta:unknown-tag>` 自举形态天然支持；
绑定⑤属性类型声明前缀语法 `~`deprecated/`!`mandatory/`&`internal/`#`cp-expr
前缀 + stdDomain[domain] + :options + =default + @attr: 逐面移植）+ 编译
（xdef-ref 引用解析排程：本地 define / 外部路径经注入 RefSchemaRegistry）+
实例校验引擎（结构匹配按 body type/schema kind、属性 required/type/值域、
std-domain 注入 handler 契约 + 内置最小子集 string/int/bool、unknown-tag/attr
+ checkNs 语义、check 五族 unique/ref/require/mutex/doc 级 + def-types），
collect-all 经 nop-validate ValidationCollector（点分节点路径）。

上游来源：`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xdef/`（只读探针
逐文件核实；探针时点 worktree `nop-entropy-master` HEAD =
`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）——
根面 `IXDefinition/IXDefNode/IXDefAttribute/IXDefProp/XDefBodyType/SchemaKind/
XDefOverride/XDefTypeDecl/XDefConstants/XDefKeys/XDefCheckScope` +
`impl/{XDefinition,XDefNode,XDefAttribute,XDefProp,XDefCheckRef,
XDefCheckRequire,XDefCheckUnique,XDefCheckMutex,XDefAbstractCheck,XDefTypeDecl,
XDefTypeModel,XDefRefResolver,XDefHelper}`（impl 实为 16 文件，含 `_gen/` 生成
基类与 XDefComment/XDefSubComment/XDefToObjMeta 宿主面）+
`parse/{XDefinitionLoader,XDefinitionParser,XDefTypeDeclParser}` + 自举 schema
`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xdef.xdef`；
校验语义面另探针 `xdsl/XDefConstraintValidator.java`（doc 级 check 族执行器）。
WI1-WI12 先例（moon.work 第 19 member、suberror 错误面、INV/README/mbti 发布
要件）。

## 包布局（`source = "src"`）

- `model`（`entropy-cloud/nop-xdefs/model`）：元模型 structs/枚举（绑定①②③）
  + XDefTypeDecl 前缀语法 text 面 + XDefNode 派生面（schema_kind 分类 =
  上游 isSimple 族投影、get_child unknown-tag 回落、is_only_ref）+
  `local_ref`（上游 XDefHelper.getLocalRef）+ XDefinition 定义表/引用集面。
- `parse`（`entropy-cloud/nop-xdefs/parse`）：`XDefError` suberror
  （PSyntax/PRef/PUnsupported）+ `resolve_keys`（xmlns→schema URL 前缀绑定，
  绑定④）+ `parse_type_decl`（前缀语法五族，绑定⑤）+ `parse_definition`
  （根处理/define 递归收集/doc 级 check 五表/def-type/业务属性子声明，
  XDefinitionParser 面投影）。
- `check`（`entropy-cloud/nop-xdefs/check`）：注入契约三 trait
  （RefSchemaRegistry/RefIndex/StdDomainHandler，INV-X6/7/8）+ 内置最小
  std-domain 子集（string/int/bool）+ `compile`（引用解析排程 →
  CompiledXDef 就绪态）+ `validate_instance`（结构/属性/值域/unknown 策略/
  check 五族走查，collect-all 经 `@validate.ValidationCollector`，点分路径）。 WI3 增量三面：
  `xschema.mbt`（xmeta ISchema 族实例校验投影 `validate_xschema`——union
  subtype 判别 + `"*"` unknown-item 回落、obj mandatory 空 + 默认值补位、
  list/map 基数、std-domain 类型转换 + 注入字典约束、自定义 validator 注入
  契约、`xschema_from_definition` 桥接投影）、`schema_vfs.mbt`（x:schema
  元模型解析——`VfsSchemaRegistry` 经 nop-vfs LayeredVfs base 层挂内置元模型
  闭包实现 load_schema 槽位 + `CaseWorkspace` 独立 case 层 +
  `resolve_instance_schema` 链，BASE-NOT-SHADOWED：base 解析仅查 base 层、
  case 资源结构上不可遮蔽）、`validate_channel.mbt`（validate 通道外部契约
  ——`ValidateResult{exit_code, files, summary}` 信封 + `[OK]/[FAIL]` 逐
  文件形 + 两类拒绝形（FormatError/UnknownBase）+ `unknown-model-file-type`
  显式拒绝冻结 + 多文件混合投影）。 WI4 增量一面（`delta` 包，`entropy-cloud/nop-xdefs/delta`）：
  `x:extends` 继承与 Delta 合并语义契约——`merge`（上游 DeltaMerger.java:45-101
  八分支投影：defNode 无子节点 → 子节点隐式 MERGE_REPLACE :47-52、final 拒覆盖
  :53-57 + for_prototype 豁免、REMOVE→x:abstract 置位、合并后 `x:override`
  写回归并算子）+ `merged_override`（OverrideHelper.s_mapping 全表，结果 None →
  ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE 面）+ `resolve_extends`
  （XDslExtender.java:202-247/272-283/303-310/411-436/475-483：csv `x:extends`、
  `none` 忽略 defaultExtends、`super` → `super:{currentPath}`、同目录相对
  绝对化（`_` 前缀相对 base）、子节点 extends 先处理、gen-extends 处理后
  删除、post-extends 确定性末相）+ `delta_layer_path`/`resolve_delta_first_hit`
  （`_delta/{layerId}/{原路径}` = ResourceHelper.buildDeltaPath:348 形 +
  DeltaResourceStore:139-146 逐层 first-hit 声明面）+ `DeltaVfsLoader`
  （WI2 ✓ LayeredVfs 挂载面接入——mounted-not-rebuilt，base/delta 层租户段
  前缀化挂载便捷门面 + ERR_XDSL_NOT_FIND_SUPER_NODE loud 拒绝）+
  `json_resolve_extends`/`json_clean_delta`（DeltaJsonLoader.java:38-90 +
  JsonExtender.java:64-110：静态链 merge、相对→绝对、处理后 `x:override=replace`
  标记、cleanDelta 去键）。失败形态裁决（Closed Adjudication ③）登记于
  `src/delta/README.mbt.md` 分歧表：漏 `x:extends="super"` = 上游静默整文件
  替换 → MoonBit 同接受 + 冻结契约测试（响亮化 = 登记面，不做运行时 loud
  拒绝）；缺失 base = loud ERR_XDSL_NOT_FIND_SUPER_NODE 族对齐。

WI5 增量两面（xmeta 模型侧契约——上游无 `XMetaLoader`/`XMetaModel` 类名，
xmeta 走通用 xdsl-loader 注册装载，实名锚 `RegisterModelDiscovery.java:166`
+ `XLangCoreInitializer.java:76` + `app.registry.xml:225` +
`xmeta.xdef` 根 `<meta>` 形 + `obj-schema.xdef` L61-71/L97-100 graphql:*
声明族 + `schema.xdef:30` dict 声明 + `_NopFileRecord.xmeta` 实例形）：
`check` 包 `xmeta_entry.mbt`（`.xmeta` 文件类型校验入口绑定——`XMETA_FILE_TYPE`/
`XMETA_SCHEMA_PATH` 注册形常量 + `xmeta_schema_compiled`（挂载 xmeta.xdef →
WI3 compile 引用排程）+ `validate_xmeta_document`（根 `<meta>` 形判别 +
WI3 `validate_instance` 全走查，wire-only 零重建））+ 新 `xmeta` 包
（`entropy-cloud/nop-xdefs/xmeta`）：`xmeta.mbt`（validate 通道——WI4
`resolve_extends_vfs` 继承链（`_` 前缀同目录相对 base + loud
ERR_XDSL_NOT_FIND_SUPER_NODE）挂载于 LayeredVfs 形 DeltaVfsLoader + 信封
`{exitCode, files:[{file,status}], summary}` 复用 WI3 `validate_channel` 面 +
框架面剥离（`x:*`/`xmlns*` 属性与 `x:gen-extends`/`x:post-extends`/
`meta-gen:*` gen 相位载体元素不入模型走查——README 降级表行））+
`meta_decl.mbt`（graphql:* 元数据属性与字典引用的模型侧声明投影面——
`graphql_decl_face`（obj-schema.xdef L97-100 prop 面 graphql:* attr 族
parse-and-carry）+ `dict_decl_face`（schema.xdef:30 `dict="string"` 声明面）+
`carry_graphql_props`/`carry_dict_ref` 实例携带；投影-only，实体映射/
GraphQL schema 生成 = 后续 WI 零触碰）。

WI7 增量一面（`check` 包白盒命名组 `model-tool-compat`——
`model_tool_compat_wbtest.mbt`，additive 零新 pub 面；owner doc
`docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md` §9 四态裁决表 +
偏差 D-1/D-2 doc-scoped）：模型工具外部通道契约向量四族——`compat-validate`
(语料钉定实名样本逐文件 validate 信封形：orm/xlib/mixed 多文件)、
`compat-reject`（`unknown-model-file-type` orm.xml/xbiz 逐码 + malformed 同码
类型分派先于解析 + registered-type 格式错无码 + 混合逐文件形）、
`compat-diff`（orm diff 契约 face 经 wbtest-scoped import 复用
`nop-orm-model/ddl` diff_models/apply_diff——closed 八操作形 + rename 响亮
EUnsupportedOp + 档序/方言文本形，`[S]` 派生锚如实声明：kernel-cli 零 diff
子命令，上游 diff = Java 内部工具通道，D-2）、`compat-gen-face`（gen
`-t/-i/-o/-P/-F` 参数词汇 + usage 形 + 未注册模型确定性 fail 逐码
`nop.cli.unregistered-code-gen-model-type`/`nop.err.xlang.exec.scope-var-is-undefined`
（varName=codeGenModel）冻结常量）。语料钉定：inventory
`nop-builtin-models.json` pin `8d1d72ab` 四实名样本 verbatim 嵌入 + sha
对账（orm `nop/wf/orm/app.orm.xml`、xdef `nop/ai/schema/coder/resource.xdef`、
xmeta `NopDatavChatSession.xmeta`、xlib `dingflow-tran.xlib`）；kernel-cli
oracle 锚 = jar 实跑（命令 + exit code + errorCode params，计划 Execution 与
`docs/logs/2026/12-30-nop-model-compat.md` 在案）。**ISS-0054 channel-gap
重申**：kernel-cli orm/xbiz `[OK]` validate/gen 通道 = 第 2 批准点未批，冻结
不宣称；偏差编号沿 owner doc §9 D-1/D-2（doc-scoped，不与其他文档 D 序号连续）。

依赖方向：`parse` → `model`；`check` → `model` + `parse` +
`nop-serialization`（XNode）+ `nop-validate`（collect-all 面）；`delta` →
`model` + `parse` + `nop-serialization`（XNode）+ `nop-core`（Value，JSON 面）
+ `nop-vfs`（LayeredVfs 挂载接入）；moon.mod 声明
nop-core（Value 面承载类型声明默认值）+ nop-serialization + nop-validate。
`xmeta` → `model` + `parse` + `check`（校验入口/通道信封复用）+ `delta`
（WI4 继承链/DeltaVfsLoader wire 复用）+ `nop-serialization`（XNode）+
`nop-vfs`（LayeredVfs）+ `nop-validate`（collect-all 面）。
四后端可用。

## 保真/降级表（上游 xdef 面逐项 owner 归属）

| 面 | 上游机制 | 本 module 归属 | 判定 |
| --- | --- | --- | --- |
| BodyType | `XDefBodyType.java`（list/union/map 三值 + fromText） | `model` 全保真（节点无 body-type 以 Option 缺省 = 上游可空实态） | ✅ 本期落地面 |
| SchemaKind | `SchemaKind.java`（SIMPLE/LIST/MAP/OBJ/UNION 独立枚举） | `model` 全保真 + `XDefNode::schema_kind` 分类投影（isSimple 族语义） | ✅ 本期落地面 |
| Override | `XDefOverride.java`（全 8 值 + getText/fromText） | `model` 全保真（绑定②不裁剪） | ✅ 本期落地面 |
| XDefinition 字段 | `IXDefinition`/`_XDefinition`（xdslSchema/…/doc 级约束表） | `model` 核心字段全保真（绑定③，无 targetXdslType/schemaKind 字段；doc 级宿主标量见下方降级行） | ✅ 本期落地面 |
| 类型声明前缀语法 | `XDefTypeDeclParser.parseFromText` + `XDefConstants` 前缀 | `parse` 全保真（~/!/&/# 任序、[domain]、:options、=@attr:、=default） | ✅ 本期落地面 |
| 默认值简单 JSON 面 | `JsonTool.parseSimpleJsonValue`（严格 JSON） | `parse` null/bool/整数/小数全落；**偏差**：裸词默认值宽化为 VStr（上游严格 JSON 面失败，README 声明的本地裁决）；小数承载 VDec（上游 Double → 十进值面投影） | ✅ 落地 + labeled 偏差 |
| 元模型命名空间 | `XDefKeys.of(node)`（getXmlnsForUrl） | `parse` `resolve_keys`（xmlns:value == schema_url 注入判别；无绑定 fail-loud PSyntax） | ✅ 本期落地面（绑定④，无 `xdef:` 字面） |
| 文档解析 | `XDefinitionParser`（parseNode/parseChildren/parseDefinitions/parseConstraintChecks） | `parse` `parse_definition` + 递归 define 收集 + doc 级五表/def-type + 重复子声明 PSyntax（ERR_XDEF_DUPLICATE_CHILD 面） | ✅ 本期落地面 |
| doc 级 check 执行 | `XDefConstraintValidator`（unique 桶/require 条件/mutex/atLeastOne） | `check` `run_doc_checks`（scope document/siblings 分桶、prop→unique-attr→父 key-attr 解析链、空 key 跳过语义全保真） | ✅ 本期落地面 |
| check-ref 执行 | 上游 P1 规划 fail-loud（ERR_XDEF_CHECK_NOT_IMPLEMENTED） | `check` 注入 `RefIndex.lookup` 解析面（超出上游 P1 fail-loud 的注入化落地） | ✅ 本期落地面（注入契约） |
| xdef-ref 引用解析排程 | `XDefRefResolver.resolve`（namedNodes/loadRefNode/mergeNode） | `check` `compile`：本地 define 查找（PRef fail-loud = ERR_XDEF_UNKNOWN_DEFINITION_REF 面）+ 外部路径注入 `RefSchemaRegistry` 装载 + allRefSchemas 累积；**merge 合并体不落**（见下） | ✅ 排程落地 / ⬇ merge 降级 |
| ref merge/extends 继承合并 | `XDefRefResolver.mergeDefNode`/`XDefMergeLoader` | **不落**——delta/X-def merge 算法 = 后续 WI（Non-Goals），compile 仅做解析排程不合并 | ⬇ Deferred（计划裁决行） |
| std-domain 处理器本体 | `IStdDomainHandler` 注册表族（date/enum/xpl 等全域） | 注入 `StdDomainHandler` 契约 + 内置最小子集 string/int/bool；未注册 handler → 上游 handler==null → ANY 放行语义 | ✅ 契约 + 最小子集（计划口径） |
| unknown-tag/attr + checkNs | `IXDefNode.isAllowUnknown*` + `IXDefinition.getXdefCheckNs`（checkNs 内不豁免） | `check` walk 策略面全保真（check-ns 前缀属性/标签必须显式声明，unknown 面不豁免） | ✅ 本期落地面 |
| 文档级选择器 | `XPathHelper.parseXSelector`（完整 XPath） | 最小子集：'/' 分段子标签路径（首段=根 tag 命中根自身）；完整 XPath = 宿主降级 | ⬇ 子集降级（声明） |
| require condition 表达式 | `compileSimpleExpr` + IEvalAction（XLang 表达式） | 条件文本保留 + 注入 `(String) -> Bool` 求值器契约；表达式编译本体 = 宿主降级 | ⬇ 宿主降级（注入契约） |
| XDefTypeModel def-types | `_XDefTypeModel`（min/max/items/length/pattern/dict） | `check` `check_def_type`：数值/长度/条目（csv 计数投影）+ pattern ^前缀/字面包含子集投影；完整 regex/dict = 宿主降级 | ✅ 骨架落地 / ⬇ regex 降级 |
| 自举 schema xdef.xdef | `<xdef-meta:unknown-tag>` 重映射命名空间自举 | `parse` 天然支持（前缀绑定注入）；parse 测试含自描述 fixture | ✅ 本期落地面（绑定④） |
| xmeta/XDefToObjMeta 实体映射 | `impl/XDefToObjMeta.java` | **不落**——对接后续 WI（Deferred + 降级表裁决行） | ⬇ Deferred |
| xui/展示面 | —（上游 xui 模块消费面） | **不落**——后续 | ⬇ Deferred |
| XDSL 运行时执行器 | xlang 面（IXDslModel 加载/执行） | **不落**——XDSL face 属 xlang 面（Deferred + 降级表裁决行） | ⬇ Deferred |
| XDefMergeLoader/delta 合并 | `XDefMergeLoader.java` + X-def extends 合并 | **不落**——后续 WI（Non-Goals） | ⬇ Deferred |
| bean-*/prop 代码生成面 | `XDefKeys` BEAN_* 族 + `_gen` 生成基类 | **不落**——宿主 Java 反射/代码生成面（节点元属性 parse 期忽略） | ⬇ 宿主降级 |
| comment/xdefComment 注释面 | `IXDefComment`/`XDefCommentParser` | **不落**——parse-keep-comment 面 = 宿主后续 | ⬇ Deferred |

| xschema 实例侧校验 | `SchemaBasedValidator.java`（union :51-52/:99-114/:213-225、mandatory :162-164、dict :88、collection :141-146） | `check` `validate_xschema` 全投影（错误码常量逐字面 + `"*"` unknown-item 回落 + 默认值补位面）；简单值类型错码 = 本地声明投影（上游 SimpleSchemaValidator 错码走宿主 i18n） | ✅ WI3 落地面 |
| 类型转换 std domain | `ConverterStdDomainHandler.java:10-30`（ITypeConverter/SysConverterRegistry） | `check` 复用 StdDomainRegistry 注入契约（string/int/bool 内置 + 宿主注入），未注册域 ANY 放行 | ✅ 契约 + 最小子集（既有面复用） |
| x:schema 元模型解析 | `AbstractDslParser.java:274-295`（ResourceComponentManager classpath VFS） | `check` `VfsSchemaRegistry`（nop-vfs LayeredVfs base 层注入闭包 + load_schema 槽位）+ `CaseWorkspace` 独立 case 层 + `resolve_instance_schema`；真实 classpath 扫描/jar 装载 = 宿主 | ✅ 本期落地面（base 不遮蔽结构保证） |
| validate 通道外部契约 | `KernelCliValidateCommand.java:42/45/58/61` + `CoreErrors.java:382` + i18n en:246/zh-CN:340 | `check` `validate_channel` 信封投影（exitCode/逐文件 status/summary 两形态逐字面）+ `unknown-model-file-type` 拒绝码钉定；i18n 文本渲染 = 宿主 | ✅ WI3 落地面 |
| xwf 成功加载通道 | xdsl.md §a channel-gap（kernel-cli 未注册 xwf 模型类型） | 冻结仅 `unknown-model-file-type` 拒绝形（负例测试），success-load 不宣称 | ⚠️ channel-gap 冻结（计划裁决⑦） |
| xmeta loader/模型类 | 无独立类——通用 xdsl-loader 注册（`RegisterModelDiscovery.java:166`/`XLangCoreInitializer.java:76`/`app.registry.xml:225`）+ 模型类 `ObjMetaImpl`（xmeta.xdef `xdef:name`） | `check` `xmeta_entry.mbt` 注册形常量 + `xmeta_schema_compiled`/`validate_xmeta_document`（WI3 compile/validate_instance wire 复用） | ✅ WI5 落地面 |
| xmeta 继承/Delta | 同 xdef 面（XDslExtender/DeltaMerger + `_` 前缀同目录相对 base） | `xmeta` 包通道直调 WI4 `delta.resolve_extends_vfs`（LayeredVfs 形 DeltaVfsLoader），零重建 | ✅ WI5 wire-only |
| xdsl 框架面剥离 | loader 级消费 `x:schema`/`x:extends` 等键；xmlns 非 XNode 模型属性；meta-gen 元素经 gen-extends cp 求值（xpl）消费 | `xmeta` 通道 `strip_xdsl_face`：`x:*`/`xmlns*` 属性剥除 + `x:gen-extends`/`x:post-extends`/`meta-gen:*` 载体元素剔除（cp 求值 = 宿主排除，WI4 降级表行） | ⚠️ 模型边界投影（宿主 xpl 求值降级） |
| graphql:* 元数据声明族 | `obj-schema.xdef` L61-71/L97-100（`graphql:dictName`/`graphql:dictValueProp`/`graphql:mapper`/`graphql:type` 等） | `xmeta` `graphql_decl_face`（parse-and-carry）+ `carry_graphql_props` 实例携带；实体映射/GraphQL schema 生成 = 后续 WI | ✅ 声明投影落地 / ⬇ 执行投影 Deferred |
| 字典引用声明 | `schema.xdef:30` `dict="string"` | `xmeta` `dict_decl_face` + `carry_dict_ref`（子 `<schema dict>` 引用）；字典值校验 = WI3 `DictIndex` 注入面 | ✅ 声明投影落地 |
| 模型工具外部通道（validate/gen/diff） | `KernelCliValidateCommand`/`KernelCliGenCommand`/`--help` 子命令族（gen/convert/validate，零 diff 子命令） | `check` wbtest 命名组 `model-tool-compat` 四族契约向量（validate 信封形 / reject 逐码 / diff = `nop-orm-model/ddl` 派生 face `[S]` 锚 D-2 / gen-face 参数词汇 + fail 形冻结常量）；orm/xbiz `[OK]` 通道 = ISS-0054 未批 channel-gap | ✅ WI7 契约向量落地（`[V]/[S]` 等级在案） |

## 教义核查清单（复审用）

- 元模型命名空间前缀全库无 `xdef:` 字面（绑定④）：`grep -rn '"xdef' src/` 仅
  SCHEMA_URL 注入值出现。
- BodyType 仅三值、SchemaKind 独立五值、Override 全 8 值（绑定①②）：枚举 +
  from_text 负例测试在案。
- XDefinition 无 targetXdslType/schemaKind 字段（绑定③）：struct 字段面 +
  schema_kind 派生面注释钉定。
- 前缀语法五族（绑定⑤）：`parse_type_decl` 任序前缀/domain/options/default/
  @attr: 测试矩阵 + 负例在案。
- collect-all 经 nop-validate：`validate_instance` 只经
  `@validate.ValidationCollector.add_error` 报错（fail_fast 模式语义随
  collector 注入保留）。

## 验证基线（探针 commit 钉，ISS-0045）

- 上游只读探针：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  （HEAD `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，2026-12-28 探针时点）。
- 本 module 门禁：`moon check --deny-warn` / `--target all` / `moon fmt --check`
  / `moon test --target all` 全绿（测试计数见 plan Execution 回执行）。

## 保真/降级补充

- `XDefinition` 宿主/meta-prop 标量字段（xdefAllowUnknownStdDomain/xdefBase/xdefBeanPackage/xdefModelNameProp/xdefModelVersionProp/xdefParseForHtml/xdefParserClass/xdefTransformerClass/xdefPreParse/xdefPostParse/defaultExtendsNode/defKeys）= 宿主降级，未移植（复审 P2 补行）。

| `XDefinition` doc 级属性 | `_XDefinition.java`（parseForHtml/keepComment/parserClass/base/modelNameProp/modelVersionProp/beanPackage/allowUnknownStdDomain/transformerClass/preParse/postParse/defKeys/defaultExtendsNode） | 未移植（宿主解析/代码生成装配面降级；WI17 审核 F-1 补行） | ⚠️ 宿主降级 |
