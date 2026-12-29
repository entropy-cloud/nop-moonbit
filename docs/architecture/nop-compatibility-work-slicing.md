# Nop 兼容工作项切片设计

> 定位：本文定义 `nop-*` 兼容 roadmap 中过大 work item 的切片边界、原始义务归属、依赖与每个切片自己的计划阶段骨架。它只拥有切片边界和计划阶段设计；兼容语义、支持范围判据与验收门槛仍由 [nop-compatibility-scope.md](nop-compatibility-scope.md) §4.2/§4.3/§4.5/§7、各域 owner doc 与 [nop-compat-suite.md](nop-compat-suite.md) 拥有。本文不新增兼容要求或验收声明。

## 1. 设计规则

- 每个 roadmap work item 对应一个计划，计划把工作拆成 2–6 个 phase；roadmap 行只写结果面和指向本文对应切片节的引用，不重复切片细节。
- Work item id 是文件全局身份：切片保留原 id 在一个收窄后的切片上，新切片使用该文件下一个未用编号；不重命名、不复用编号。
- 一个切片只有一个结果面与一组独立 closure criteria。切片之间的 deps 以 roadmap 行内 `deps:` 为准；与里程碑图冲突时按 [nop-roadmap-topology.md](nop-roadmap-topology.md) 以 work item 行的 `deps:` 为准。
- 兼容语义权威仍是 [nop-compatibility-scope.md](nop-compatibility-scope.md) §4.2/§4.3/§4.5/§7、各域 owner doc 和固定版本套件契约。本文不新增兼容声明，也不改变 scope authority。固定 pin inventory 的 `asset-*` 族数为 13（1450 items），不是 14；总数保持 49 families / 11008 items。
- 计划开工时若切片仍缺少足够的设计或裁定细节，计划的第一个 phase 是设计阶段：先把缺失的设计落到 owner doc 或 issue，再实现。需要人类裁决的事项登记 `docs/issues/` 的 issue record，不靠猜测推进。
- 切片计划的 phase 名可以细化，但必须保持切片边界、单个结果面和 2–6 个 phase 的规模。

## 2. 模型切片（nop-model-compat WI6 → WI6, WI14–WI17）

### 2.0 旧 WI6 的原始义务与 49 族矩阵

旧 `nop-model-compat` WI6 覆盖 36 families / 8259 items，即下表中 destination 为 WI6/WI14/WI15/WI16/WI17 的族。固定 pin 重核：49 families / 11008 items；`asset-*` 为 13 families / 1450 items，不是 14。旧 WI6 的全部义务由下面各切片承接：

- 49-family 分类矩阵必须逐族落位、不漏族；未知 family fail-closed。
- 跨 roadmap 引擎模型族按唯一 carrier 对账：rule/xwf/task/stream → `nop-engine-compat` WI1–WI4 的模型加载/求值面；action-auth 134 / data-auth 82 → `nop-service-runtime-compat` WI4 内置权限资源全量对账；dialect 42 / migration 254 → `nop-db-schema-compat` WI1/WI3；sql-lib 37 → `nop-orm-compat` WI7；record-mappings 9 → `nop-dsl-compat` WI8 convert 往返；xjs/xrun 执行语义 → `nop-dsl-compat` WI8；beans/IoC 配置加载 → `nop-service-runtime-compat` WI1。
- mapper 36 / register-model 105 / xdoc 2 / xpt 24 由 WI16 完成支持子集声明与唯一 carrier；amis-page 1054 按 `nop-compatibility-scope.md` §6 前端排除登记 out-of-scope carrier。
- `asset-*` 资源族按资源族批量归类（WI17）。
- 在对应引擎 module 交付后验收全量加载/校验/求值/生成；明确不支持项登记唯一 carrier；未知 family fail-closed。
- 49 行 owner 标签的完整重映射见 §5.2。

下表逐族给出固定 pin 计数与承接切片，无遗漏（合计 49 families / 11008 items）：

| family | items | 承接切片 / carrier |
| --- | ---: | --- |
| action-auth | 134 | `nop-service-runtime-compat` WI4（登记 WI16） |
| amis-page | 1054 | `nop-model-compat` WI16（out-of-scope carrier，scope §6） |
| api | 4 | `nop-model-compat` WI3 |
| asset-css | 4 | `nop-model-compat` WI17 |
| asset-csv | 10 | `nop-model-compat` WI17 |
| asset-graphql | 6 | `nop-model-compat` WI17 |
| asset-html | 12 | `nop-model-compat` WI17 |
| asset-java | 394 | `nop-model-compat` WI17 |
| asset-js | 97 | `nop-model-compat` WI17 |
| asset-md | 74 | `nop-model-compat` WI17 |
| asset-other | 648 | `nop-model-compat` WI17 |
| asset-properties | 2 | `nop-model-compat` WI17 |
| asset-sql | 16 | `nop-model-compat` WI17 |
| asset-ts | 14 | `nop-model-compat` WI17 |
| asset-txt | 28 | `nop-model-compat` WI17 |
| asset-xlsx | 145 | `nop-model-compat` WI17 |
| beans | 529 | `nop-model-compat` WI14（IoC 加载语义 `nop-service-runtime-compat` WI1） |
| data-auth | 82 | `nop-service-runtime-compat` WI4（登记 WI16） |
| dialect | 42 | `nop-db-schema-compat` WI1/WI3（登记 WI16） |
| dict | 311 | `nop-model-compat` WI14 |
| flux | 28 | `nop-model-compat` WI15 |
| i18n | 252 | `nop-model-compat` WI14 |
| json-config | 108 | `nop-model-compat` WI14（IoC 加载语义 `nop-service-runtime-compat` WI1） |
| mapper | 36 | `nop-model-compat` WI16 |
| migration | 254 | `nop-db-schema-compat` WI1/WI3（登记 WI16） |
| orm | 162 | `nop-model-compat` WI2（生成投影 WI5；数据库层验收 `nop-db-schema-compat` WI6/WI13） |
| prompt | 148 | `nop-model-compat` WI15 |
| record-mappings | 9 | `nop-dsl-compat` WI8 convert 往返（登记 WI16） |
| register-model | 105 | `nop-model-compat` WI16 |
| rule | 500 | `nop-engine-compat` WI1–WI4（登记 WI16） |
| sql-lib | 37 | `nop-orm-compat` WI7（登记 WI16） |
| stream | 126 | `nop-engine-compat` WI1–WI4（登记 WI16） |
| task | 319 | `nop-engine-compat` WI1–WI4（登记 WI16） |
| view | 947 | `nop-model-compat` WI6 |
| xbiz | 912 | `nop-model-compat` WI4 |
| xdef | 358 | `nop-model-compat` WI6 |
| xdoc | 2 | `nop-model-compat` WI16 |
| xgen | 282 | `nop-model-compat` WI15 |
| xjs | 461 | `nop-model-compat` WI15（eval → `nop-dsl-compat` WI8） |
| xlib | 171 | `nop-model-compat` WI15 |
| xmeta | 1028 | `nop-model-compat` WI6 |
| xml-model | 582 | `nop-model-compat` WI6 |
| xpl | 191 | `nop-model-compat` WI15（模板/表达式求值面 = 内核/dsl 既有承载） |
| xpt | 24 | `nop-model-compat` WI16 |
| xrun | 63 | `nop-model-compat` WI15（eval → `nop-dsl-compat` WI8） |
| xtask | 6 | `nop-model-compat` WI15 |
| xwf | 168 | `nop-engine-compat` WI1–WI4（登记 WI16） |
| yaml-config | 99 | `nop-model-compat` WI14（IoC 加载语义 `nop-service-runtime-compat` WI1） |
| yml-config | 24 | `nop-model-compat` WI14（IoC 加载语义 `nop-service-runtime-compat` WI1） |

### 2.1 WI6 — 核心 XML 模型族全量兼容覆盖

- **单结果面**：核心 XML 模型族在固定 pin 下的全量模型加载/校验证据链。
- **原始义务与族清单**：view 947、xdef 358、xmeta 1028、xml-model 582，共 4 families / 2915 items。逐族完成清单分类与全量加载/校验，保留 disposition class 的 `full-load` 口径；这些族没有 `eval`/`generate` class，不扩出求值/生成义务。不支持的子集/构造登记唯一 carrier；未知 family fail-closed。xdef/xmeta 的 DSL 加载、Delta/继承与元模型语义仍归 `nop-dsl-compat` 对应 work item，本切片只拥有模型族全量覆盖证据。
- **交付与验收证据 / carrier 边界**：模型族全量加载/校验证据与套件报告；carrier 是固定 pin inventory + `nop-compat/runner/model_inventory_data.mbt` 的 family 处置行与唯一不支持 carrier。Owner doc 为 `nop-compatibility-scope.md` §4.5；不产生新的 DS1/DSL 语义说明。
- **deps**：WI1。
- **计划骨架（4 phases）**：1) 基线确认：固定 pin 计数、哈希守卫与逐族 full-load 口径；2) 四族全量加载/校验与不支持项唯一 carrier 登记；3) 独立审核与 finding 修复；4) 收口与证据归档。

### 2.2 WI14 — 资源/配置模型族全量兼容覆盖

- **单结果面**：资源/配置模型族在固定 pin 下的全量模型加载/校验证据链。
- **原始义务与族清单**：dict 311、i18n 252、beans 529、json-config 108、yaml-config 99、yml-config 24，共 6 families / 1323 items。逐族全量加载/校验并保留 `full-load` 口径；beans/json-config/yaml-config/yml-config 的 IoC 配置加载语义归 `nop-service-runtime-compat` WI1，本切片只拥有模型族全量覆盖证据与唯一不支持 carrier；未知 family fail-closed。
- **交付与验收证据 / carrier 边界**：资源/配置模型族全量加载/校验证据与套件报告；carrier 是固定 pin inventory、family 处置行与唯一不支持 carrier；语义执行边界不回吞 `nop-service-runtime-compat` WI1 的配置加载义务。
- **deps**：WI1。
- **计划骨架（4 phases）**：1) 基线确认与逐族 full-load 清单；2) 六族全量加载/校验与 IoC 边界对账；3) 独立审核与 finding 修复；4) 收口与证据归档。

### 2.3 WI15 — 模板/生成/脚本模型族全量兼容覆盖

- **单结果面**：模板/生成/脚本模型族在固定 pin 下的全量模型加载/校验证据链。
- **原始义务与族清单**：xgen 282、xpl 191、xlib 171、xjs 461、xrun 63、xtask 6、flux 28、prompt 148，共 8 families / 1350 items。逐族全量加载/校验并保留 disposition class：xjs/xrun 的 `eval` 语义归 `nop-dsl-compat` WI8，xpl 的模板/表达式求值面归既有内核/dsl 承载；其余族按 `full-load` 验收。不支持项登记唯一 carrier；未知 family fail-closed。
- **交付与验收证据 / carrier 边界**：模板/生成/脚本模型族全量加载/校验证据与套件报告；eval 语义位于 `nop-dsl-compat` WI8，本切片不重复申领求值兼容声明；carrier 是 family 处置行与唯一不支持 carrier。
- **deps**：WI1。
- **计划骨架（4 phases）**：1) 基线确认与逐族 full-load/eval 边界表；2) 八族全量加载/校验与 eval carrier 对账；3) 独立审核与 finding 修复；4) 收口与证据归档。

### 2.4 WI16 — 待裁决模型族支持子集裁定与 49 族 carrier 对账

- **单结果面**：待裁决模型族的支持子集/唯一 carrier 裁定 + 49-family 唯一 carrier 对账证据。
- **原始义务与族清单**：mapper 36、register-model 105、xdoc 2、xpt 24、amis-page 1054，共 5 families / 1221 items。为 mapper/register-model/xdoc/xpt 逐族完成支持子集声明与唯一 carrier（不得以内部单测或少量样例冒充）；amis-page 按 `nop-compatibility-scope.md` §6 前端排除登记 out-of-scope carrier。核对 49 族分类矩阵逐族落位、跨 roadmap carrier 唯一、未知 family fail-closed，并完成 49 行 owner 标签对账（标签结果见 §5.2）。本切片的结果是裁定与对账，不是这些族的加载兼容声明。
- **交付与验收证据 / carrier 边界**：family 分类矩阵 + 支持子集裁定 + 每族唯一 carrier + 49-family 对账证据；Owner doc 为 `nop-compatibility-scope.md` §4.2/§4.5；不把「待裁决」留作兼容声明。
- **deps**：WI1。
- **计划骨架（4 phases）**：1) 基线确认：重解析 inventory 与 49 行 carrier，列出待裁决族；2) 逐族支持子集声明、唯一 carrier 落位与 49 族对账；3) 独立审核与 finding 修复；4) 收口与证据归档。

### 2.5 WI17 — asset-* 资源族批量归类与全量加载/校验

- **单结果面**：`asset-*` 资源族（13 families / 1450 items）的批量归类与全量加载/校验证据链。
- **原始义务与族清单**：asset-css 4、asset-csv 10、asset-graphql 6、asset-html 12、asset-java 394、asset-js 97、asset-md 74、asset-other 648、asset-properties 2、asset-sql 16、asset-ts 14、asset-txt 28、asset-xlsx 145，共 13 families / 1450 items（不是 14 族）。按资源族批量归类，保留 `full-load` 口径并逐族全量加载/校验；不支持的子集登记唯一 carrier；未知 family fail-closed。
- **交付与验收证据 / carrier 边界**：`asset-*` 资源族批量归类表 + 全量加载/校验证据与套件报告；carrier 是固定 pin inventory、family 处置行与唯一不支持 carrier；不做超出 scope §4.2 文件/资源外部语义的新声明。
- **deps**：WI1。
- **计划骨架（4 phases）**：1) 基线确认：13 族计数与资源族归类口径；2) 十三族全量加载/校验与唯一 carrier 登记；3) 独立审核与 finding 修复；4) 收口与证据归档。

## 3. 数据库切片（nop-db-schema-compat WI6 → WI6, WI13）

两个切片都以固定 pin 的 162 个内置 `*.orm.xml` 为全量输入，都保持固定 pin inventory 哈希对账、引用资源闭包（`xdef`/`xmeta`/`dict`/常量/继承/Delta，按 `nop-model-compat` WI2 的闭包口径）、`digest-consistency` 守卫与 no-sampling 规则；都按每个声明方言给出可观察结果，缺失宿主使用合法 `not-run(host-unavailable)` 并提供唯一 carrier，不得把未运行算作通过。生成 SQL 文本相似或自写模型单测不构成数据库层兼容。

### 3.1 WI6 — 162 个内置 ORM 全量数据库层 schema/DDL 验收

- **单结果面**：每个声明方言上的 162 ORM 全量加载/校验与规范化 schema/DDL 可观察结果。
- **原始义务**：固定 pin 162 ORM 的加载/解析/校验、引用资源闭包、默认值/继承/Delta 语义、表/列/类型映射/约束/索引/自增/命名等 schema 语义与 DDL 顺序/幂等结果；不得用少量示例或自写模型替代。软迁移生成与 migrate 执行结果不在此切片，归 WI13。
- **交付与验收证据 / carrier 边界**：`162 ORM 全量 schema/DDL 证据链 + 套件报告`；Owner doc 为 `nop-compatibility-scope.md` §4.5 与 `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`；规范化 schema 对照是证据载体，carrier 是套件报告 + 唯一 `not-run` carrier。
- **deps**：WI2、WI3、WI5、`nop-model-compat` WI2、`nop-parity-acceptance` WI3。
- **计划骨架（4 phases）**：1) 基线确认：162 ORM pin、闭包、方言集合与规范化比较口径；2) 逐声明方言全量加载/校验 + schema/DDL 证据；3) 独立审核与 finding 修复；4) 收口与证据归档。

### 3.2 WI13 — 162 个内置 ORM 全量 gen-migration/migrate 可观察验收

- **单结果面**：每个声明方言上的 162 ORM 全量 gen-migration 输出与 migrate 执行可观察结果。
- **原始义务**：固定 pin 162 ORM 的 gen-migration 差分、迁移 schema/内容、migration history、changeset 顺序/version comparator、迁移顺序与失败行为，以及实际建库后的迁移结果；与 WI6 共用固定 pin 哈希对账、引用闭包、`digest-consistency` 与 no-sampling 规则。不得只验证迁移 SQL 文本或样例模型。
- **交付与验收证据 / carrier 边界**：`162 ORM 全量迁移可观察证据链 + 套件报告`；Owner doc 为 `nop-compatibility-scope.md` §4.5 与 `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`；可观察结果含迁移历史/顺序/失败行为；缺失宿主按合法 `not-run` 与唯一 carrier 登记。
- **deps**：WI6、WI5、`nop-model-compat` WI2、`nop-parity-acceptance` WI3。
- **计划骨架（4 phases）**：1) 基线确认：162 ORM pin、声明方言、迁移可观察面与 no-sampling 口径；2) 逐方言 gen-migration/migrate 与失败行为证据；3) 独立审核与 finding 修复；4) 收口与证据归档。

## 4. 引擎格式切片（nop-engine-compat WI7 → WI7, WI15–WI16）

三个切片都保持字节编码一致、往返损失规则显式与未知/不支持格式显式拒绝；缺 module/能力时只能按契约扩展承载或登记 `not-run(missing-capability)` 唯一 carrier，绝不静默裁剪。三个切片都以固定版本 `nop-compat` 套件与 Nop 参考 record 为 oracle，不修改套件只读镜像。

### 4.1 WI7 — Excel/OOXML 文档格式外部契约兼容

- **单结果面**：Excel/OOXML（xlsx/pptx/docx）外部文件读写契约兼容证据与可复用夹具。
- **原始义务**：Excel/OOXML 文档格式的字节编码、读写往返损失规则、错误/不支持格式显式拒绝与外部可观察输出；对齐旧 WI7 中 Excel/OOXML 部分的义务。PDF/SVG/Markdown、Word 文档模型/mermaid/converter/tablesaw 与二进制 record 编解码不在本切片，分别归 WI15 / WI16。
- **交付与验收证据 / carrier 边界**：`Excel/OOXML 文档格式兼容证据 + 可复用夹具`；Owner doc 为 `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；不支持格式登记唯一 carrier。
- **deps**：`nop-engines-formats` WI25、WI26、`nop-parity-acceptance` WI1。
- **计划骨架（4 phases）**：1) 基线确认：Excel/OOXML 格式面、字节/往返判定与夹具设计；2) 兼容证据与显式拒绝面；3) 独立审核与 finding 修复；4) 收口与证据归档。

### 4.2 WI15 — PDF/SVG/Markdown 与缺失 module 边界

- **单结果面**：PDF/SVG/Markdown 外部格式兼容证据 + Word 文档模型/mermaid/converter/tablesaw 缺失 module 边界登记。
- **原始义务**：PDF/SVG/Markdown 的字节编码、往返损失规则、不支持格式显式拒绝；Word 文档模型（`nop-office-model`/`nop-office-doc-model`）、`nop-mermaid`/`nop-converter`/`nop-tablesaw` 未列入 `nop-engines-formats` 交付清单的部分，按契约扩展承载或显式 `not-run(missing-capability)` 登记唯一 carrier，不得静默裁剪。
- **交付与验收证据 / carrier 边界**：`PDF/SVG/Markdown 兼容证据 + 缺失 module 边界登记`；Owner doc 为 `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；能力缺失 carrier 唯一且带重开条件。
- **deps**：`nop-engines-formats` WI27、WI28、WI29、`nop-parity-acceptance` WI1。
- **计划骨架（4 phases）**：1) 基线确认：三类格式 + 缺失 module 边界清单；2) 格式兼容证据与 `not-run(missing-capability)` 登记；3) 独立审核与 finding 修复；4) 收口与证据归档。

### 4.3 WI16 — 二进制 record 编解码与格式转换

- **单结果面**：二进制 record 编解码与格式转换的外部字节/内容兼容证据。
- **原始义务**：二进制 record 编解码、格式转换、字节编码、往返损失规则与不支持格式显式拒绝；旧 WI7 中这部分合同由本切片承接，不重复 record-mapping 语义（归 `nop-engine-compat` WI6）。
- **交付与验收证据 / carrier 边界**：`二进制 record 编解码与格式转换兼容证据`；Owner doc 为 `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；不支持格式登记唯一 carrier。
- **deps**：`nop-engines-formats` WI24、`nop-parity-acceptance` WI1。
- **计划骨架（4 phases）**：1) 基线确认：record 编解码与格式转换边界；2) 字节/往返/拒绝证据与夹具；3) 独立审核与 finding 修复；4) 收口与证据归档。

## 5. 跨 roadmap 指针与依赖闭环

### 5.1 活文档指针与依赖更新

| 文件 | 更新 |
| --- | --- |
| `docs/roadmaps/nop-model-compat-roadmap.md` | WI2 的 `nop-db-schema-compat` WI6 全量验收指针改为 WI6/WI13；WI8 deps 在 WI13 后追加 WI14、WI15、WI16、WI17 |
| `docs/roadmaps/nop-db-schema-compat-roadmap.md` | WI8 deps 追加 WI13 |
| `docs/roadmaps/nop-parity-acceptance-roadmap.md` | WI13 deps 在现有 `nop-db-schema-compat` WI6 旁追加 `nop-db-schema-compat` WI13 |
| `docs/roadmaps/nop-engine-compat-roadmap.md` | WI8/WI10 deps 追加 WI15、WI16；Current Baseline 中 WI7 指向 WI15（缺失 module 边界） |
| `docs/roadmaps/nop-reference-acceptance-roadmap.md` | WI1 行、M1 模型族 carrier bullet、Current Baseline 的 `nop-model-compat` WI6 三处指针改为 WI16；WI7 deps 追加 `nop-engine-compat` WI15、WI16 |
| `docs/architecture/nop-reference-acceptance.md` | Surface Ownership 的模型族 WI6 指针改为 WI16 |
| `docs/roadmaps/nop-dsl-compat-roadmap.md` | 模型族全量对账归属改为 `nop-model-compat` WI6、WI7、WI14–WI17；Current Baseline 中 173 个 `cli:db-migration` case 的 gen-migration 归属改为 `nop-db-schema-compat` WI3/WI13 |
| `docs/roadmaps/README.md` | 数据库层硬门槛归因改为 `nop-model-compat` WI2 + `nop-db-schema-compat` WI6/WI13 |
| `nop-compat/runner/model_inventory_data.mbt` | 49 行 owner 标签按 §5.2 全部重映射；`orm` 行指针为 WI6/WI13 |

### 5.2 49 行 family owner 标签重映射

直接 WI6 owner（36 行）按切片改为 WI6/WI14/WI15/WI16/WI17，括号说明中除旧 WI 名外保持原文；非 WI6 carrier 行的 `WI6 登记` 后缀改为 `WI16 登记`，carrier 前缀不变；`orm` 行只改 db-schema 指针。`api`、`xbiz` 两行保持原标签。改后不得残留 `WI6 登记` 后缀。

| family | 改后 owner 标签 |
| --- | --- |
| action-auth | `nop-service-runtime-compat WI4（WI16 登记）` |
| amis-page | `nop-model-compat WI16（登记 out-of-scope：nop-compatibility-scope §6 前端排除）` |
| api | `nop-model-compat WI3（typed RPC 消费方 nop-api-compat WI8）`（不变） |
| asset-css | `nop-model-compat WI17（asset-* 组）` |
| asset-csv | `nop-model-compat WI17（asset-* 组）` |
| asset-graphql | `nop-model-compat WI17（asset-* 组）` |
| asset-html | `nop-model-compat WI17（asset-* 组）` |
| asset-java | `nop-model-compat WI17（asset-* 组）` |
| asset-js | `nop-model-compat WI17（asset-* 组）` |
| asset-md | `nop-model-compat WI17（asset-* 组）` |
| asset-other | `nop-model-compat WI17（asset-* 组）` |
| asset-properties | `nop-model-compat WI17（asset-* 组）` |
| asset-sql | `nop-model-compat WI17（asset-* 组）` |
| asset-ts | `nop-model-compat WI17（asset-* 组）` |
| asset-txt | `nop-model-compat WI17（asset-* 组）` |
| asset-xlsx | `nop-model-compat WI17（asset-* 组）` |
| beans | `nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）` |
| data-auth | `nop-service-runtime-compat WI4（WI16 登记）` |
| dialect | `nop-db-schema-compat WI1/WI3（WI16 登记）` |
| dict | `nop-model-compat WI14` |
| flux | `nop-model-compat WI15（同 xpl）` |
| i18n | `nop-model-compat WI14` |
| json-config | `nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）` |
| mapper | `nop-model-compat WI16` |
| migration | `nop-db-schema-compat WI1/WI3（WI16 登记）` |
| orm | `nop-model-compat WI2（生成投影 WI5；db-schema 全量验收 nop-db-schema-compat WI6/WI13）` |
| prompt | `nop-model-compat WI15（同 xpl）` |
| record-mappings | `nop-dsl-compat WI8 convert 往返（WI16 登记唯一 carrier）` |
| register-model | `nop-model-compat WI16` |
| rule | `nop-engine-compat WI1–WI4（WI16 登记）` |
| sql-lib | `nop-orm-compat WI7（WI16 登记唯一 carrier）` |
| stream | `nop-engine-compat WI1–WI4（WI16 登记）` |
| task | `nop-engine-compat WI1–WI4（WI16 登记）` |
| view | `nop-model-compat WI6` |
| xbiz | `nop-model-compat WI4（codegen 外部契约 WI5；消费方 nop-api-compat WI8）`（不变） |
| xdef | `nop-model-compat WI6` |
| xdoc | `nop-model-compat WI16` |
| xgen | `nop-model-compat WI15（同 xpl）` |
| xjs | `nop-model-compat WI15；eval → nop-dsl-compat WI8` |
| xlib | `nop-model-compat WI15` |
| xmeta | `nop-model-compat WI6` |
| xml-model | `nop-model-compat WI6` |
| xpl | `nop-model-compat WI15（模板/表达式求值面=内核/dsl 既有承载）` |
| xpt | `nop-model-compat WI16` |
| xrun | `nop-model-compat WI15；eval → nop-dsl-compat WI8` |
| xtask | `nop-model-compat WI15（同 xpl）` |
| xwf | `nop-engine-compat WI1–WI4（WI16 登记）` |
| yaml-config | `nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）` |
| yml-config | `nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）` |

## 6. 切片设计检查

- 切片数为 10：模型 5（WI6、WI14、WI15、WI16、WI17）、数据库 2（WI6、WI13）、引擎格式 3（WI7、WI15、WI16）；每个切片只有一个结果面与一组 closure criteria。
- 模型切片族计数为 4 / 6 / 8 / 5 / 13 families，items 为 2915 / 1323 / 1350 / 1221 / 1450，合计 36 families / 8259 items；连同非 WI6 直管族，固定 pin 总账为 49 families / 11008 items。`asset-*` 为 13 families / 1450 items（纠正旧文本的 14）。
- 每个切片的计划骨架为 4 phases（落在 2–6 phases 内），均从设计/基线确认开始，以独立审核/fix 与收口结束。
- deps 闭合：模型五片 → WI1；db WI6 → WI2、WI3、WI5、`nop-model-compat` WI2、`nop-parity-acceptance` WI3；db WI13 → WI6、WI5、`nop-model-compat` WI2、`nop-parity-acceptance` WI3；engine WI7 → `nop-engines-formats` WI25、WI26、`nop-parity-acceptance` WI1；engine WI15 → `nop-engines-formats` WI27–WI29、`nop-parity-acceptance` WI1；engine WI16 → `nop-engines-formats` WI24、`nop-parity-acceptance` WI1。
- 旧 model WI6、db WI6、engine WI7 的义务逐条落在 §2–§4 的切片内；本设计不改变 scope authority、已勾选 work item 状态或交付声明。
- 49 行 owner 标签的覆盖审计为 36 行直接 WI6 owner + 10 行登记后缀 + 1 行 `orm` 指针 + 2 行不变的 `api`/`xbiz` = 49；改后无 `WI6 登记` 残留。
- 机械检查以只读 roadmap graph parse（期望 19 roadmaps / 377 work items / 286 checked / 91 unchecked / 0 unresolved / 0 cycles / 0 checked-open）、`model-family-guards.test.mjs` 与文档门禁为准。
