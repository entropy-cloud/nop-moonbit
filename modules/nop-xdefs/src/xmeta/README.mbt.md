# xmeta

xmeta 模型侧契约包（WI5 增量——上游实名锚：xmeta 无独立 loader/model 类名，
走通用 xdsl-loader 注册装载：`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/
initialize/RegisterModelDiscovery.java:166` + `XLangCoreInitializer.java:76`，
注册形 `<xdsl-loader fileType="xmeta" schemaPath="/nop/schema/xmeta.xdef"/>`
（`nop-runner/nop-cli-core/_dump/nop-app/nop/main/registry/app.registry.xml:225`）；
校验形 = `nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xmeta.xdef`
根 `<meta>` 节点（`xdef:ref="schema/obj-schema.xdef"`）；继承/Delta 实例形 =
`nop-file/nop-file-meta/.../NopFileRecord/_NopFileRecord.xmeta`（`x:gen-extends`/
`x:post-extends` meta-gen 链）——探针 HEAD
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，
ISS-0045 钉）。

- `xmeta.mbt`：validate 通道（KernelCliValidateCommand.java:38-65 xmeta 面）——
  复用 WI3 `validate_channel` 信封 `{exitCode, files:[{file,status}], summary}`
  （注册词 = `xmeta`，未注册类型先拒）；逐文件：读 case 语料（挂载于独立
  LayeredVfs 的 `DeltaVfsLoader` 门面）→ 解析 XNode → WI4 `resolve_extends_vfs`
  继承链 wire 复用（`_` 前缀同目录相对 base + loud ERR_XDSL_NOT_FIND_SUPER_NODE
  + gen/post-extends 相位）→ 框架面剥离 → WI3 `validate_xmeta_document` 对
  挂载 xmeta.xdef 契约走查 → 信封收集。`rejections` 旁路数组承载 loud 错误
  消息面（信封逐文件仅 [OK]/[FAIL] 词形，上游错误详情走日志不入 expected——
  xdef.md §b 口径）。
- `meta_decl.mbt`：graphql:* 元数据属性与字典引用的模型侧声明投影面
  （投影-only，实体映射/GraphQL schema 生成 = 后续 WI 零触碰）——
  `graphql_decl_face`（obj-schema.xdef L61-71 注释族 + L97-100 属性族
  parse-and-carry：`graphql:mapper`/`graphql:datePattern`/`graphql:type`/
  `graphql:jsonComponentProp`/`graphql:dictName`/`graphql:dictValueProp`）+
  `dict_decl_face`（`schema/schema.xdef:30` 属性 `dict="string"`）+
  `carry_graphql_props`/`carry_dict_ref` 实例 prop 携带。

## 模型边界投影（降级表登记）

| 面 | 上游机制 | 本包行为 | 判定 |
| --- | --- | --- | --- |
| xdsl 框架键 | `x:schema`/`x:extends` 等由 loader 消费，不入模型 | `strip_xdsl_face` 校验前剥除 `x:*`/`xmlns*` 属性（`x:extends` 已由 WI4 链解析剥除） | ✅ 同构（loader 级投影） |
| gen 相位载体 | `meta-gen:*` 元素经 `x:gen-extends` xpl cp 求值消费，不入最终模型 | `strip_xdsl_face` 递归剔除 `x:gen-extends`/`x:post-extends`/`meta-gen:*` 元素（cp 求值 = 宿主排除，WI4 降级表行） | ⚠️ 模型边界投影（宿主 xpl 求值降级） |
| graphql:/dict 前缀判别 | xmlns 绑定命名空间 | 字面 `graphql:`/`dict` 前缀直取（delta 包 `x:` 字面先例同族） | ⚠️ 字面前缀投影 |
| 实体映射/GraphQL 生成 | `XDefToObjMeta`/GraphQL schema 生成 | **不落**——后续 WI（Deferred） | ⬇ Deferred |
