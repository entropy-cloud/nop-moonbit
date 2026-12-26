# 序列化、格式与资源：JSON/XML/YAML/Excel、VFS

> 源项目：nop · 影响面：nop-core `lang/json` + `lang/xml`、`lang/json/yaml`、`nop-format`（nop-excel / nop-ooxml）、`io/nop/core/resource`（VFS） · 证据：`/Users/abc/app/nop-entropy`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M2-WI12 · 对应盘点：[00-inventory.md](00-inventory.md) D7（严重度=中）+ N2（Excel 栈）+ N3（租户上下文） · 语言构造依据：[../../02-language/strings-bytes-json-xml.md](../../02-language/strings-bytes-json-xml.md)（下称「json-xml guide」） · 上游衔接：[03-value-and-numeric-model.md](03-value-and-numeric-model.md)（WI8 `Value` 绑定值）、[06-language-frontend.md](06-language-frontend.md)（WI11 手写 RD/enum AST 选型）、[01-error-model.md](01-error-model.md)（WI6 错误显式化）、[04-concurrency-and-transactions.md](04-concurrency-and-transactions.md)（WI9/N3 上下文显式化）

## 1. 问题

nop 平台的配置体系（IoC bean XML、xmeta 模型、xlsx 模板、delta 定制文件）建立在一条多格式编解码 + 虚拟文件系统底座上。JSON 侧入口是自研的 `JsonTool`（`JsonTool.java` 第 37 行 `public class JsonTool`，静态单例 `IJsonTool`，`parse/parseNonStrict/parseMap/stringify/serialize/beanToJsonObject/jsonObjectToBean/parseBeanFromText/parseBeanFromYaml` 等约 30 个静态方法）+ `XJsonHelper.java`（XML↔JSON 值转换，:13 `decodeJsonValue`）+ `lang/json/parse/` 下的 `JsonParser`；**语料中不存在 `ObjectMapper`/`JsonHelper`**（`grep -rln ObjectMapper` 于 `nop-kernel/*/src/main` 0 命中）。Jackson 仅以注解形式出现且集中于多态类型场景：`@JsonTypeInfo` 在主源码 3 处（`BeanModelBuilder.java` 第 23-24 行 import、第 225 行 `classModel.getAnnotation(JsonTypeInfo.class)`、第 240 行 `JsonTypeName`；`nop-persistence/nop-orm-model` 的 `OrmReferenceModel.java` 与 `nop-dao` 的 `ISqlFunctionModel.java`）——即「按类型标签多态反序列化」是真实承重语义。YAML 是生产依赖：`nop-core/pom.xml` 第 56-57 行直接依赖 snakeyaml，`YamlParser.java` 第 18-29 行 import snakeyaml 节点模型、第 38 行 `class YamlParser extends AbstractTextResourceParser<Object> implements IJsonParser`、第 85 行 `new Yaml(loaderOptions)`，且 `JsonTool.isJsonOrYamlFileExt`（:155/:168）把 `.yaml` 当作与 `.json` 平级的资源扩展名。XML 侧以 `XNode` 树为轴心（`XNode.java` 第 57-76 行：tagName + `Map<String, ValueWithLocation>` 属性 + children），入口 `XNodeParser.java` 第 67 行（自研手写扫描器，含 looseMode 容错、`xml:space` 空白语义 :79/:581-585）与 `XRootNodeParser.java` 第 21 行；`x:` 扩展命名空间不走 XML namespace 声明机制，而是前缀字符串约定——`XNode.java` 第 174-175 行 `StringHelper.getNamespace(tagName)`、`XDslKeys.java` 第 20 行 `new XDslKeys("x")`、`DslModelHelper.java` 第 46-48 行注释「模型文件根节点通过 x:schema 属性引入元模型」。Excel 侧是完整的自研 OOXML 栈：`nop-excel`（src 下 364 个 Java 文件，导入入口 `ImportExcelParser.java` 第 56 行类、第 92 行 `parseFromWorkbook`）+ `nop-ooxml` 五个子模块（`nop-ooxml-common/-docx/-markdown/-pptx/-xlsx`，src 下 173 个 Java 文件）。VFS 侧接口 `IVirtualFileSystem.java` 第 21 行（extends IResourceStore，`getRawResource` :23、namespace handler 注册 :29/:31、classpath 资源集 :36、in-memory 层 :38/:42、delta 层 id :55），实现谱系为 `DefaultVirtualFileSystem.java` 第 37 行 + `MultiLayerResourceStore.java` 第 23-24 行（`List<IResourceStore>` 层序）+ `DeltaResourceStore.java`（第 37-38 行注释明确 delta 路径解析顺序：`/_delta/app/…` → `/_delta/product/…` → `/_delta/platform/…` → 原路径，:139-142 `buildDeltaPath` 循环）+ `InMemoryResourceStore.java`；租户隔离靠 `ResourceTenantManager.java`（第 43 行 implements `ITenantResourceStoreSupplier`、第 70 行 `ThreadLocal<Boolean>`、第 204 行 `getTenantResourceStore(tenantId)`）。

MoonBit 侧 `core` 只有 `@json` 的 `Json` enum（json-xml guide §3：`Null|True|False|Number(Double, repr~)|String|Array|Object`，包外不能直接构造，须走工厂；`#derive(ToJson, FromJson)` 的协议格式官方明示不稳定），**没有内置 XML/YAML 包**（XML 参考实现是社区 `xml-mbt` pull parser），也没有 VFS 对应物；无运行时反射意味着 Jackson 式「注解 + 反射扫描 bean」的多态绑定整体失效。因此要回答四个子问题——(a) JSON：Jackson 语义（多态类型标签、命名策略、宽松绑定）如何在 MoonBit `Json` 类型之上重建定制编解码层；(b) XML：bean XML/xmeta 的 namespace + 属性/元素模型如何经 XML 事件流 + 声明式绑定重建（接 WI11 前端选型）；(c) YAML/Excel/其他：YAML 子集范围裁决、Excel OOXML 复杂度 vs 模板场景、proto 等其他格式的取舍表；(d) VFS：`IVirtualFileSystem` 的 mount/缓存/delta/租户契约如何映为 MoonBit 资源句柄 + 分层 FS 抽象。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-S1 JSON 往返稳定**：`Value`（WI8）↔ JSON 文本往返恒等，整数值不得因 Double 载体丢失精度（Java 侧 `JsonTool.stringify/parse` 对 bean 属性的保真语义；MoonBit `Json::Number` 是 Double + repr，repr 经文本往返不可依赖——须整值回退规则显式化，见 §4）。
2. **INV-S2 多态类型标签显式化**：`@JsonTypeInfo`/`JsonTypeName` 的「类型标签 → 具体实现」绑定改为编译期注册表 + 显式 `type` 字段匹配，不得静默丢失多态分支（Java 证据：`BeanModelBuilder.java` 第 225/:240 行）。
3. **INV-S3 宽松绑定显式可配**：`CFG_JSON_PARSE_IGNORE_UNKNOWN_PROP`（`JsonTool.java` 第 32 行 import、`DefaultJsonTool` 读取配置）的「未知属性忽略/报错」开关在 MoonBit 侧必须成为 codec 的显式选项，默认行为二选一并写死，不得隐式。
4. **INV-S4 XML 往返 + `x:` 前缀语义**：`XNode` 树（tag/attrs/children + 源码位置）往返稳定；`x:` 扩展不是 W3C namespace 而是**前缀字符串约定**（`XDslKeys.java` 第 20 行），`x:schema`/`x:extends` 等属性必须作为普通属性保留并可按前缀路由（`StringHelper.getNamespace` 语义）。
5. **INV-S5 错误显式化**：解析/编解码/路径错误全部为 checked error（WI6 契约），携带定位信息（`SourceLocation` 对应 `ValueWithLocation`，`XJsonHelper.java` 第 26/:41 行）。
6. **INV-R1 VFS 路径归一化**：`/` 前缀虚拟路径，`.`/`..`/重复分隔符在进入查找前归一化；`..` 越出根是显式错误（对应 `ResourceHelper`/`IResourceLocator` 的路径语义）。
7. **INV-R2 delta 层叠顺序**：虚拟路径解析按 delta 层 id 顺序逐层覆盖（`DeltaResourceStore.java` 第 37-38 行注释 + 第 139-142 行循环），上层命中即胜出且未命中层不干扰；delta 路径形如 `/_delta/<layerId><path>`。
8. **INV-R3 租户隔离显式**：per-tenant 资源隔离不得依赖线程局部隐式状态——`ResourceTenantManager` 的 `ThreadLocal`（第 70 行）在 MoonBit 侧改为显式路径前缀（`/tenant:<id>/…`）或显式上下文参数（接盘点 N3/WI9 裁决）。
9. **INV-Y YAML 范围声明**：MoonBit 侧 YAML 支持范围必须显式声明（子集 or 降级），超范围输入显式报错，不得静默错读（Java 侧 YAML 与 JSON 平级，`JsonTool.java` 第 155/:112 行 `parseBeanFromYaml`）。
10. **INV-X Excel 子集声明**：Excel 能力范围（读/写/模板）显式声明并与业务场景对齐（接盘点 N2）；不做隐式全量 OOXML 承诺。

## 3. 候选方案（含否决理由）

### (a) JSON：Jackson 语义 → MoonBit Json + 定制编解码层

| 候选 | 思路 | 优点 | 缺点/否决理由 |
| --- | --- | --- | --- |
| A1 `#derive(ToJson, FromJson)` 全量生成 | 每个配置 bean 类型 derive JSON 协议 | 零手写、最快落地 | **否决为协议层**：官方明示 derive 格式不稳定（json-xml guide §3「协议要稳定时手写实现，不要依赖 derive 的格式」），而 nop 配置文件是跨版本持久化协议（向后兼容是 §2 硬约束）；derive 也无法承载 INV-S2 类型标签与 INV-S3 宽松绑定开关。[S] |
| A2 手写映射表 codec（per 类型 family 手写 To/From + 多态标签注册表） | 以 WI7 反射替代的静态注册表为锚：每类 bean family 一张字段映射表 + `type` 标签 → 构造器分派 | 协议格式完全受控、字段改名/废弃可显式迁移；多态分派是 `match` 穷尽检查（漏 variant 编译期报错）；宽松绑定开关是 codec 参数 | 手写量大（每 family 一表）；与 WI7 注册表存在共建成本。[S] |
| A3 动态 `Value` 直转（配置层不落 bean，直接 WI8 `Value` 树消费） | `Json ⇄ Value` 通用互转，消费侧按路径取值 | 一层 codec 服务全部配置；delta merge（`lang/json/delta/`）天然在 Value 树上操作；样例已验证（§5 [V]） | 失去 bean 层静态类型检查，字段拼错到运行期才暴露；数值精度策略要在 Value 层显式化（WI8 `VDec`）。[V] |

**裁决**：A3 作为**配置消费主路径**（`Json ⇄ Value` 是 §5 已验证的 10/10 样例），A2 作为**需要静态类型的少数热路径**（如 ORM 元模型）的补充；A1 仅限内部临时数据结构。Jackson 命名策略语料中**无自定义实现**（`grep PropertyNamingStrat|SNAKE_CASE` 于 `nop-core/src/main/java/io/nop/core/reflect/` 0 命中），故命名策略不单列方案——字段名 1:1 保留即可，语义损失为零。

### (b) XML：bean XML/xmeta → 事件流 + 声明式绑定

| 候选 | 思路 | 否决理由/采纳 |
| --- | --- | --- |
| B1 移植 `xml-mbt` pull parser 为唯一底座 | 直接采用社区 reader（已支持 namespace/DTD） | **否决为唯一底座**：本仓库证据仅收录在 `~/ai/moonbit/community/xml-mbt/`（json-xml guide §4），非本仓库验证资产；XNodeParser 的 looseMode 容错、`xml:space` 空白语义、`x:` 前缀约定均需在其上二次开发，事件模型不对齐（ pull 事件 → XNode 树仍要自写建树层）。[S] |
| B2 手写 XML 事件流 + XNode enum 树 + 声明式绑定（接 WI11 前端选型） | lexer/手写扫描 → `StartElement/Attr/Text/End` 事件流 → 建 `XNode` enum 树（json-xml guide §4 已给骨架：`Element(tag~, attrs~, children~) | Text`）；绑定层用 xdef/xmeta 描述驱动（WI7 注册表）将节点映射为 MoonBit struct | **采纳**：XNodeParser 本身就是自研手写扫描器（第 67 行 `extends AbstractCharReaderResourceParser`，非 StAX/SAX），手写事件流是同范式迁移；`x:` 前缀是字符串约定，事件流按前缀路由即可（INV-S4）；绑定层复用 WI7 元描述注册表，避免第二套反射。样例事件流骨架在 §5 代码示意。 |
| B3 完整 DOM API 移植 | 复刻 XNode 全部方法面（父指针、siblings、XPath、split/ext 子包） | **推迟（非否决）**：`XNode.java` 方法面大（含 `lang/xml/split`、`ext`、`jpath`），但多数是编辑器场景；配置消费只需树构建 + 读取。DOM 编辑能力随编辑器类 WI 立项再补，归置见 §6。 |

### (c) YAML / Excel / 其他格式

**YAML 子集 vs 降级**：YAML 是生产依赖（snakeyaml 直依赖 + `parseBeanFromYaml` + `.yaml` 扩展名平级路由），「降级 JSON-only」会破坏存量配置资源兼容，**否决降级**；「全量 YAML 1.2」在 MoonBit 生态无库对应物、自写成本失控（锚点/别名/多文档/任意标量标签），**否决全量**。采纳 **Y1 声明子集**：block mapping / block sequence / plain-scalar / 引号标量 / 注释跳过（`YamlParser.java` 第 60 行 `keepComment` 表明注释本身是可丢语义），显式排除锚点（`&`/`*`）、多文档（`---` 分隔的后续文档）、复杂键、tag 树——超范围输入报 `YamlUnsupported` checked error（INV-Y）。`CollectYamlJsonHandler.java` 已示范「YAML → JSON 事件」的等价输出路径，MoonBit 侧对齐「YAML 子集 → Json/Value」单转换即可。

**Excel**：完整 OOXML 栈（nop-excel 364 文件 + nop-ooxml 173 文件）远超模板填充场景所需；E1「最小模板 OOXML」仍要 zip 容器 + sharedStrings + sheet XML 三层解析，成本高且收益限于 xlsx 模板场景；**裁决 E2 推迟 + host 桥接**：MoonBit 侧只定义 `Workbook` 读写 trait（数据形状：sheet/row/cell + 类型标签），实现按后端落 host 适配（native C/JS 宿主库/服务端转换），模板引擎本身的占位符求值（`XLang` 表达式，WI11）与数据形状留在 MoonBit。这与盘点 N2「仅实现业务实际使用的 OOXML 子集，或经 host 侧转换」候选方向一致。[S]

**其他格式**：

| 格式 | 使用面（语料） | MoonBit 裁决 |
| --- | --- | --- |
| JSON | 全平台配置/DSL/delta（`JsonTool` 中心） | **P0**：`Value ⇄ Json` codec（§5 已验证） |
| XML/bean XML/xmeta | IoC bean、xmeta、DSL 资源（`XNodeParser`/`XRootNodeParser`） | **P0**：事件流 + XNode enum 树 + 声明式绑定（§5 骨架） |
| YAML | 配置资源平级扩展名（snakeyaml 生产依赖） | **P1**：声明子集（Y1），超范围显式报错 |
| Excel/OOXML | 导入解析 + 模板输出（nop-format） | **P1**：`Workbook` trait + host 桥接（E2），全量栈推迟 |
| proto | 语料 grep 无 protobuf 主源码依赖（`nop-kernel` main 0 命中） | **不移植**：无证据面，出现时按 host 桥接模式处理 |

### (d) VFS：分层 trait vs 单实现 + 路径前缀

| 候选 | 思路 | 否决理由/采纳 |
| --- | --- | --- |
| V1 分层 trait（`ResourceStore` trait + 多层组合 + delta 层 + 租户前缀） | trait `ResourceStore { get/children }`；`LayeredStore`（`List[ResourceStore]` 层序，对应 `MultiLayerResourceStore.java` 第 24 行）+ `DeltaStore`（`/_delta/<layerId>` 前缀路由，INV-R2）+ 租户显式前缀（INV-R3） | **采纳**：Java 侧本就是组合结构（IVirtualFileSystem :21 extends IResourceStore，in-memory 层 :38/:42），trait 分层是同构映射；路径归一化独立为纯函数（可单测，§5 [V]）。 |
| V2 单一实现 + 路径前缀硬编码 | 一个 `Vfs` struct 内部 if 前缀（`_delta/`、`tenant:`）分派 | **否决**：把层序/delta 语义压平成字符串 if 链，INV-R2 的「逐层尝试 + 命中即胜出」退化为实现细节，无法独立测试；新增后端（classpath/远端）要改单一实现。[U] |
| V3 全量移植（watch/refresh/history/namespace handler 全家桶） | 复刻 `IVirtualFileSystem` 全接口（`registerNamespaceHandler` :29、`IRefreshable`、`IResourceHistory`） | **推迟（非否决）**：watch/refresh 依赖宿主事件循环（各后端 IO 模型不同），属 host 适配层；核心查找/挂载/delta/租户语义先行（§5）。归置见 §6。 |

## 4. 推荐方案（可行性 / 优雅 / 效率）

**组合式结论**：JSON 走「`Value ⇄ Json` 通用 codec（A3 主路径）+ 热路径手写映射表（A2 补充）+ 多态标签编译期注册表（INV-S2）+ 显式宽松绑定开关（INV-S3）」；XML 走「手写事件流 → `XNode` enum 树 → xdef/xmeta 描述驱动的声明式绑定（B2，接 WI11/WI7）」；YAML 走「声明子集 → 同一 Json/Value 出口（Y1）」；Excel 走「`Workbook` trait + host 桥接（E2）」；VFS 走「`ResourceStore` trait 分层组合 + delta 前缀路由 + 显式租户前缀 + 纯函数路径归一化（V1）」。

**格式取舍表**（MoonBit 承载方式 + 语义损失清单）：

| 格式 | MoonBit 承载方式 | 语义损失清单（与 Java 侧对齐差异） |
| --- | --- | --- |
| JSON | `Json`（core）⇄ `Value`（WI8）互转 + 手写映射表热路径；错误 `JsonCodecError` suberror | ① `Json::Number` 为 Double + repr，repr 经文本往返丢失——整值回退为 `VInt`、非整值降级 `VStr` 文本承载（**非整数十进制精度损失**，完整精度待 WI8 `VDec` 接入，样例已实证 repr=None）；② derive(ToJson/FromJson) 不用于协议；③Jackson 流式 `IJsonHandler` 事件面折叠为一次性解析。 |
| XML | 手写事件流 → `XNode` enum 树（`Element{tag, attrs, children}` + 位置字段）→ 声明式绑定 | ① W3C namespace/DTD/CDATA 区分降级为文本+前缀约定（`x:` 本就是前缀约定，损失≈0）；② looseMode 容错规则需重定义（AI 生成容错属 Java 侧特化）；③ `xml:space` 空白保留策略显式选项化；④ DOM 编辑方法面（split/ext/jpath）推迟。 |
| YAML | 声明子集（block map/seq/标量/注释跳过）→ Json/Value 出口 | ① 锚点/别名、多文档、复杂键、tag 树不支持（显式报错）；② 注释不保留语义（Java 侧 keepComment 亦为可选）；③ 行号/列号定位粒度可能粗于 snakeyaml。 |
| Excel | `Workbook` trait（sheet/row/cell + 类型标签）+ host 桥接 | ① 全量 OOXML 特性（样式/公式/图表/打印）不在 trait 内；② xlsx 二进制读写依赖宿主能力，wasm 纯前端场景需 host JS 库；③ nop-ooxml 的 docx/pptx 生态同属推迟。 |
| VFS | `ResourceStore` trait + `LayeredStore`/`DeltaStore`/`InMemoryStore` 组合 + `normalize_path` 纯函数 + `/tenant:<id>/` 显式前缀 | ① watch/refresh/history 推迟到 host 适配层；② namespace handler 机制折叠为层构造参数；③ classpath 概念按后端退化（wasm 无 classpath，构造层显式传入）。 |

- **可行性**：全部构造落在 guide 记载集合内（`Json` enum 与工厂、`#derive(Eq, Debug)`、enum/suberror、`match` 穷尽、`Map`/`Array`、`Result` + `raise` checked error、`test` 块）；样例四后端全绿（§5 [V]）。
- **优雅**：错误类型结构化（`JsonCodecError`/`VfsError` 携带路径），VFS 路径语义是可独立单测的纯函数；delta/租户都是「前缀路由 + 层序查找」同一模式的实例，认知负担小。
- **效率**：`Value` 树一次物化（配置文件是冷数据，物化开销可接受）；手写映射表热路径避免逐字段动态查找；VFS 查找为 O(层数) 的 Map 命中，无锁需求（单任务作用域，接 WI9）。
- **取舍**：JSON 非整数值经 Double 载体（repr 不可依赖）是真实精度妥协，靠 WI8 `VDec` 接入闭环；XML/YAML/Excel 的「子集 + 显式报错」策略换取范围可控，超出子集的存量配置需要在移植盘点中显式登记（§7 R-2）。

## 5. MoonBit 代码（可编译则标 `[V]`）

推荐方案最小编译样例：**`Value` ↔ JSON 编解码往返**（含整值保真/非整值降级）+ **内存 VFS**（mount/resolve/read + `..` 归一化 + 租户前缀隔离）+ 内联测试。

scratch 包：`examples/prototypes/porting_verify/serialization/`（独立 moon 包，gitignore，不入库；`moon.mod` + `moon.pkg`（MoonML：`pkgtype(kind: "library")` + `import { "moonbitlang/core/json" @json }`）+ 单包 `serialization.mbt`）。

**验证命令与输出摘要**（2026-12-23 实跑）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/serialization
(repo root) moon test --target all -p examples/prototypes/porting_verify/serialization        # → Total tests: 10, passed: 10, failed: 0. [wasm] / [wasm-gc] / [js] / [native]
```

四后端（wasm/wasm-gc/js/native）全部 10/10 通过，无任何后端失败。[V]
**2026-12-26 迁移复跑（入库包实跑）**：`moon test --target all -p examples/prototypes/porting_verify/serialization` → 四后端各 9/9，exit 0；`moon check --deny-warn -p examples/prototypes/porting_verify/serialization` 0 告警。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；完整代码含内联测试 10 个见 scratch 文件）：

```moonbit
// 动态值模型（= WI8 Value enum 最小投影；VDec 精度语义属 WI8，此处不展开）
#derive(Debug)
pub(all) enum Value {
  VNull; VBool(Bool); VInt(Int64); VStr(String)
  VList(Array[Value]); VMap(Map[String, Value])
}

// Value → Json：整数走 repr 文本保真
pub fn Value::to_json(self : Value) -> Json {
  match self {
    VNull => Json::null()
    VBool(b) => Json::boolean(b)
    VInt(i) => Json::number(i.to_double(), repr=i.to_string())
    VStr(s) => Json::string(s)
    VList(xs) => { /* 逐元素 to_json → Json::array */ }
    VMap(m) => { /* 逐键值 to_json → Json::object */ }
  }
}

// Json → Value：repr 精确还原；@json.parse 不保留 repr（实测 repr=None），
// 整值 Double 回退 VInt（对齐 Jackson「整数字面量读成 Long」），非整值 VStr 文本承载（损失显式）
pub fn value_from_json(j : Json) -> Value {
  match j {
    Json::Number(d, repr~) => {
      let from_repr = match repr { Some(r) => int_from_repr(r), None => None }
      match from_repr {
        Some(i) => VInt(i)
        None => {
          let i = d.to_int64()
          if d.abs() < 9007199254740992.0 && i.to_double() == d { VInt(i) } else { VStr(d.to_string()) }
        }
      }
    }
    Json::Null => VNull
    Json::True => VBool(true)
    Json::False => VBool(false)
    Json::String(s) => VStr(s)
    Json::Array(xs) => { /* … */ }
    Json::Object(m) => { /* … */ }
  }
}

// 编解码错误（suberror 显式化，对齐 WI6 契约；@json.parse 的 ParseError 在入口包装）
#derive(Eq, Debug)
pub(all) suberror JsonCodecError { JsonDecodeFailed(String) }

pub fn value_from_json_text(text : String) -> Value raise JsonCodecError {
  let j = @json.parse(text) catch { parse_error => raise JsonDecodeFailed(parse_error.to_string()) }
  { value_from_json(j) }
}

// VFS 错误（路径语义违规显式分类）
#derive(Eq, Debug)
pub(all) suberror VfsError {
  VfsBadPath(String); VfsNotFound(String); VfsIsMount(String)
}

// 路径归一化纯函数：/ 前缀、解 . 与 ..、压缩重复分隔符；.. 越出根 = 显式错误（INV-R1）
pub fn normalize_path(path : String) -> String raise VfsError { /* 见 scratch */ }

// 内存分层 VFS：mount 写入；read 直查命中 → 否则归一化重试（层序查找语义）
pub struct InMemoryVfs { files : Map[String, String] }
pub fn InMemoryVfs::mount(self, path, content) -> Unit raise VfsError { /* … */ }
pub fn InMemoryVfs::read(self, path) -> String raise VfsError { /* … */ }

// 租户显式前缀（INV-R3，对应 ResourceTenantManager ThreadLocal 的显式化裁决）
pub fn tenant_path(tenant_id : String, path : String) -> String raise VfsError {
  "/tenant:" + tenant_id + normalize_path(path)
}
```

样例覆盖点：基础往返（嵌套 map/list/中文/emoji）、**100 组样例往返恒等**（INV-S1）、Int64 >2^32 精度保真、非整数值显式降级 `VStr`（§4 取舍表实证）、解码错误显式化（INV-S5）、路径归一化（`.`/`..`/重复分隔符，INV-R1）、`..` 越出根显式报错、mount/read 直查 + 归一化重试 + 覆盖写、租户前缀隔离（t1/t2/global 三层互不串扰，INV-R3）、VFS 错误结构化判别。scratch 实测获得的工具链事实（增量，接 WI11 记录）：`@json.parse` **不保留** `Json::Number` 的 `repr`（实测 `repr=None`）——文本级往返不能依赖 repr，须整值回退规则；`String` 判含子串是 `contains`（无 `contain`）、`Map` 判长用 `length()`（`size()` 已废弃）、`Result` 无 `is_ok/is_err` 方法（用 `match`）、`StringView` 无 `split`（先 `.to_owned()`）、`s[1:]` 切片返回 `StringView`、`Int::to_int64()` 替代 `Int64::from_int`。[V]

## 6. 验证计划与验收标准

**本 WI 可执行清单**（每条对应 §5 scratch 测试或机械命令）：

- A-1 JSON 往返恒等：100 组 `Value` 样例（嵌套 map/list、负数、>2^32 整数、中文/emoji、Bool/Null）`roundtrip_identity` 全真 → scratch 测试「100 sample roundtrip identity」+ `moon test --target all` 四后端。[V]
- A-2 整数精度保真：`VInt(4500000000)` 经文本往返仍 `VInt` 且值相等 → scratch 测试「int64 precision preserved」（INV-S1）。[V]
- A-3 非整值降级显式：`{"pi": 3.14}` 反序列化为 `VStr` 文本承载（不静默取整）→ scratch 测试「non-int number degrades explicitly」。[V]
- A-4 解码错误显式化：坏 JSON 报 `JsonDecodeFailed`，好 JSON 正常 → scratch 测试「decode error is explicit」（INV-S5）。[V]
- A-5 路径归一化：`/a/b/../c → /a/c`、`/a/./b//c → /a/b/c`、越出根 `VfsBadPath`、无 `/` 前缀拒绝 → scratch 测试「path normalization」「dotdot above root rejected」（INV-R1）。[V]
- A-6 mount/read 语义：直查命中、归一化重试命中、覆盖写胜出、未命中 `VfsNotFound` 携带归一化路径 → scratch 测试「mount and read semantics」。[V]
- A-7 租户隔离：`/tenant:t1//t2/根` 三路同路径内容互不串扰；`tenant_path` 对非法路径同样校验 → scratch 测试「tenant prefix isolation」（INV-R3）。[V]
- A-8 根工作区不回归：根目录 `moon check --deny-warn` 与 `moon test --target all` 复跑 exit 0（2026-12-23 实跑：check 0 告警；test wasm 32/32、wasm-gc 31/32+1 unsupported、js 34/34、native 31/33+2 unsupported——均为 WI9 已登记的 async 差异）。[V]

**P0/P1 原型归置（双分支写死，无 as-needed 残留）**：

- **分支一（推荐，建议 roadmap 增补原型 WI）**：在 M6 原型清单（WI26–WI32）基础上增补一个「config-format codec + delta VFS 原型」WI（建议编号 WI32.5 或顺延 WI33 前，`examples/prototypes/config_codec_vfs/`，deps: WI12）：把 §5 的 `Value ⇄ Json` codec + `InMemoryVfs` 扩展为含 delta 层（`/_delta/<layerId>` 前缀路由，INV-R2）与 YAML 子集解析的最小原型，验收项——(i) delta 三层覆盖顺序测试 ≥5 组；(ii) YAML 子集正/反例各 ≥10 条（正例与 JSON 出口对拍恒等，反例显式报错）；(iii) `moon check --deny-warn` + `moon test --target all` 四后端通过。理由：YAML 子集与 delta 层序是本 WI 未进样例的两个承重语义，进入生产前必须可运行验证；WI16 差分测试也需要 VFS 加载golden 向量。
- **分支二（若 roadmap 修订不采纳增补，推迟论证）**：以本 WI §5 scratch（已验证的四后端 10/10）+ WI8 `Value` scratch（数值面）+ WI11 前端 scratch（XML 事件流同范式的解析底座）三份已验证资产作为最小验证组合，全量 delta/YAML 原型推迟至 WI16（表达式编译器差分测试）立项时合入其测试基建（差分向量加载本身就需要 VFS）。推迟代价显式登记：delta 层序与 YAML 子集在获得可运行验证前保持 [U] 状态，任何消费 delta/YAML 的下游 WI（WI27 EQL 资源加载、WI29 delta merge 原型）不得声称该语义已验证。

**WI16/WI29 衔接**：本 WI 的 `Value ⇄ Json` codec 是差分测试向量加载与 delta merge 原型（WI29）的输入契约；VFS 路径归一化纯函数（`normalize_path`）应被两者直接复用，不得各自再实现路径语义。

## 7. 风险与未决点

- **R-1 JSON 非整数精度损失**：`@json.parse` 不保留 repr（§5 实测），非整数十进制（金额场景 `VDec`）在文本往返后降级为 `VStr` 文本承载。影响：配置中的非整数值消费需先经 WI8 `VDec` 解析路径；观察方式：WI8 `VDec` 接入后补差分用例（十进制字面量逐字符对拍）。[V]
- **R-2 YAML/Excel 子集边界的存量配置风险**：子集裁决意味着存量 `.yaml`（锚点/多文档）与复杂 xlsx 可能超范围。影响：移植期发现超范围文件需逐个登记转换；观察方式：移植盘点阶段统计语料 `.yaml`/`.xlsx` 资源清单（本 WI 未做全量统计，属语料只读约束下的后续工作）。[U]
- **R-3 delta 层序语义未进样例**：`DeltaResourceStore` 的逐层覆盖（第 37-38 行注释 + :139-142）在 §5 样例中只有单层 mount/read，多层覆盖顺序未可运行验证。影响：分支一原型（§6）落地前该语义保持 [U]；观察方式：§6 分支一验收项 (i)。[U]
- **R-4 watch/refresh 的宿主差异**：`IRefreshable`/watch 在 wasm/js/native 三后端事件模型不同，host 适配层设计未定。影响：依赖资源热更新的开发场景（`DevResourceNamespaceHandler`）MoonBit 侧暂无对应；观察方式：随 host FFI WI 立项裁决。[U]
- **R-5 上游工具链演进**：本次实测再捕获一批 API 废弃/缺失事实（repr 不保留、`contains`/`length()`/`to_int64()`、`Result` 无 `is_ok`）。影响：§5 代码片段需随版本复跑维护；观察方式：每次 WI 落盘后重跑 `moon check --deny-warn`。[V]

## 8. 证据

- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/JsonTool.java`（:32 `CFG_JSON_PARSE_IGNORE_UNKNOWN_PROP` 宽松绑定配置、:37 `public class JsonTool` 静态入口、:101 `parseBeanFromText`、:112 `parseBeanFromYaml`、:155/:168 `isJsonOrYamlFileExt`/`isYamlFileExt`）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/xml/json/XJsonHelper.java`（:13 `decodeJsonValue`、:26/:41 `decodeJsonValueLoc`/`encodeJsonValueLoc` 带 `ValueWithLocation` 定位）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/yaml/YamlParser.java`（:18-29 snakeyaml import、:38 `class YamlParser … implements IJsonParser`、:85 `new Yaml(loaderOptions)`）+ `/Users/abc/app/nop-entropy/nop-kernel/nop-core/pom.xml`（:56-57 snakeyaml 生产依赖）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/xml/parse/XNodeParser.java`（:67 类入口、:79/:581-585 `xml:space` 空白语义、:384-394 属性解析与节点回调）与同目录 `XRootNodeParser.java`（:21）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/xml/XNode.java`（:57-76 树模型、:174-175 `getNamespace(tagName)` 前缀路由）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xdsl/XDslKeys.java`（:20 `new XDslKeys("x")`）、同目录 `DslModelHelper.java`（:46-48 `x:schema` 元模型引入注释）、`XDslValidator.java`（:112/:263 按命名空间校验子节点）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/impl/BeanModelBuilder.java`（:23-24 Jackson 注解 import、:225 `JsonTypeInfo` 读取、:240 `JsonTypeName`）；多态注解使用点：`/Users/abc/app/nop-entropy/nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/OrmReferenceModel.java`、`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/dialect/model/ISqlFunctionModel.java`
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/IVirtualFileSystem.java`（:21 接口、:23 `getRawResource`、:29/:31 namespace handler、:38/:42 in-memory 层、:55 delta 层 id）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/store/`（`DefaultVirtualFileSystem.java` :37、`MultiLayerResourceStore.java` :23-24 层序结构、`DeltaResourceStore.java` :37-38 delta 路径解析顺序注释与 :139-142 `buildDeltaPath` 循环、`InMemoryResourceStore.java`）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/tenant/ResourceTenantManager.java`（:43 `implements ITenantResourceStoreSupplier`、:70 `ThreadLocal` 、:204 `getTenantResourceStore`）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/component/ResourceComponentManager.java`（:74 类入口、:330 `loadComponentModelByUrl`、:370 `loadComponentModel`——VFS 上的组件缓存/依赖加载面，接盘点 N1）
- `/Users/abc/app/nop-entropy/nop-format/nop-excel/src/main/java/io/nop/excel/imp/ImportExcelParser.java`（:56 类、:92 `parseFromWorkbook`）；`/Users/abc/app/nop-entropy/nop-format/nop-ooxml/`（`nop-ooxml-common/-docx/-markdown/-pptx/-xlsx` 五子模块，src 下 173 个 Java 文件）；`nop-excel` src 下 364 个 Java 文件
- 本仓库：`docs/moonbit-guide/02-language/strings-bytes-json-xml.md`（§3 Json enum/工厂/derive 不稳定、§4 XNode enum 骨架与 xml-mbt 参考）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D7/N1/N2/N3 行）、[03-value-and-numeric-model.md](03-value-and-numeric-model.md)（WI8 `Value`/`VDec`）、[06-language-frontend.md](06-language-frontend.md)（WI11 手写解析范式）、[02-no-reflection.md](02-no-reflection.md)（WI7 注册表——多态标签分派与声明式绑定的锚）
- 原型：`examples/prototypes/porting_verify/serialization/`（本仓库 worktree 内，独立 moon 包，2026-12-23 四后端 10/10 通过）
