# Nop 兼容工作项切片设计

> 定位：本文定义 `nop-*` 兼容 roadmap 中过大 work item 的切片边界、原始义务归属、依赖与每个切片自己的计划阶段骨架。它只拥有切片边界和计划阶段设计；兼容语义、支持范围判据与验收门槛仍由 [nop-compatibility-scope.md](nop-compatibility-scope.md) §4.2/§4.3/§4.5/§7、各域 owner doc 与 [nop-compat-suite.md](nop-compat-suite.md) 拥有。本文不新增兼容要求或验收声明。
> 勘误锚（WI11 2026-12-31）：本文历史版本所引 11008 / 1450 / 8259 / 2915 / 1323 / 1350 / 1221 等计数为 pin 前旧值；本文计数已按固定 pin `8d1d72abfe` inventory 现值刷新（49 families / 10925 items，`asset-*` 13 families / 1427 items）。他处文档（含冻结计划、audit 报告）中的旧值引述以本锚勘误覆盖，不回改。

## 1. 设计规则

- 每个 roadmap work item 对应一个计划，计划用 2–6 个 phase 做实质工作分解：每个 phase 必须承包一段有独立完成证据的交付，不能把全部开发放进唯一一个 phase，再用“基线确认”“独立审核”“收口”等流程 phase 凑数。最后 phase 可合并独立审核、finding 修复与收口；前面至少有两个实质工作 phase。roadmap 行只写结果面和指向本文对应切片节的引用，不重复切片细节。
- Work item id 是文件全局身份：切片保留原 id 在一个收窄后的切片上，新切片使用该文件下一个未用编号；不重命名、不复用编号。
- 一个切片只有一个结果面与一组独立 closure criteria。切片之间的 deps 以 roadmap 行内 `deps:` 为准；与里程碑图冲突时按 [nop-roadmap-topology.md](nop-roadmap-topology.md) 以 work item 行的 `deps:` 为准。
- 兼容语义权威仍是 [nop-compatibility-scope.md](nop-compatibility-scope.md) §4.2/§4.3/§4.5/§7、各域 owner doc 和固定版本套件契约。本文不新增兼容声明，也不改变 scope authority。固定 pin inventory（pin `8d1d72abfe` @ 10925 items）的 `asset-*` 族数为 13（1427 items），不是 14；总数保持 49 families / 10925 items。
- 计划开工时若切片仍缺少足够的设计或裁定细节，计划的第一个 phase 是设计阶段：先把缺失的设计落到 owner doc 或 issue，再实现。需要人类裁决的事项登记 `docs/issues/` 的 issue record，不靠猜测推进。
- 切片计划的 phase 名可以细化，但必须保持切片边界、单个结果面和 2–6 个 phase 的实质分解；评审必须检查每个 phase 的交付与退出证据，而非只数 phase。

## 2. 模型切片（nop-model-compat WI6 → WI6, WI14–WI17）

### 2.0 旧 WI6 的原始义务与 49 族矩阵

旧 `nop-model-compat` WI6 覆盖 36 families / 8198 items，即下表中 destination 为 WI6/WI14/WI15/WI16/WI17 的族。固定 pin 重核：49 families / 10925 items；`asset-*` 为 13 families / 1427 items，不是 14。旧 WI6 的全部义务由下面各切片承接：

- 49-family 分类矩阵必须逐族落位、不漏族；未知 family fail-closed。
- 跨 roadmap 引擎模型族按唯一 carrier 对账：rule/xwf/task/stream → `nop-engine-compat` WI1–WI4 的模型加载/求值面；action-auth 134 / data-auth 82 → `nop-service-runtime-compat` WI4 内置权限资源全量对账；dialect 42 / migration 254 → `nop-db-schema-compat` WI1/WI3；sql-lib 37 → `nop-orm-compat` WI7；record-mappings 9 → `nop-dsl-compat` WI8 convert 往返；xjs/xrun 执行语义 → `nop-dsl-compat` WI8；beans/IoC 配置加载 → `nop-service-runtime-compat` WI1。
- mapper 6 / register-model 105 / xdoc 2 / xpt 24 由 WI16 完成支持子集声明与唯一 carrier；amis-page 1054 按 `nop-compatibility-scope.md` §6 前端排除登记 out-of-scope carrier。
- `asset-*` 资源族按资源族批量归类（WI17）。
- 在对应引擎 module 交付后验收全量加载/校验/求值/生成；明确不支持项登记唯一 carrier；未知 family fail-closed。
- 49 行 owner 标签的完整重映射见 §5.2。

下表逐族给出固定 pin 计数与承接切片，无遗漏（合计 49 families / 10925 items）：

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
| asset-other | 633 | `nop-model-compat` WI17 |
| asset-properties | 2 | `nop-model-compat` WI17 |
| asset-sql | 16 | `nop-model-compat` WI17 |
| asset-ts | 14 | `nop-model-compat` WI17 |
| asset-txt | 20 | `nop-model-compat` WI17 |
| asset-xlsx | 145 | `nop-model-compat` WI17 |
| beans | 506 | `nop-model-compat` WI14（IoC 加载语义 `nop-service-runtime-compat` WI1） |
| data-auth | 82 | `nop-service-runtime-compat` WI4（登记 WI16） |
| dialect | 42 | `nop-db-schema-compat` WI1/WI3（登记 WI16） |
| dict | 311 | `nop-model-compat` WI14 |
| flux | 28 | `nop-model-compat` WI15 |
| i18n | 252 | `nop-model-compat` WI14 |
| json-config | 108 | `nop-model-compat` WI14（IoC 加载语义 `nop-service-runtime-compat` WI1） |
| mapper | 6 | `nop-model-compat` WI16 |
| migration | 254 | `nop-db-schema-compat` WI1/WI3（登记 WI16） |
| orm | 162 | `nop-model-compat` WI2（生成投影 WI5；数据库层验收 `nop-db-schema-compat` WI6/WI13） |
| prompt | 148 | `nop-model-compat` WI15 |
| record-mappings | 9 | `nop-dsl-compat` WI8 convert 往返（登记 WI16） |
| register-model | 105 | `nop-model-compat` WI16 |
| rule | 500 | `nop-engine-compat` WI1–WI4（登记 WI16） |
| sql-lib | 37 | `nop-orm-compat` WI7（登记 WI16） |
| stream | 102 | `nop-engine-compat` WI1–WI4（登记 WI16） |
| task | 319 | `nop-engine-compat` WI1–WI4（登记 WI16） |
| view | 947 | `nop-model-compat` WI6 |
| xbiz | 912 | `nop-model-compat` WI4 |
| xdef | 368 | `nop-model-compat` WI6 |
| xdoc | 2 | `nop-model-compat` WI16 |
| xgen | 282 | `nop-model-compat` WI15 |
| xjs | 461 | `nop-model-compat` WI15（eval → `nop-dsl-compat` WI8） |
| xlib | 173 | `nop-model-compat` WI15 |
| xmeta | 1033 | `nop-model-compat` WI6 |
| xml-model | 581 | `nop-model-compat` WI6 |
| xpl | 190 | `nop-model-compat` WI15（模板/表达式求值面 = 内核/dsl 既有承载） |
| xpt | 24 | `nop-model-compat` WI16 |
| xrun | 63 | `nop-model-compat` WI15（eval → `nop-dsl-compat` WI8） |
| xtask | 6 | `nop-model-compat` WI15 |
| xwf | 170 | `nop-engine-compat` WI1–WI4（登记 WI16） |
| yaml-config | 99 | `nop-model-compat` WI14（IoC 加载语义 `nop-service-runtime-compat` WI1） |
| yml-config | 24 | `nop-model-compat` WI14（IoC 加载语义 `nop-service-runtime-compat` WI1） |

### 2.1 WI6 — 核心 XML 模型族全量兼容覆盖

- **单结果面**：核心 XML 模型族在固定 pin 下的全量模型加载/校验证据链。
- **原始义务与族清单**：view 947、xdef 368、xmeta 1033、xml-model 581，共 4 families / 2929 items。逐族完成清单分类与全量加载/校验，保留 disposition class 的 `full-load` 口径；这些族没有 `eval`/`generate` class，不扩出求值/生成义务。不支持的子集/构造登记唯一 carrier；未知 family fail-closed。xdef/xmeta 的 DSL 加载、Delta/继承与元模型语义仍归 `nop-dsl-compat` 对应 work item，本切片只拥有模型族全量覆盖证据。
- **交付与验收证据 / carrier 边界**：模型族全量加载/校验证据与套件报告；carrier 是固定 pin inventory + `nop-compat/runner/model_inventory_data.mbt` 的 family 处置行与唯一不支持 carrier。Owner doc 为 `nop-compatibility-scope.md` §4.5；不产生新的 DS1/DSL 语义说明。
- **deps**：WI1。
- **计划骨架（4 phases，按实质交付分片）**：1) `view` 947 + `xml-model` 581 两族全量加载/校验证据（含固定 pin 计数与哈希对账）；2) `xdef` 368 + `xmeta` 1033 两族全量加载/校验证据，保留 DSL 语义 owner 边界；3) 四族闭合：不支持项唯一 carrier、未知 family fail-closed 负例与 owner 标签一致性；4) 独立审核、finding 修复与收口。

### 2.2 WI14 — 资源/配置模型族全量兼容覆盖

- **单结果面**：资源/配置模型族在固定 pin 下的全量模型加载/校验证据链。
- **原始义务与族清单**：dict 311、i18n 252、beans 506、json-config 108、yaml-config 99、yml-config 24，共 6 families / 1300 items。逐族全量加载/校验并保留 `full-load` 口径；beans/json-config/yaml-config/yml-config 的 IoC 配置加载语义归 `nop-service-runtime-compat` WI1，本切片只拥有模型族全量覆盖证据与唯一不支持 carrier；未知 family fail-closed。
- **交付与验收证据 / carrier 边界**：资源/配置模型族全量加载/校验证据与套件报告；carrier 是固定 pin inventory、family 处置行与唯一不支持 carrier；语义执行边界不回吞 `nop-service-runtime-compat` WI1 的配置加载义务。
- **deps**：WI1。
- **计划骨架（4 phases，按资源族组分片）**：1) `dict` 311 + `i18n` 252 两族全量加载/校验证据；2) `json-config` 108 + `yaml-config` 99 + `yml-config` 24 三族全量加载/校验与 IoC 边界对账；3) `beans` 506 全量加载/校验，闭合六族计数、唯一 unsupported carrier 与 fail-closed 负例；4) 独立审核、finding 修复与收口。

### 2.3 WI15 — 模板/生成/脚本模型族全量兼容覆盖

- **单结果面**：模板/生成/脚本模型族在固定 pin 下的全量模型加载/校验证据链。
- **原始义务与族清单**：xgen 282、xpl 190、xlib 173、xjs 461、xrun 63、xtask 6、flux 28、prompt 148，共 8 families / 1351 items。逐族全量加载/校验并保留 disposition class：xjs/xrun 的 `eval` 语义归 `nop-dsl-compat` WI8，xpl 的模板/表达式求值面归既有内核/dsl 承载；其余族按 `full-load` 验收。不支持项登记唯一 carrier；未知 family fail-closed。
- **交付与验收证据 / carrier 边界**：模板/生成/脚本模型族全量加载/校验证据与套件报告；eval 语义位于 `nop-dsl-compat` WI8，本切片不重复申领求值兼容声明；carrier 是 family 处置行与唯一不支持 carrier。
- **deps**：WI1。
- **计划骨架（4 phases，按模型族组分片）**：1) `xgen` 282 + `xpl` 190 + `xlib` 173 的 full-load 证据与模板/求值边界；2) `xjs` 461 + `xrun` 63 + `xtask` 6 的 full-load 证据，登记 eval → `nop-dsl-compat` WI8；3) `flux` 28 + `prompt` 148 的 full-load 证据，并闭合 8 族计数、唯一 unsupported carrier 与 fail-closed 负例；4) 独立审核、finding 修复与收口。

### 2.4 WI16 — 待裁决模型族支持子集裁定与 49 族 carrier 对账

- **单结果面**：待裁决模型族的支持子集/唯一 carrier 裁定 + 49-family 唯一 carrier 对账证据。
- **原始义务与族清单**：mapper 6、register-model 105、xdoc 2、xpt 24、amis-page 1054，共 5 families / 1191 items。为 mapper/register-model/xdoc/xpt 逐族完成支持子集声明与唯一 carrier（不得以内部单测或少量样例冒充）；amis-page 按 `nop-compatibility-scope.md` §6 前端排除登记 out-of-scope carrier。核对 49 族分类矩阵逐族落位、跨 roadmap carrier 唯一、未知 family fail-closed，并完成 49 行 owner 标签对账（标签结果见 §5.2）。本切片的结果是裁定与对账，不是这些族的加载兼容声明。
- **交付与验收证据 / carrier 边界**：family 分类矩阵 + 支持子集裁定 + 每族唯一 carrier + 49-family 对账证据；Owner doc 为 `nop-compatibility-scope.md` §4.2/§4.5；不把「待裁决」留作兼容声明。
- **deps**：WI1。
- **计划骨架（4 phases，按裁定对象分片）**：1) `mapper` 36 + `register-model` 105 支持子集声明与唯一 carrier；2) `xdoc` 2 + `xpt` 24 支持子集声明，并把 `amis-page` 1054 按 scope §6 登记为 out-of-scope carrier；3) 49-family carrier 对账（逐行唯一 carrier、0 空白/重复、无 `WI6 登记` 残留）并核对 runner owner 标签；4) 独立审核、finding 修复与收口。

### 2.5 WI17 — asset-* 资源族批量归类与全量加载/校验

- **单结果面**：`asset-*` 资源族（13 families / 1427 items）的批量归类与全量加载/校验证据链。
- **原始义务与族清单**：asset-css 4、asset-csv 10、asset-graphql 6、asset-html 12、asset-java 394、asset-js 97、asset-md 74、asset-other 633、asset-properties 2、asset-sql 16、asset-ts 14、asset-txt 20、asset-xlsx 145，共 13 families / 1427 items（不是 14 族）。按资源族批量归类，保留 `full-load` 口径并逐族全量加载/校验；不支持的子集登记唯一 carrier；未知 family fail-closed。
- **交付与验收证据 / carrier 边界**：`asset-*` 资源族批量归类表 + 全量加载/校验证据与套件报告；carrier 是固定 pin inventory、family 处置行与唯一不支持 carrier；不做超出 scope §4.2 文件/资源外部语义的新声明。
- **deps**：WI1。
- **计划骨架（4 phases，按资源组分片）**：1) 先裁定 13 族 full-load 证据形态与边界，再交付文本/标记类 `asset-css` 4、`asset-csv` 10、`asset-graphql` 6、`asset-properties` 2、`asset-txt` 20、`asset-md` 74 六族证据；2) 源码/脚本类 `asset-java` 394、`asset-js` 97、`asset-ts` 14、`asset-sql` 16 四族证据；3) `asset-html` 12、`asset-xlsx` 145、`asset-other` 633 三族证据并闭合 13 族计数、唯一 carrier 与 fail-closed 负例；4) 独立审核、finding 修复与收口。

## 3. 数据库切片（nop-db-schema-compat WI6 → WI6, WI13）

两个切片都以固定 pin 的 162 个内置 `*.orm.xml` 为全量输入，都保持固定 pin inventory 哈希对账、引用资源闭包（`xdef`/`xmeta`/`dict`/常量/继承/Delta，按 `nop-model-compat` WI2 的闭包口径）、`digest-consistency` 守卫与 no-sampling 规则；都按每个声明方言给出可观察结果，缺失宿主使用合法 `not-run(host-unavailable)` 并提供唯一 carrier，不得把未运行算作通过。生成 SQL 文本相似或自写模型单测不构成数据库层兼容。

### 3.1 WI6 — 162 个内置 ORM 全量数据库层 schema/DDL 验收

- **单结果面**：每个声明方言上的 162 ORM 全量加载/校验与规范化 schema/DDL 可观察结果。
- **原始义务**：固定 pin 162 ORM 的加载/解析/校验、引用资源闭包、默认值/继承/Delta 语义、表/列/类型映射/约束/索引/自增/命名等 schema 语义与 DDL 顺序/幂等结果；不得用少量示例或自写模型替代。软迁移生成与 migrate 执行结果不在此切片，归 WI13。
- **交付与验收证据 / carrier 边界**：`162 ORM 全量 schema/DDL 证据链 + 套件报告`；Owner doc 为 `nop-compatibility-scope.md` §4.5 与 `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`；规范化 schema 对照是证据载体，carrier 是套件报告 + 唯一 `not-run` carrier。
- **deps**：WI2、WI3、WI5、`nop-model-compat` WI2、`nop-parity-acceptance` WI3。
- **计划骨架（4 phases，按验收层分片）**：1) 逐声明方言的固定 pin 162 ORM 全量加载/校验与引用闭包证据，钉死方言集合并对齐 `nop-model-compat` WI2 口径；2) 逐声明方言的规范化 schema 语义证据：表/列/类型映射、默认值/继承/Delta、约束/索引/自增/命名；3) 逐声明方言 DDL 可观察结果矩阵（顺序、幂等、缺失宿主 `not-run` 唯一 carrier，N×162 不抽样）；4) 独立审核、finding 修复与收口。

### 3.2 WI13 — 162 个内置 ORM 全量 gen-migration/migrate 可观察验收

- **单结果面**：每个声明方言上的 162 ORM 全量 gen-migration 输出与 migrate 执行可观察结果。
- **原始义务**：固定 pin 162 ORM 的 gen-migration 差分、迁移 schema/内容、migration history、changeset 顺序/version comparator、迁移顺序与失败行为，以及实际建库后的迁移结果；与 WI6 共用固定 pin 哈希对账、引用闭包、`digest-consistency` 与 no-sampling 规则。不得只验证迁移 SQL 文本或样例模型。
- **交付与验收证据 / carrier 边界**：`162 ORM 全量迁移可观察证据链 + 套件报告`；Owner doc 为 `nop-compatibility-scope.md` §4.5 与 `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`；可观察结果含迁移历史/顺序/失败行为；缺失宿主按合法 `not-run` 与唯一 carrier 登记。
- **deps**：WI6、WI5、`nop-model-compat` WI2、`nop-parity-acceptance` WI3。
- **计划骨架（4 phases，按迁移观察层分片）**：1) 固定 pin 162 ORM 的 gen-migration 输出证据：old→new 差分与 migration schema/内容全量落盘，同时钉死声明方言集合与 no-sampling/哈希对账口径；2) migrate 执行可观察证据：实际建库后的迁移结果、migration history、changeset 顺序与 version comparator；3) 失败行为与 162 ORM × 声明方言矩阵闭合：plan/validate 失败定位、缺失宿主 `not-run` 唯一 carrier、无抽样覆盖与 digest-consistency；4) 独立审核、finding 修复与收口。

## 4. 引擎格式切片（nop-engine-compat WI7 → WI7, WI15–WI16）

三个切片都保持字节编码一致、往返损失规则显式与未知/不支持格式显式拒绝；缺 module/能力时只能按契约扩展承载或登记 `not-run(missing-capability)` 唯一 carrier，绝不静默裁剪。三个切片都以固定版本 `nop-compat` 套件与 Nop 参考 record 为 oracle，不修改套件只读镜像。

### 4.1 WI7 — Excel/OOXML 文档格式外部契约兼容

- **单结果面**：Excel/OOXML（xlsx/pptx/docx）外部文件读写契约兼容证据与可复用夹具。
- **原始义务**：Excel/OOXML 文档格式的字节编码、读写往返损失规则、错误/不支持格式显式拒绝与外部可观察输出；对齐旧 WI7 中 Excel/OOXML 部分的义务。PDF/SVG/Markdown、Word 文档模型/mermaid/converter/tablesaw 与二进制 record 编解码不在本切片，分别归 WI15 / WI16。
- **交付与验收证据 / carrier 边界**：`Excel/OOXML 文档格式兼容证据 + 可复用夹具`；Owner doc 为 `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；不支持格式登记唯一 carrier。
- **deps**：`nop-engines-formats` WI25、WI26、`nop-parity-acceptance` WI1。
- **计划骨架（4 phases，按格式/能力面分片）**：1) `xlsx` 读写契约、字节编码与往返损失规则证据；2) `pptx`/`docx` 的 OOXML 读写契约、字节编码与往返损失规则证据；3) 三类格式的显式拒绝面、可复用夹具与外部可观察输出闭合（含缺失能力唯一 carrier）；4) 独立审核、finding 修复与收口。

### 4.2 WI15 — PDF/SVG/Markdown 与缺失 module 边界

- **单结果面**：PDF/SVG/Markdown 外部格式兼容证据 + Word 文档模型/mermaid/converter/tablesaw 缺失 module 边界登记。
- **原始义务**：PDF/SVG/Markdown 的字节编码、往返损失规则、不支持格式显式拒绝；Word 文档模型（`nop-office-model`/`nop-office-doc-model`）、`nop-mermaid`/`nop-converter`/`nop-tablesaw` 未列入 `nop-engines-formats` 交付清单的部分，按契约扩展承载或显式 `not-run(missing-capability)` 登记唯一 carrier，不得静默裁剪。
- **交付与验收证据 / carrier 边界**：`PDF/SVG/Markdown 兼容证据 + 缺失 module 边界登记`；Owner doc 为 `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；能力缺失 carrier 唯一且带重开条件。
- **deps**：`nop-engines-formats` WI27、WI28、WI29、`nop-parity-acceptance` WI1。
- **计划骨架（4 phases，按格式与边界分片）**：1) 证据通道与缺失 module 边界裁定（未立项 module 不在本片扩实现），并交付 PDF 外部格式证据（字节编码、往返损失、显式拒绝）；2) SVG 外部格式证据（字节编码、往返损失、显式拒绝）；3) Markdown 外部格式证据与缺失 module 的 `not-run(missing-capability)` carrier 登记（重开条件）；4) 独立审核、finding 修复与收口。

### 4.3 WI16 — 二进制 record 编解码与格式转换

- **单结果面**：二进制 record 编解码与格式转换的外部字节/内容兼容证据。
- **原始义务**：二进制 record 编解码、格式转换、字节编码、往返损失规则与不支持格式显式拒绝；旧 WI7 中这部分合同由本切片承接，不重复 record-mapping 语义（归 `nop-engine-compat` WI6）。
- **交付与验收证据 / carrier 边界**：`二进制 record 编解码与格式转换兼容证据`；Owner doc 为 `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；不支持格式登记唯一 carrier。
- **deps**：`nop-engines-formats` WI24、`nop-parity-acceptance` WI1。
- **计划骨架（4 phases，按编解码与转换面分片）**：1) 二进制 record 编解码的字节编码、framing/长度/端序与往返损失证据；2) 格式转换的外部字节/内容结果与损失规则证据；3) 不支持/未知格式与畸形输入的显式拒绝、负例与可复用夹具闭合（唯一 carrier）；4) 独立审核、finding 修复与收口。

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
- 模型切片族计数为 4 / 6 / 8 / 5 / 13 families，items 为 2929 / 1300 / 1351 / 1191 / 1427，合计 36 families / 8198 items；连同非 WI6 直管族，固定 pin 总账为 49 families / 10925 items。`asset-*` 为 13 families / 1427 items（纠正旧文本的 14）。
- 每个切片的计划骨架为 4 phases（落在 2–6 phases 内）：前 3 个 phase 是相互独立、各有可核验交付的实质工作分片，最后 1 个 phase 合并独立审核/finding 修复与收口；不存在“基线确认—单一实施—审核—收口”的包装式骨架。
- deps 闭合：模型五片 → WI1；db WI6 → WI2、WI3、WI5、`nop-model-compat` WI2、`nop-parity-acceptance` WI3；db WI13 → WI6、WI5、`nop-model-compat` WI2、`nop-parity-acceptance` WI3；engine WI7 → `nop-engines-formats` WI25、WI26、`nop-parity-acceptance` WI1；engine WI15 → `nop-engines-formats` WI27–WI29、`nop-parity-acceptance` WI1；engine WI16 → `nop-engines-formats` WI24、`nop-parity-acceptance` WI1。
- 旧 model WI6、db WI6、engine WI7 的义务逐条落在 §2–§4 的切片内；本设计不改变 scope authority、已勾选 work item 状态或交付声明。
- 49 行 owner 标签的覆盖审计为 36 行直接 WI6 owner + 10 行登记后缀 + 1 行 `orm` 指针 + 2 行不变的 `api`/`xbiz` = 49；改后无 `WI6 登记` 残留。
- 机械检查以只读 roadmap graph parse（期望 19 roadmaps / 377 work items / 286 checked / 91 unchecked / 0 unresolved / 0 cycles / 0 checked-open）、`model-family-guards.test.mjs` 与文档门禁为准。
