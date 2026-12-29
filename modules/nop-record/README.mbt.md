# nop-record

`entropy-cloud/nop-record` 是 nop 平台 MoonBit 移植的记录/表格数据模型 +
record-mapping 字段变换/条件校验纯逻辑 core module（上游范围 = 2 包：
`nop-format/nop-record` 136 main java + `nop-kernel/nop-record-mapping` 24
main java，不含测试）。可移植面为闭裁决圈定的模型/变换/谓词纯面
（`docs/plans/nop-engines-formats/2026-12-28-4300-wi23-nop-record-plan.md`
Closed Adjudication (a)-(e)），其余为宿主面。包划分：`src/model/`（概念面
记录模型 + 序列化端口形状 + peek-match AST + RecordError）、`src/mapping/`
（FieldMapping 变换面 + StdDataType 转换矩阵 + peek-match DSL 解析器/文本
checker + MappingError）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-record/`
与 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-kernel/nop-record-mapping/`
@`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（40 位真值，为上游 HEAD
`c2f1d097` 祖先，本执行 `git merge-base --is-ancestor` 亲验）。逐文件探针钉定
（两锚，关键发现①②的行引用均在内）：

| 探针文件 | 圈定面 |
| --- | --- |
| `nop-record/src/main/java/io/nop/record/model/_gen/`（14 类） | 模型闭面 (a)：`_RecordObjectMeta` / `_RecordFieldMeta` / `_RecordSimpleFieldMeta` 等字段闭集投影为 structs；上游无 `IRecord`/`ITable` 具名接口——概念面投影 |
| `.../model/_gen/_RecordFieldMeta.java` | `_switchOnRule`(:109) 挂接 peek-match；IEvalFunction hooks afterRead(:21)/afterWrite(:31)/beforeRead(:35)/beforeWrite(:45)/repeatCountExpr(:52)/repeatUntil(:80)/switchOnExpr(:94)；switchOnField `key=*` 缺省(:114) |
| `.../serialization/IModelBasedRecordInput.java` / `IModelBasedRecordOutput.java` | 序列化端口形状 (a)：trait 投影（MapRecordInput/MapRecordOutput 测试投影在包测试文件） |
| `.../serialization/ModelBasedTextRecordDeserializer.java` | `convertByStdDataType`(:120-124) StdDataType.convert 落点；`determineObjectTypeByRule`(:136-143) + `TextDataPeekChecker`(:146-169) peek(offset,length) 相等比较 |
| `.../serialization/AbstractModelBasedRecordSerializer.java` | 序列侧 `field.getStdDataType().convert`(:266) 同矩阵 |
| `.../match/PeekMatchRuleParser.java` | 限定谓词 DSL：`GET(offset,length) == value`（tokenize :215-269，仅 `==` 算子；str/hex/ident 值），and/or/not 短路 LogicalExpr.evaluate(:104-124)，`*` wildcard 规则，`cond => resultType` 分发 MatchRule.match(:168+) |
| `.../template/RecordTemplateManager.java` | deps 行坐实 (d)：`XLang.newEvalScope`(:11,59)——本面不移植模板生成（xlang 注入求值器承载表达式执行） |
| `nop-record-mapping/src/main/java/io/nop/record_mapping/model/_gen/_RecordFieldMappingConfig.java` | 字段语义闭面 (b)：`from`(:94) / `name`(:143) / `alias`(:26) / `mapping`(:136) / `computeExpr`(:45) / `valueExpr`(:193) / `IGenericType _type`(:186) / `IValueMapper`(:200) / `when`(:221) / `itemFilterExpr`(:108) / `ISchema`(:172) / ignoreWhenEmpty/flattenFrom/flattenTo/optional/varName/virtual/defaultValue/mandatory |
| `nop-record-mapping/.../impl/ModelBasedRecordMapping.java` | 执行器语义 (b)：mapField0 ordering（mapping ref 分支 / getProcessedFromValue / ignoreWhenEmpty / setTargetValue），mapObjectField/mapMapField/mapCollectionField 子映射遍历=宿主 tool |

**关键发现（闭裁决逐项）**：

- **① 变换执行器不在 nop-record**（(b)）：`ModelBasedRecordMapping` 上游
  实居 `nop-kernel/nop-record-mapping`（impl/），`nop-record` 只有模型 +
  序列化/匹配——模块 README/模块图口径按此投影。
- **② mapping 条件 = @xlang 表达式**（(c)）：`when`/`computeExpr`/
  `valueExpr`/`itemFilterExpr` 上游均为 `io.nop.core.lang.eval.IEvalFunction`
  → MoonBit 以一阶闭包（`EvalFn`/`ValueMapper`）**注入已交付 nop-xlang
  求值器**，不自建映射谓词面；表达式编译/加载 = 宿主。
- **③ nop-record `switchOnRule` peek-match = 自建限定谓词 DSL**（(c)）：
  `GET(offset,length) == value`（str/hex/ident）+ and/or/not（短路）+ 括号 +
  `*` wildcard + `cond => resultType` 首中分发，纯逻辑无 xlang 依赖——
  `PeekMatchRuleParser` 语法逐节点移植，文本 checker = peek(offset,length)
  窗口相等（越界窗口 → 不匹配）。
- **④ 上游模型无 `IRecord`/`ITable` 具名接口**（(a)）：全为 `_gen` meta 类
  概念面——MoonBit 以 structs 投影关键 meta 类闭字段集；端口形状
  IModelBasedRecordInput/Output 以 trait 声明 + 包内测试投影承载（工具链
  readonly-trait 跨包不可实现限制 → checker 端口以一阶谓词闭包投影，
  `TextPeekBuffer::checker`，已登记）。
- **⑤ deps 行实消费但不进 import**（(d)）：上游 `RecordTemplateManager`
  `XLang.newEvalScope` 与 `StdDataType.convert` 坐实 nop-xlang/nop-core
  消费；MoonBit 面表达式执行走注入闭包、转换矩阵手写移植 → 两 module dep
  按 owner 行声明但零包消费（WI11 declared-unconsumed，先例
  WI12-WI18）。

**保真面（2 包）**：Value 值域（empty/truthy 投影）+ 模型闭面
（RecordSimpleFieldMeta/RecordFieldMeta/RecordObjectMeta/RecordTypeMeta
`*` 缺省 switch + EvalHook 注入钩子）+ 端口形状 ×2 + peek-match AST
（eval 短路语义 + match_rule 首中/缺省/None）+ RecordError 5 变体 +
FieldMapping 闭面（from/name/aliases/mapping ref/when/computeExpr/
valueExpr/itemFilterExpr/valueMapper/data_type/defaultValue/varName/
mandatory/ignoreWhenEmpty/virtual）+ apply_field 八步序（mapField0 +
getProcessedFromValue 子集）+ apply_fields 声明序 fail-fast +
itemFilterExpr 过滤 + prop-path get + StdDataType 转换矩阵
（str→bool/int/long/float/double 解析 + 数值拓宽 + passthrough 闭集
STRING/ANY/null-decl + EConvertFailed 错误路径）+ peek DSL 解析器
（lexer/parser 全文法 + EPeekParse）+ 文本 checker + MappingError 5 变体。

**降级表（宿主/后续）**：

| alias 语义方向 | 上游 alias=源侧读取回退（RecordMappingTool.getFromValue L170-171 逐 alias 读源；目标写入仅 field.getName() L237）——投影 apply_field 第 8 步将 aliases 写入 target（有界投影选择，X2 固化） | **偏差⑧ 登记**（WI23 复审 F-1；候选补源侧回退投影留后续 WI 扩展） |
| 面 | 处置 | 依据 |
| --- | --- | --- |
| XML/XDSL record-mapping.xdef 解析 | 宿主或后续 | 闭裁决 (e)（RecordModelParseHelper 不移植） |
| 二进制编解码 `codec/` ~40 类 | WI24 | 闭裁决 (e) |
| Excel 读写 | WI25 | 闭裁决 (e) |
| io/reader + io/writer IO 适配 | 宿主 | 闭裁决 (e)；文本 checker 以纯字符串缓冲投影 |
| 子映射遍历（mapping/itemMapping → mapObjectField/mapMapField/mapCollectionField + RecordMappingTool） | 宿主编排；本面 `ESubMappingHost` fail-closed | 依赖 resolved-mapping 注册表与工具编排 |
| IPeekMatchConditionChecker trait 形状 | 一阶谓词闭包投影（`checker` fn） | 工具链 readonly trait 跨包不可实现；README 关键发现④ |
| peek hex 值比较域 | 逐码元（ASCII 域）；非 ASCII hex 向量 | 上游 UTF-8 byte[] 比较；文本缓冲纯投影限制 |
| repeatUntil/repeatCountExpr/switchOnExpr 循环编排 | EvalHook 形状保留；循环执行 = 宿主 | 依赖 reader 控制流 |
| RecordTemplateManager 模板生成 | 宿主（xlang 注入求值器已承载表达式面） | 闭裁决 (d) 实消费登记于 deps 行，不移植模板机制 |
| `_gen` 其余 meta 类（_PacketCodecModel/_RecordFileMeta/_RecordPaginationMeta 等） | 未圈定 → 后续 WI | codec/file body 属 WI24/宿主 |

**WI6 增量面（plan 2026-12-29-9100，Closed Adjudication (c) 八条 residue，X1-X8/M1-M7 零重做）**：
itemMapping 应用（resolved 注入 + list/map 元素 mapObject）、itemFilterExpr 应用（注入闭包，求值=dsl WI6）、
flattenFrom/flattenTo FlattenListProcessor 语义（`{prefix}-{index}-{prop}` 线形）、patternField 展开
（glob 投影）、反向映射命名（`_to_` 首现交换）、mapping 级面（before/afterMapping + baseMapping 声明 +
ignoreUnknownFields + fromClass/toClass DTO 载体）、schema 投影降级声明、mapping 级未知字段/往返语义。
MessageBean：上游 pin 无通用面 → `not-run(missing-capability)` 登记，不实现。证据 = mapping_wbtest
X9-X16（8 新块）。增量降级行：

| 面 | 处置 | 依据 |
| --- | --- | --- |
| patternField `to` 表达式模板（capture vars） | 字面目标名投影（None=保留源名） | evaluateToExpression = xlang 注入求值（dsl WI6 载体）；本面按声明面投影 |
| fromPattern 匹配器 | 点段 `*` glob 子集 | ICompiledPathMatcher ant 风格全谱 = 宿主 |
| itemMapping 元素值域 | map-backed（VMap 行；标量 EFieldNotCollectionType） | 上游 bean 元素经 makeTargetObject 构造 = 宿主构造面 |
| schema 字段面 | `schema : String?` 声明引用，不执行 | ISchema(:172) 执行 = 宿主 / nop-validate schema 层（裁决 (c)7） |
| 通用 MessageBean 交换面 | `not-run(missing-capability)` | pin 处仅具体 bean（RuleLog/Mqtt）；裁决 (a) 禁虚构 |
| mapping 级未知字段宿主执行点 | 投影为 `RecordMapping::check_unknown_fields` | 上游执行点在 markdown/json 宿主 |
