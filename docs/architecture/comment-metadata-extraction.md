# MoonBit 注释元数据提取标准（doc-tag model + declaration-AST extractor）

> 影响面：文档生成、feature 登记、反射注册面的就地书写前端、特性清单审计 · 状态：原型已验证（WI40 原型 `src/doc_lexer|doc_ast|doc_meta` + `cmd/main doc-extract` 四后端单测与 e2e 断言通过；`.mbti` 校验通道对齐与 reflect_gen 消费集成留 WI41）
> 实现语言：MoonBit 本身（`moon run` 子命令 + 库包，四后端可测）
> 关联规范：`docs/architecture/reflection-metadata-codegen.md`（反射登记面；本文提取器是其可选元数据前端）；`docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`（手写 RD + 错误恢复范式，WI11）；语言构造依据 `docs/architecture/moonbit-dev-guide.md`、`docs/moonbit-guide/02-language/`
> 上位事实：MoonBit 编译器不公开注释附着 AST；`///` doc comment 只进文档面（moon doc），不进 `.mbti` 接口摘要——注释元数据只能由**自有提取器**从源码取得

## 1. 目标与定位

建立一套**用 MoonBit 实现**的标准机制，从 MoonBit 源码中提取注释元数据，形态对标 Javadoc/JSDoc 但可自定义扩展：

```moonbit
/// 计算阈值规则命中。
///
/// @param metric 指标名，不可为空
/// @throws EInvalidMetric metric 为空串时抛出
#custom.feature(id="voucher-balancing", owner="iot", since="2026Q1")
#custom.reflect(granularity="props")
pub fn eval_threshold(metric : String, row : Row) -> Bool raise EvalError { ... }
```

四段管线：**源码 → 声明面 AST（附注释与属性）→ 元数据模型（叙述标签 + `#custom.*` 属性值）→ 消费面**。三个明确不做的边界：

1. **不是完整 MoonBit AST**：编译器 AST 是内部实现且未公开 API；提取器只解析**声明面**（顶层声明全集：struct/enum/error/suberror/fn/trait/impl/type 三形态/let/const 的签名 + doc comment，见 §3），函数体经括号配对跳过。声明面足够承载全部元数据消费场景（签名、可见性、归属、注释）。
2. **不改变登记面事实源**（反射规范 INV-R2）：`reflect/*.yaml` 基线仍是反射登记契约；`#custom.*` 属性是**就地书写前端**，提取器把 `#custom.reflect` 属性物化为**专用生成文件** `<module>.docmeta.delta.reflect.yaml`（delta，作为生成物入 INV-R3 drift 清单、禁止手改；与基线键冲突即生成失败）——两条书写路径，一个事实源。
3. **不解析语义**：结构化元数据的解析与校验由注册的 AttrCodec 完成（§4.2），提取器只做词法/语法/附着，不做类型推断。

### 1.1 候选方案与取舍

| 候选 | 思路 | 结论 |
| --- | --- | --- |
| S1 复用编译器/工具链（moonc 内部 API / moon doc 输出） | 从编译器拿带注释的 AST | **否决**：moonc 无公开库 API；moon doc 输出面向文档渲染，tag 结构不可控且无自定义 codec 位；依赖编译器内部形态随版本漂移。 |
| S2 正则/行级文本扫描（不建 AST） | 直接对源码行匹配 `/// @tag` | **否决**：注释附着（归属哪个声明）必须知道声明边界；正则无法区分「注释在声明前」与「注释在上一函数体内」；后续消费面（`#custom.reflect` 校验成员存在性、`@param` 与签名对齐）需要声明信息。声明面 AST 是最薄的可行结构。 |
| S3 完整源码解析（复用 WI11 全文法路线） | 按语言前端规格解析全语法 | **否决（本期）**：表达式/语句/模式解析占全文法成本 90%+，元数据消费面用不到；声明面解析是它的真子集，表达式本体遇到即跳过。未来需要时升级路径开放（§7 R-4）。 |
| S4 注释内嵌 YAML/JSON 块（`/// ```yaml` fenced block） | 结构化元数据整块塞注释 | **否决**：结构化元数据已由 S5 的 `#custom.*` 官方属性文法承载（含列表参数），fenced block 无剩余消费场景；叙述标签固定集不需要多行结构块。 |
| S5 `#custom.*` 用户自定义属性 | 官方支持的源码级扩展元数据（`attributes.md`：`custom.` 前缀，编译器忽略，「can be used by external tools via parsing the source code」） | **采纳为唯一结构化元数据载体**：属性参数有官方文法（`expr \| ident=expr \| 列表`），编译器 syncheck 保证语法、moon fmt 托管、官方明文供外部工具消费；doc comment 退回纯叙述面（固定叙述标签，不设扩展点，见 §4 载体分工）。运行期反射官方明文不做（attributes.md 注记：designed not to support runtime reflection）；编译器 AST 面（`.mbti`、typedtree dump）实测均不承载元数据；`macro` 为保留关键字但 evolution/RFCs 现无提案；生态侧外部工具 AST 通道为官方 `moonbit-tree-sitter`。 |

**结论**：S1–S4 否决，S5 采纳为唯一结构化载体——即本方案的「声明面 AST + `#custom.*` 属性注册表 + 固定叙述标签」。

## 2. 约束与不变量

1. **INV-D1 附着确定性**：每个 doc comment 与 `#custom.*` 属性的归属声明由统一规则唯一判定——`///` 行连续累积为同一 doc 块（`////` 四个以上斜杠是普通行注释，见 §3）；**空行仍跟随 `///` 行时附着不变**（空行进 summary 续段）；**内置属性行（`#derive`/`#inline`/`#external`/`#cfg` 等）与 `///|` 分隔行视为附着中性行**（不脱离、内容不进元数据面）；**`#custom.*` 属性行进附着面**（解析为 `RawAttr` 挂到最近声明，与 doc comment 同一归属规则）；**空行后首次出现非注释 token 时判定一次声明头**：是声明头则 doc 块归属该声明，否则报 `EOrphanDoc`——声明头判定只发生在这一最终分支且被测试钉住。
2. **INV-D2 声明面完备**：提取器产出的 DeclAst 覆盖元数据消费所需的声明全集（名称、种类、`pub` 与否、字段/变体/参数签名面、span），缺声明种类必须在 AST enum 上穷尽处理（match 编译期检查）。
3. **INV-D3 扩展载体唯一**：结构化元数据的唯一扩展载体是官方 `#custom.*` 属性（S5）；本设计不新增任何 MoonBit 语法，doc 叙述标签是固定内置集、不是扩展点。非固定集的自造 `@tag` 与未注册的 `#custom.*` 属性都不静默丢弃，进诊断（strict 模式 fail，lenient 模式 warn）。
4. **INV-D4 属性注册显式**：`#custom.*` 的语义校验由注册的 `AttrCodec`（trait object，注册表 `Map[String, &AttrCodec]`；`pub(all) trait` 的可行性归 WI40 首项实测）完成——与反射规范同一「显式注册替代反射」范式；内置 codec（`#custom.feature`/`#custom.reflect`）由提取器包自带；未注册属性的通用文法解析不依赖注册表。
5. **INV-D5 诊断结构化且可定位**：词法/语法/附着/codec 四类错误均为带 span 的结构化值（`suberror`），收集不中断（对齐 WI11 INV-L4/L5 恢复范式）；`--deny-errors` 开关把 lenient 升级为 fail。
6. **INV-D6 提取器用 MoonBit 实现、四后端可测**：`moon check --deny-warn` + `moon test --target all` 通过；源码读取与文件遍历属宿主 I/O，核心（lex/parse/attach/tag-parse/codec）为纯函数、零 I/O，I/O 只在 CLI 壳。
7. **INV-D7 与反射规范对齐**：`#custom.reflect` 属性物化为 `reflect/*.yaml`（或其 delta）时，目标 schema 校验复用反射规范 INV-R4（pub-only、`.mbti` 对齐）；物化产物同样入 CI drift check（INV-R3）。

## 3. 声明面 AST（DeclAst）

```moonbit
// 声明种类（穷尽 match；INV-D2）
pub(all) enum Decl {
  StructDecl(StructDecl)      // name, is_pub, fields: Array[FieldDecl]
  EnumDecl(EnumDecl)          // name, is_pub, variants: Array[VariantDecl]
  ErrorDecl(ErrorDecl)        // error / suberror 声明（name, is_pub, 变体面）
  FnDecl(FnDecl)              // name, is_pub, params: Array[ParamDecl], ret: Option[String], raises: Option[String]（原文）
  TraitDecl(TraitDecl)        // name, is_pub, methods: Array[FnDecl]
  ImplDecl(ImplDecl)          // trait 名 + 目标类型
  TypeDecl(TypeDecl)          // type 三形态合一：kind ∈ alias | newtype | abstract
  ValueDecl(ValueDecl)        // 顶层 let 与 const 分 kind ∈ let | const
}

// 附着：注释按 INV-D1 规则挂到最近声明
pub(all) struct DocumentedDecl {
  decl : Decl
  doc : DocComment          // 未附着的声明 doc 为空块
  attrs : Array[RawAttr]    // 附着的 #custom.* 属性（内置属性不进此面）
  span : Span               // 起止行列，供诊断与归属审计
}

pub(all) struct RawAttr {
  name : String             // custom. 前缀后的名（如 feature）
  args : Array[AttrArg]     // 按官方属性参数文法解析：expr | ident=expr | 列表
  span : Span
}

pub(all) struct DocComment {
  summary : String                       // 首段自由文本（到第一个 @tag 前）
  tags : Array[RawTag]                   // @name + 原始 body（未解析）
}

pub(all) struct RawTag { name : String, body : String, span : Span }
```

解析策略（复用 WI11 范式）：手写 lexer（处理嵌套块注释 `/* /* */ */`、字符串/char 字面量内假括号与假注释、`///` 与 `////` 区分——4 个以上斜杠是普通行注释）→ 声明层递归下降（识别声明关键字与签名头，进入 `{` 后按括号深度跳过函数体；`(`/`[` 嵌套深度单独计数）→ 属性解析（`#custom.*` 按官方属性参数文法解析为 `RawAttr`；内置属性仅识别为附着中性行，不进元数据面）→ 附着（见 INV-D1）。

**排除清单**（显式不提取）：`moon.pkg`/`moon.mod` 包级与模块级配置（非源码声明）；`import` 行；函数体内部的一切局部项；`test` 块（其注释面向测试叙事，不进元数据面——后续如有需要再立项）。顶层声明关键字全集以现行语法为准：`struct`/`enum`/`error`/`suberror`/`fn`/`trait`/`impl`/`type`（alias|newtype|abstract）/`let`/`const`。

## 4. 元数据模型与扩展机制（载体分工裁决）

**载体分工（唯一裁决，不搞双扩展机制）**：

| 载体 | 承载内容 | 扩展性 |
| --- | --- | --- |
| `#custom.*` 属性 | **一切结构化/机器消费元数据**（feature 登记、reflect 提示、audit 标记……全部扩展点） | 扩展机制 = 属性名注册表；语法由编译器 syncheck 保证，提取器只做语义校验 |
| `///` doc comment | 纯叙述面：summary + 固定内置叙述标签（`@param`/`@returns`/`@throws`/`@deprecated`），面向文档生成 | **不扩展**——自由文本不需要 codec，自定义叙述标签不设 |

理由：属性语法被编译器校验（写错编译期报错）、结构化文法官方给定、moon fmt 托管、官方明文供外部工具消费；doc 标签的强项只在叙述 prose。让 doc tag 承担结构化扩展是此前设计的过度复杂点（自造 body 方言 + 双载体分派裁决），本版裁撤。

### 4.1 doc 叙述标签（固定内置集）

```
doc      := summary_block narrative_tag*
tag_line := (缩进) '@' tagname body?        // 行首（允许缩进）'@' 且 '@' 后匹配 tagname 文法才算 tag 行；
                                           // 行中 '@' 不算 tag，按正文处理
tagname  := 'param' | 'returns' | 'throws' | 'deprecated'    // 固定集，无 ns:tag 扩展
```

- body 起于 tag 行非空后缀，**终止于下一 tag 行、空行或 doc 块结束**；空行后的正文行回到 summary 续段。
- `@param name 描述…` 的 name 与声明签名对齐校验（INV-D2 签名面）；非固定集的 `@tag` 一律报 `EUnknownTag`（不再有注册扩展通道，strict/lenient 只影响是否致命）。
- summary_block = 首个 tag 行之前的全部正文段（含脱离规则下空行后的续段）。
- 正文格式约定：`summary` 与 tag body 按**不透明自由文本**进入元数据模型（提取器不解析正文语法）；消费面（文档生成）按 **CommonMark 子集**渲染（段落/列表/fenced code/行内 code），禁用 HTML 标签——与 moon doc 对 `///` 的 Markdown 渲染对齐，避免 Javadoc 式 HTML 包袱与 Python docstring 式方言分裂。

### 4.2 `#custom.*` 属性注册表（唯一扩展机制）

```moonbit
// 统一值模型：属性参数按官方文法解析后全部映射为该 enum（消费面向值模型，新增属性不改消费面代码）
pub(all) enum MetadataValue {
  MStr(String)
  MList(Array[MetadataValue])
  MMap(Map[String, MetadataValue])      // 键值/嵌套统一走 map
}

pub trait AttrCodec {
  parse(self, args : Array[AttrArg], span : Span) -> MetadataValue raise DocMetaError
}

// 内置 codec（提取器包自带）
//   #custom.feature  : MMap{ id, owner?, since?, notes? }
//   #custom.reflect  : MMap{ granularity, members? }（受限子集，见下）

// 自定义扩展 = 宿主代码注册（编译期静态，无运行期反射）；未注册的 #custom.* 属性
// 仍被通用文法解析为 MetadataValue（lenient 模式 warn，strict 模式 fail）
fn install_custom(reg : AttrRegistry) {
  reg.put("audit:requires", AuditRequiresCodec)   // 例：合规标签
}
```

**`#custom.reflect` 的 schema 子集（写死）**：属性只表达反射规范登记面的**受限子集**——类型级 `reflect: props|full` 与 props 的 `access: read`（只读暴露）；`write/read_write`、`methods`、`constructor/inject`、`functions` 的 `as/namespace/arity/raises`、delta `after:` 链**不在属性语法内**，仍在 `reflect/*.yaml` 基线/delta 手写。理由：属性是单行书写，承载不了装配声明；把能写错的复杂面留在有 schema 校验的 yaml 里。

**物化规则（漂移裁决）**：`#custom.reflect` 提取产物写入专用生成文件 `<module>.docmeta.delta.reflect.yaml`——它是**生成物**，入反射规范 INV-R3 的 drift 清单、禁止手改；与 yaml 基线**键冲突即生成失败**（同键只允许一处书写），无冲突则作为 delta 参与 `after:` 链之首（省略 `after:` 的首 delta 位）——若手写 delta 已存在省略 `after:` 的首 delta，首位的全局唯一性（INV-R5）被破坏，物化同样生成失败，由作者改用手写 delta 补 `after:` 或删除重复面。

物化产物由 `reflect_gen` 经 `--delta` 参数消费：格式适配（`key` → `types.<key>.reflect`，`access: read` 经 `.mbti` pub 面展开到该类型全部 pub prop）后按省略 `after:` 的首 delta 位并入 INV-R5 合并；条目中多次 `#custom.reflect` 登记物化为**同一**产物的多个键，首 delta 位由产物整体占据一次。

### 4.3 诊断

```moonbit
pub(all) suberror DocMetaError {
  EUnknownTag(name~ : String, span~ : Span)          // 叙述固定集之外的自造 @tag
  EUnknownAttr(name~ : String, span~ : Span)         // 未注册的 #custom.* 属性（lenient warn / strict fail）
  EBadAttr(name~ : String, span~ : Span, reason~ : String) // 属性语义校验拒绝（codec 层；文法层由编译器保证）
  EOrphanDoc(span~ : Span)                           // doc 块未附着任何声明
  ESignatureMismatch(tag~ : String, detail~ : String) // 如 @param 名不在签名中
  ESkipRegion(span~ : Span, reason~ : String)        // 声明识别失败区域整体报告（§7 R-2）
}
```

strict/lenient 由 CLI 开关控制（INV-D5）；`#custom.reflect` 的成员校验（成员存在、pub）复用反射规范 INV-R4 的 `.mbti` 通道。

## 5. 管线与包形态

```
src/doc_lexer/    手写 lexer（嵌套注释/字符串/char 字面量；纯函数）
src/doc_ast/      声明面 RD parser + 附着 + DeclAst/DocComment/RawTag 模型
src/doc_meta/     叙述标签解析 + AttrCodec trait + 内置 codec + AttrRegistry + 诊断
cmd/main          CLI 子命令 doc-extract（moon run cmd/main -- doc-extract <paths>）：读文件/写产物/开关
消费面（宿主）    文档生成 · feature 清单报告 · #custom.reflect → <module>.docmeta.delta.reflect.yaml 物化（接既有 reflect_gen）
```

- 核心四包纯函数、零 I/O（INV-D6），四后端同一行为；CLI 壳在 native/js 后端跑（文件 I/O 形态按后端适配，wasm 后端仅测核心包）。
- 测试向量：注释附着边界（空行脱离、`////` 非 doc、字符串内 `//`）、嵌套块注释、叙述标签语法（续行、重复累积）、`#custom.*` 属性解析与 codec 正反例、`@param` 签名对齐、`#custom.reflect` 物化产物与 yaml schema 一致性。
- 消费集成次序：feature 清单报告最先（只读、无耦合）→ 文档生成 → `#custom.reflect` 物化（依赖反射规范 WI37 的生成器就绪）。

## 6. 验收标准

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | 附着规则钉死：空行续段 summary/空行脱离、`////` 非 doc/`///\|` 中性行/`#` 属性行穿越/孤儿 doc 诊断，四后端一致 | `doc_ast` 单测（边界向量 ≥6，含空行后续段向量） |
| A-2 | 声明面完备：八类 Decl 全提取（含 error/suberror、type 三形态、顶层 let/const），字段/参数/`pub`/raises 原文/span 正确；函数体/嵌套块注释/字符串内假 token 不干扰 | `doc_ast` 单测（构造含陷阱的样例源码） |
| A-3 | 叙述标签语法：续行、重复累积、固定集之外自造 @tag 进诊断（strict fail / lenient warn）；未注册 `#custom.*` 属性同规则 | `doc_meta` 单测 |
| A-4 | 内置 AttrCodec 全部可用且拒绝语义违规；自定义 codec（测试内注册）产出正确 `MetadataValue`；`#custom.*` 属性解析与附着全链 | `doc_meta` 单测（正反例 ≥5，含未注册属性 lenient/strict 双模式） |
| A-5 | `@param` 与签名对齐校验、`#custom.reflect` 目标 schema 校验（pub-only）生效 | 集成单测（负例 ≥2） |
| A-6 | 端到端：CLI 对样例目录产出 feature 清单 + `#custom.reflect` 物化 yaml，yaml 过反射规范 schema 校验 | `moon run cmd/main -- doc-extract examples/prototypes/doc_meta/fixtures` + 产物断言 |
| A-7 | 工具链门禁 | `moon check --deny-warn` 0 告警 + `moon test --target all`（核心包四后端全绿） |
| A-8 | 文档门禁 | `check-doc-references`/`check-doc-timeliness` exit 0 + `check-docs-garbled --blocking` exit 0 |

## 7. 风险与未决点

- **R-1 官方结构化输出通道演进**：官方若提供结构化元数据输出（moon doc 结构化输出 / 编译器 AST API 携带属性与注释），提取器的入口层可被替代；防护是管线分层（lexer/AST/模型/codec 各自独立），替代只发生在入口层。
- **R-2 声明边界误判**：非常规源码（顶层 `if`? 宏展开前文本、`priv` 修饰组合）可能让声明识别失手；防护是失手不崩溃——识别失败的区域整体记为 `ESkipRegion` 诊断，其前注释按孤儿 doc 报告，宁可多报不可错附。
- **R-3 属性语义校验的发散**：每个 AttrCodec 自带语义规则会随属性数量增长；约束是内置 codec 只覆盖 `#custom.feature`/`#custom.reflect`，未注册属性的通用文法解析（MetadataValue 映射）始终可用且不阻塞 lenient 消费，发散在 registry 层可见。
- **R-4 升级到完整 AST 的路径**：若未来需要类型级消费（跨文件类型解析、泛型实例化），声明面 AST 是完整文法路线（WI11 规格）的真子集，parser 可渐进扩展，模型层（DocComment/AttrCodec）不变。
- **R-5 与 IDE/moon fmt 的顺序耦合**：`moon fmt` 改写注释缩进可能移动附着边界；约定提取器以 fmt 后形态为输入（同反射规范 R-4 的基准约定）。
