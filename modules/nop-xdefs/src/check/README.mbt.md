// check

实例校验引擎包：编译（引用解析排程）+ 走查（结构/属性/值域/check 五族）+
collect-all（上游 `XDefConstraintValidator.java` + `XDefRefResolver.java`
面投影；探针 HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。

- 注入契约三 trait（INV-X6/7/8，`pub(open)`）：
  - `RefSchemaRegistry.load_schema`：外部 xdef-ref 路径装载（上游
    SchemaLoader.loadXDefinition 面，宿主 VFS 降级注入）。
  - `RefIndex.lookup`：check-ref 实例校验目标索引（上游 check-ref P1
    规划 fail-loud 面的注入化落地）。
  - `StdDomainHandler`：std-domain 值域判定契约（上游 IStdDomainHandler；
    domain + check(value, options)）。
- 内置 std-domain 最小子集：`StringDomain`（恒真类型面）/`IntDomain`
  （整数字面）/`BoolDomain`（true/false）——date/enum 等全域 = 宿主注入
  （module README 降级表行）；未注册 handler → 上游 handler==null → ANY
  放行语义。
- `compile`（上游 XDefRefResolver.resolve 排程投影）：全树 ref 声明解析——
  含 '/' → 外部路径经注入 registry 装载（失败 PRef 归一）；否则本地 define
  名查找（未命中 → PRef = ERR_XDEF_UNKNOWN_DEFINITION_REF 面）；外部路径
  累积 allRefSchemas（is_ref_to 面）。**不落 merge 合并体**（XDefMergeLoader/
  delta = 后续 WI，Deferred）。产物 `CompiledXDef` 就绪态。
- `validate_instance`（collect-all 经 `@validate.ValidationCollector`，点分
  节点路径；fail_fast 语义随 collector 注入保留）：
  - 结构：根标签匹配（未知根 "*" 承载）、body-type 三面（union 至一子、
    map 子标签唯一、list 自由）、mandatory 子/属性缺失、value_decl 叶子值域。
  - 属性：声明 attr 值域走查；未声明 → checkNs 前缀必须显式声明（上游
    checkNs 语义：unknown-attr 不豁免）→ 否则 unknown-attr 面 / unknown-tag
    面（allow 时回落 unknown 声明走查）。
  - 子声明级 unique-attr（同标签兄弟桶，空 key 跳过 = 上游既有行为）。
  - doc 级五族：check-unique（scope document 单桶 / siblings 按父路径分桶；
    prop → 选中 def unique-attr → 父 def key-attr 同名属性解析链 = 上游
    resolveUniqueProp）、check-mutex（同现 >1 / atLeastOne 全缺；presence =
    属性文本非空实态）、check-require（condition 注入求值器、required/
    forbidden props）、check-ref（注入 RefIndex）、def-type（min/max/
    minLength/maxLength/minItems/maxItems csv 计数投影/pattern ^前缀+包含
    子集投影；完整 regex/dict = 宿主降级）。
  - 最小选择器：'/' 分段子标签路径，首段 = 根 tag 命中根自身（上游选择器
    含根 tag 面）；完整 XPath = 宿主降级。
