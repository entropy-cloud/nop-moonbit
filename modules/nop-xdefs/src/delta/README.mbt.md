# delta

`x:extends` 继承与 Delta 合并语义契约包（WI4 增量——上游探针：nop-kernel/
nop-xlang `delta/{DeltaMerger,OverrideHelper}.java` + `xdsl/XDslExtender.java` +
`xdsl/XDslExtendPhase.java` + nop-core `lang/json/delta/{DeltaJsonLoader,
JsonExtender}.java` + `resource/{store/DeltaResourceStore,ResourceHelper}.java`；
探针时点 worktree `nop-entropy-master` HEAD =
`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）。上游无 `XdlLoader`
类名——继承/合并面锚上述实名文件。

- 合并算子族：`merge`（DeltaMerger.java:45-101 投影）——XDefOverride 八分支
  REPLACE/REMOVE/PREPEND/APPEND/MERGE/MERGE_SUPER/MERGE_REPLACE/BOUNDED_MERGE；
  defNode 无子节点 → 子节点隐式 MERGE_REPLACE（:47-52）；final 基点拒覆盖
  （:53-57，`for_prototype` 豁免）；归并算子 `merged_override` =
  OverrideHelper.s_mapping 全表（结果 None → ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE
  面）；`override_attr` 非法文本 → ERR_XDSL_INVALID_OVERRIDE_ATTR 面；合并后
  `x:override` 写回归并算子；REMOVE 分支 x:abstract 置位。
- 继承链：`resolve_extends`（XDslExtender.java:202-247/272-283/303-310/411-436/
  475-483 投影）——csv `x:extends`；`none` 忽略 defaultExtends；`super` →
  `super:{currentPath}`（空 currentPath → ERR_XDSL_SUPER_EXTENDS_NO_CURRENT_PATH）；
  相对路径同目录绝对化（`_` 前缀同目录相对 base 承载）；子节点 `x:extends`
  先处理（extendsSub）；`x:gen-extends` 处理后删除；`x:post-extends` 确定性
  末相；结果剥离 `x:extends`。
- Delta 路径对应：`delta_layer_path`（`_delta/{layerId}/{原路径}` =
  ResourceHelper.buildDeltaPath:348 形）+ `resolve_delta_first_hit`（逐层序
  first-hit，DeltaResourceStore.java:139-146 声明面）；实际层级挂载解析 = WI2 ✓
  已交付 nop-vfs LayeredVfs/DeltaResourceStore（mounted-not-rebuilt，本包只接
  `DeltaVfsLoader` 装载门面不重建）。
- JSON 差量面：`json_resolve_extends`（DeltaJsonLoader.java:38-90 +
  JsonExtender.java:64-110 投影）——csv `x:extends` 静态 base 链逐层 merge、
  相对→绝对、处理后标记 `x:override = replace`（:88-89）、`json_clean_delta`
  去键（cleanDelta 面）。
- 错误面：错误码以 `XDefError::PSyntax` 消息前缀承载（上游 XLangErrors 码字面
  保留：ERR_XDSL_NOT_FIND_SUPER_NODE / ERR_XDSL_SUPER_EXTENDS_NO_CURRENT_PATH /
  ERR_XDSL_FINAL_NODE_NOT_ALLOW_OVERRIDE / ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE /
  ERR_XDSL_INVALID_OVERRIDE_ATTR）；错误定位/param 结构 = 宿主渲染降级。

## 失败形态分歧表（Closed Adjudication ③ 逐分支登记——响亮化落在登记面）

| 分支 | 上游行为 | 本包行为 | 判定 |
| --- | --- | --- | --- |
| delta 文件带 `x:extends="super"` | 差量合并，接受 | 同：链式 merge 接受 | ✅ 对齐 |
| delta 文件漏 `x:extends="super"` | **静默整文件替换、无错误、validate 通过**（Nop 无 loud 错误码） | **同样接受**（结果 = delta 全文件，base 内容静默丢失；冻结契约测试
  `failure-forms — 漏 super 静默整文件替换` 钉定） | ⚠️ 单向 oracle 对齐 + 登记响亮化（**不做运行时 loud 拒绝、不伪装成校验错误**——响亮化仅本表 + 冻结测试） |
| `x:extends` 指向不存在 base | loud `ERR_XDSL_NOT_FIND_SUPER_NODE` 族拒绝 | loud `PSyntax("ERR_XDSL_NOT_FIND_SUPER_NODE: <path>")` | ✅ 对齐（错误码化） |
| `x:extends="super"` 无 currentPath | `ERR_XDSL_SUPER_EXTENDS_NO_CURRENT_PATH` | 同码 loud | ✅ 对齐 |

## 保真/降级表（上游 delta/extends 面逐项）

| 面 | 上游机制 | 本包归属 | 判定 |
| --- | --- | --- | --- |
| Override 八算子 | `DeltaMerger.java:45-101` switch | `merge` 八分支全保真（XDefOverride 复用 model 绑定②） | ✅ 全保真 |
| 归并表 | `OverrideHelper.s_mapping` | `merged_override` 全表（含「存在问题」注释行逐行保留） | ✅ 全保真 |
| 子节点隐式 replace | DeltaMerger.java:47-52 | `def_has_child=false` → 默认 MERGE_REPLACE | ✅ 全保真 |
| final 拒覆盖 | DeltaMerger.java:53-57 | `x:final` guard + `for_prototype` 豁免 | ✅ 全保真 |
| uniqueAttr 保留（REMOVE） | ChildNodeMap 内部面 | 清属性面（unique-key 保留降级） | ⚠️ labeled 降级 |
| xpl 归一化（PREPEND/APPEND） | isXpl + normalizeXpl | 不投影（xpl 脚本面宿主） | ⚠️ labeled 降级 |
| mergeAttrs tagName 采纳 | mergeAttrs | delta 标签不同则采纳 | ✅ 全保真 |
| PROTOTYPE_OVERRIDE 独立键 | keys.getSuper(forPrototype) | 单一 `x:override` 键（prototype 独立键降级） | ⚠️ labeled 降级 |
| super:{currentPath} | XDslExtender.java:272-283 | `super` → `super:{currentPath}`，loader 剥离前缀装载 | ✅ 全保真 |
| gen-extends 删除 | :303-310/:411-436 | `x:gen-extends` 处理后删除；cp 表达式求值 = 宿主排除，子元素 inline 源承接 | ⚠️ labeled 降级 |
| post-extends 末相 | :475-483 | 确定性末相 + 处理后删除；cp 求值同上 | ⚠️ labeled 降级 |
| defNode defaultOverride | IXDefNode.getXdefDefaultOverride | `def_default_override~` 注入槽位（可空实态） | ✅ 全保真 |
| 子节点 defNode 派生 | childDef 按标签下发 | 子层级默认 MERGE（defNode==null 实态） | ⚠️ labeled 降级 |
| Delta 路径对应 | DeltaResourceStore + ResourceHelper:348 | `delta_layer_path`/`resolve_delta_first_hit` 声明面 + WI2 LayeredVfs 挂载接入 | ✅ 声明面 + WI2 复用 |
| JSON 差量面 | DeltaJsonLoader + JsonExtender | `json_resolve_extends`/`json_clean_delta`（replace 标记 + 去键） | ✅ 投影 |
| i18n 键归一/feature switch | DeltaJsonLoader options | 不投影（宿主） | ⚠️ labeled 降级 |

依赖方向：`delta` → `model`（XDefOverride 八值）+ `parse`（XDefError）+
`nop-serialization`（XNode）+ `nop-core`（Value，JSON 面）+ `nop-vfs`
（LayeredVfs 挂载接入）。四后端可用。
