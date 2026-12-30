# 模型驱动、元模型与代码生成

> 何时读我：要理解 Nop 的“先模型、再生成、最后保留层代码”开发方式，或把 ORM 模型/元模型/代码生成链移植到 MoonBit 时。
> 证据：`~/app/nop-entropy/docs-for-ai/02-core-guides/{model-first-development,orm-model-design,delta-customization,xdef-and-xdsl}.md`、`nop-kernel/nop-codegen`、`nop-kernel/nop-xdefs`。`[S]` 官方文档/源码。

## 1. 主链路

```
model/*.orm.xml          ← 唯一真相源（手写）
   │  codegen（postcompile/gen-orm.xgen，模板在 /nop/templates/orm）
   ▼
_*.orm.xml（聚合） → app.orm.xml（Delta） → 生成物：
   entity / dao / xbiz / xmeta / service / web / page
   （下划线文件与 _gen/ 目录永不手改）
   │  Delta 定制（_vfs/_delta/<dir>/...，x:extends="super"）
   ▼
运行时合并（delta merge）→ 最终模型
```

平台规则 `[S]`：

- `orm.xml` 是代码生成的唯一源头；不要先写 Java 再补模型。
- 所有 `_` 开头的文件（`_*.xml`、`_*.java`、`_*.xmeta`、`_app.orm.xml`）和 `_gen/` 都是生成物，**禁止手改**；要改只能改源模型、Delta、保留层文件或模板，然后重新生成。
- 两条 codegen 路径：首次骨架 `nop-cli gen -t=/nop/templates/orm model/app.orm.xml -o=.`（一次性）；日常迭代 `./mvnw install` 自动跑 `postcompile/gen-orm.xgen`。
- 也可 `nop-cli convert` 在 Excel 与 orm.xml 之间转换；调试生成模板跑 `XxxCodeGen.main()`。

## 2. ORM 模型的两个类型维度

`orm-model-design.md` 的核心规则 `[S]`：

| 属性 | 含义 | 决定 |
| --- | --- | --- |
| `stdSqlType` | 数据库物理类型 | DDL、JDBC 读写、列类型 |
| `stdDataType` | Java 逻辑类型 | Entity 属性、GraphQL、API 类型 |

- `stdSqlType` 必填；`stdDataType` 可选，缺省由映射表推导（BOOLEAN→boolean、INTEGER→int、BIGINT→long、DECIMAL→BigDecimal、VARCHAR→String、DATETIME→LocalDateTime…）。
- 二者独立配置、框架自动转换（例如 VARCHAR 存、Java 用 int）。
- 强制规则：BIGINT 主键/外键必须显式 `stdDataType="string"`（JS long 精度）。

对 MoonBit 移植的含义：**这是“存储类型 ↔ 逻辑类型”的双向映射表**，可以完整移植为一个 MoonBit 模块（`enum SqlType`、`enum DataType`、`fn default_data_type(SqlType) -> DataType`、`fn convert(...)`），完全不依赖 JVM。

## 3. 元模型：xdef / xmeta

- `xdef` 定义 XML/JSON DSL 的 schema（元素、属性、body 类型、默认值、校验规则）；`xmeta` 是实体的元数据（字段、显示名、字典、权限等）。
- 平台用它们做校验、代码生成、页面生成和 Delta 合并（[delta-merge.md](../01-parsing/delta-merge.md)）。
- 模型文件头部通常有 `x:schema="/nop/schema/orm/orm.xdef"`。

MoonBit 对应：一个最小 schema 模型（`struct XDefNode { tag; attrs; children; body_type; default_override }`）+ 校验函数 + 与 Delta 合并器共用的节点类型。

## 4. Delta 定制

`delta-customization.md` 的默认结论 `[S]`：

1. 覆盖已有模型/beans/xbiz/view 时，优先 `_vfs/_delta/...`。
2. Delta 文件必须对应原始路径。
3. Delta 文件必须 `x:extends="super"`。
4. 只有保留层或源模型才直接改非 Delta 文件。

```xml
<orm x:schema="/nop/schema/orm/orm.xdef"
     xmlns:x="/nop/schema/xdsl.xdef"
     x:extends="super">
    <entities>
        <!-- 增量修改 Model -->
    </entities>
</orm>
```

- 新增字段：扩展实体；基础字段加 `tag="not-gen"`。
- 覆盖属性：`x:override="replace"` / `merge`；删除：`x:override="remove"`。
- **忘了 `x:extends="super"` = 整文件替换而不是差量合并**，平台能力会静默丢失。这是文档里明确警告的最大坑。

MoonBit 移植：Delta 合并算法见 [delta-merge.md](../01-parsing/delta-merge.md)，`x:extends`/`x:override` 只是合并器之上的路径解析与策略选择。

## 5. 移植筛选

| 部分 | 结论 |
| --- | --- |
| orm.xml / xdef / xmeta 模型解析与校验 | ✅ 移植（纯数据 + 树） |
| stdSqlType ↔ stdDataType 映射与转换 | ✅ 移植（纯函数） |
| Delta 差量合并 | ✅ 移植（已有 delta-merge 文档） |
| DDL / SQL 生成 | ✅ 可移植（输出目标是 SQL 文本） |
| 生成 Java entity/dao/xbiz | ⚠️ 只移植“模型 → MoonBit 代码”的生成器骨架，不生成 Java |
| ORM 运行时（JDBC、事务、懒加载） | ❌ 绑定 JVM/数据库驱动；MoonBit 侧只能通过宿主或重写 |
| nop-cli / Maven 触发 | ❌ 用 MoonBit CLI 或脚本替代 |

## 6. MoonBit 设计草图

```moonbit
///|
pub(all) enum SqlType {
  Boolean
  Integer
  BigInt
  Decimal
  Varchar
  Timestamp
}

///|
pub(all) enum DataType {
  Bool
  Int32
  Int64
  Double
  String
  DateTime
}

///|
pub fn default_data_type(sql : SqlType) -> DataType {
  match sql {
    Boolean => Bool
    Integer => Int32
    BigInt => Int64
    Decimal => Double
    Varchar => String
    Timestamp => DateTime
  }
}

///|
pub struct Column {
  name : String
  sql_type : SqlType
  data_type : DataType
  precision : Int32?
}
```

## 6b. 移植落位：codegen 模块面与外部生成物契约

MoonBit 侧承载（`modules/nop-codegen`）：

- `task`：生成编排契约（`OutputTarget` 写出点 / `TemplateLoader` 装载 /
  `GenTask` targetRootPath + content cache + forceOverride / `generate`
  编排）——对齐上游 `XCodeGenerator extends TemplateFileGenerator` 四要素。
- `render`：注入 `TemplateRenderer` 契约 + 内置 `MinimalRenderer` 降级缺省
  （XPL 到来前的模板执行点，换装点在渲染器）。
- `gen`：最小实体骨架生成器示例面（XNode 模型 → nop-xdefs schema 校验 →
  渲染 → 编排写出）。
- `contract`：八家族外部生成物契约向量（实体 `_gen` JavaBean 形、DAO
  Mapper/`_dao.beans.xml` 形、xmeta 形 + `_` delta 伴生、xbiz、API、REST
  crud、DDL 方言 create-sql 形、GraphQL 投影级形）。对账一律 projection-level
  contract face：派生自已交付模型投影面（nop-orm-model/nop-rpc-model/
  nop-biz-model）+ inventory 钉定摘要，`EXPECTED_*` 计数守卫 fail-closed +
  篡改探针；不实时再生 Java 源码级产物。上游 GraphQL schema 无静态模板
  （由 nop-graphql-core 运行时从 xmeta/xbiz 构建），故 GraphQL 家族只钉
  投影派生形（操作分类 + 字段标量映射）。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 手改 `_*.xml` / `_gen/` | 改模型或 Delta 后重新生成 |
| Delta 文件漏 `x:extends="super"` | 必须写，否则整文件替换 |
| 先写 Java/MoonBit 再补模型 | 模型优先 |
| 把 `stdSqlType` 当 `stdDataType` | 两个维度分开 |
| 在 MoonBit 里照搬 JDBC/懒加载 | 只移植模型/生成/SQL 文本 |
| 手写版本化 schema | 用 xdef 模型 |

## 8. 证据

- `~/app/nop-entropy/docs-for-ai/02-core-guides/model-first-development.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/orm-model-design.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/delta-customization.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/xdef-and-xdsl.md`
- `~/app/nop-entropy/nop-kernel/nop-codegen/`、`~/app/nop-entropy/nop-kernel/nop-xdefs/`
- Delta 算法：`../01-parsing/delta-merge.md`

## 9. 模型工具外部通道兼容裁决（validate / gen / diff）

本节是模型工具外部通道兼容面的权威裁决表：kernel-cli 子命令族 `gen`/`convert`/`validate` 的模型侧外部契约（参数、退出码、逐文件诊断形、错误码）在 MoonBit 侧的支持状态。通用 CLI 信封/退出码/record-mappings 往返语义由 `nop-dsl-compat` WI9 已交付（`nop-compat/runner/driver_convert.mbt` 面），本节不重复登记。本节偏差编号自 D-1 起号且 **doc-scoped**（权威源为本节首段；与其它文档的 D 序号不连续，引用须带本 doc 限定）。

探针证据：kernel-cli jar 实跑锚（命令 + exit code + errorCode params）逐条记录于计划 `docs/plans/nop-model-compat/2026-12-31-10400-wi7-model-tool-channel-compat-plan.md` 与 `docs/logs/2026/12-30-nop-model-compat.md`（复现工作区为 gitignored `_tmp` 探针目录，不入库）；MoonBit 侧契约向量钉于 `modules/nop-xdefs/src/check/model_tool_compat_wbtest.mbt` 命名组 `model-tool-compat`（向量清单见本节末）。

| 外部面 | 状态 | 锚 |
| --- | --- | --- |
| validate 位置参数多文件形（`validate <inputFiles>...`，非 `-f`）+ `--help` 面 | 支持 | kernel-cli `validate --help` exit 0 实锚；MoonBit `validate_channel` 逐文件信封 |
| validate 逐文件 `[OK]/[FAIL]` status + `Validation completed: …` summary 两形态 + exit 0/1 | 支持 | kernel-cli mixed 实锚（`[OK]`+`[FAIL]`×2 + `2 of 3 file(s) failed.`）；`validate_summary_all/failed` 逐字面 |
| fileType 两段后缀解析（`a.orm.xml` → `orm.xml`） | 支持 | oracle `StringHelper.fileType` 三点算法；`model_file_type` 逐向量 |
| 未注册模型文件类型拒绝（`orm.xml`/`xbiz`）：exit 1 + `nop.err.core.component.unknown-model-file-type`（params: resourcePath/fileType） | 显式拒绝（逐码） | kernel-cli 实锚逐码对账；类型分派先于解析（malformed 同码） |
| registered-type（xdef/xmeta/xlib）validate 进入装载链；xlib `[OK]` + exit 0 | 支持 | kernel-cli `validate in/wf-ai.xlib` exit 0 实锚；xdef/xmeta 装载链确定性 fail 形逐码（node-duplicate-child / parse-missing-resource）同为显式拒绝 |
| 格式错 XML / 未知缺失 base 拒绝形（`[FAIL]`，无钉定错误码——上游走日志框架） | 显式拒绝（无码） | 上游 `KernelCliValidateCommand` catch 臂统一打印；契约词 `[ERROR]` 预留 |
| 多文件混合 OK+FAIL 逐文件形态 + exit 1 失败计数 summary | 支持 | kernel-cli mixed 实锚；MoonBit 混合信封向量 |
| gen 参数词汇 `-t/-i/-o/-P/-F`（`gen [-FhV] [-i=<input>] [-o=<outputDir>] [-P=KEY=VALUE]... -t=<templates>... <file>`） | 支持 | kernel-cli `gen --help` exit 0 实锚 |
| gen 对未注册模型类型：WARN `nop.cli.unregistered-code-gen-model-type` + 模板执行确定性 fail `nop.err.xlang.exec.scope-var-is-undefined`（varName=codeGenModel） | 显式拒绝（逐码） | kernel-cli 实锚逐码对账 |
| kernel-cli orm/xbiz `[OK]` validate/gen 通道 | channel-gap | ISS-0054 第 2 批准点未批（pom 模型类型注册 = Nop 参考实现代码变更）；唯一 carrier 登记 = 本节 Deferred 行 + runner README note；重开条件 = ISS-0054 第 2 项获批 |
| orm diff kernel-cli 外部通道 | channel-gap | kernel-cli 子命令族仅 gen/convert/validate 三条——零 diff 子命令（`--help` 实锚）；上游 diff 承载于 Java 内部工具通道；MoonBit 侧契约 face 复用 `nop-orm-model` ddl/diff 面（派生锚 `[S]`）；重开条件 = 上游出现 diff 外部通道或 nop-db-schema-compat 载体需要 |
| 模型通道 suite case（`cli:validate`/`dsl:orm`/`dsl:api-model`/`dsl:xbiz`） | Deferred | 冻结 suite v1.1.0 cli surface 仅 2 drivers/177 cases、零模型 validate/gen case；扩容 = parity WI4/WI6 carrier，登记归 model-compat WI13 缺口单 `docs/requirements/nop-model-dsl-surface-gap-requirements.md`（勾选权威只在 roadmap，本行与 runner note 为登记锚） |
| api·xbiz 运行时执行求值通道 | Deferred | 运行时语义归 nop-api-compat / nop-service-runtime-compat 载体，本通道只对齐模型侧加载/校验/投影 |

偏差清单（doc-scoped，自 D-1 起号；权威源 = 本节首段）：

| 编号 | 偏差 | 理由 |
| --- | --- | --- |
| D-1 | MoonBit 侧 registered-type validate 装载链失败形以上游确定性错误码逐码对账（xdef 自举 `node-duplicate-child`、xmeta delta 伴生 `parse-missing-resource`），不复现上游异常栈结构（`NopException[…,params=…]` 文本形态） | 外部可观察契约 = 错误码 + params 语义 + 逐文件 `[FAIL]` 形；异常栈文本渲染 = 宿主日志框架面 |
| D-2 | orm diff 契约 face 交付为 `nop-orm-model` ddl/diff 派生面向量（`[S]` 派生锚如实声明），不承诺 kernel-cli 对账 | kernel-cli 零 diff 子命令（实锚）；上游 diff 无外部 CLI 通道可对账 |

契约向量清单（落 `modules/nop-xdefs/src/check/model_tool_compat_wbtest.mbt` 命名组 `model-tool-compat`；等级 `[V]`=kernel-cli 实跑锚 / `[S]`=官方源码/文档派生 / `[U]`=未对账）：compat-validate（内置语料钉定样本逐文件 validate 信封形）、compat-reject（`unknown-model-file-type` orm.xml/xbiz 逐码 + malformed + 混合多文件）、compat-diff（orm diff 契约 face，`[S]` 锚）、compat-gen-face（gen 参数词汇 + 未注册模型确定性 fail 逐码）。

夹具花名册（WI2 闭包语料钉定，inventory pin `8d1d72ab` sha256 逐字节对账一致，verbatim 嵌入 `model-tool-compat` 向量）：orm `nop/wf/orm/app.orm.xml`（sha `ffa4139c…ef14fead`）、xdef `nop/ai/schema/coder/resource.xdef`（sha `3ee9ea48…b559555e`）、xmeta `nop/datav/model/NopDatavChatSession/NopDatavChatSession.xmeta`（sha `7ce10096…0fbf8653`）、xlib `nop/wf/xlib/dingflow-tran.xlib`（sha `05f20f49…5e3a32`）。§6b（codegen 契约面）与 §8（证据）不重复登记本节事实。
