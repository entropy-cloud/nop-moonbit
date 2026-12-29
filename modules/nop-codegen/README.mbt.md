// nop-codegen

`entropy-cloud/nop-codegen` 是 nop 平台 MoonBit 移植的模型驱动代码生成
module（模型→代码，输出目标可插拔；moon.work 第 20 member）。

上游来源：`nop-kernel/nop-codegen/src/main/java/io/nop/codegen/`（只读探针
逐文件核实；探针时点 worktree `nop-entropy-master` HEAD =
`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）——根面
`XCodeGenerator/CodeGenConstants/CodeGenErrors/CodeGenConfigs` +
`task/{CodeGenTask,CodeGenTracer,GenAopProxy}` + `common/{AbstractGenCode,
CodeBlock,CodeVisibility,MethodBlock,MethodArgBlock}` + `antlr/
AntlrParserConfig` + `initialize/{CodeGenAfterInitialization,
CodeGenCoreInitializer}` + `java/{GenJava,ImportClassBlock,StaticImportBlock}`
+ `js/GenJs` + `maven/`（MavenModelHelper + model 四文件 + parse 三文件）+
`graalvm/`（11 文件）+ `utils/{ClassRenamer,FormatHelper}` + `vue/
XplToVueTransformer`（共 41 文件）；模板执行生成基座
`nop-kernel/nop-core/src/main/java/io/nop/core/resource/tpl/
TemplateFileGenerator.java`（+ `ITemplateLoader`）。**锚点重正（Draft
Review 约束①）**：上游 `CodeGenTask.java` = Maven/ant 薄包装（main +
CoreInitialization 装配）**非编排器、不映射**；生成编排面实为
`XCodeGenerator extends TemplateFileGenerator`（targetRootPath /
content cache / forceOverride / ITemplateLoader 四要素）；
`AbstractGenCode` = method-block 去重 helper，属 Deferred 语法生成器族
不映射（随 GenJava/GenJs 降级声明）。

## 包布局（`source = "src"`）

- `task`（`entropy-cloud/nop-codegen/task`）：INV-T1——`OutputTarget`
  契约（`write(path, content)`；`InMemoryOutputTarget` 内存实现 + 写出
  日志、`FnOutputTarget` 注入 stub）+ `TemplateLoader` 装载契约（上游
  ITemplateLoader 文本投影；`MapTemplateLoader`/`FnTemplateLoader`）+
  `GenTask`（targetRootPath + forceOverride + content cache 容器）+
  `generate` 编排（装载→渲染→targetRootPath 前缀→cache 判定→写出，
  GenReport written/skipped）+ `CodeGenError` 四分类 suberror。
- `render`（`entropy-cloud/nop-codegen/render`）：INV-R1/R2——
  `TemplateRenderer` 注入契约（XPL 到来前的模板执行点，WI15 换装）+
  内置 `MinimalRenderer` 降级缺省实现，语义钉定（Draft Review 约束②）：
  `{{var}}` 无转义直出 / `{{#each x}}` 可嵌套 + 内层同名遮蔽（元素为
  VMap 时键值并入内层作用域）/ `{{#if}}-else` falsy = None/空串/空列表/
  0（含小数零）/false / 未知变量空串宽松缺省 + `strict` 开关 raise /
  `\{{` 转义字面 `{{` / 语法面 fail-loud / 非标量直出 RUnsupported。
- `gen`（`entropy-cloud/nop-codegen/gen`）：INV-E1——最小实体骨架生成器
  示例面：XNode 模型（nop-serialization `xnode_from_text`）→ 打包最小
  实体 xdef 经 nop-xdefs `parse_definition`+`compile`+`validate_instance`
  schema 校验（绑定③三 import 真实接线，moon.mod 另列 nop-validate 为
  ValidationCollector 承载所需）→ 注入 `TemplateRenderer` 渲染 →
  `task.generate` 编排写出 MoonBit struct 骨架文本（字段/props/new）；
  端到端测试含换装演示（stub renderer → 输出形随渲染器变化）。

- `contract`（`entropy-cloud/nop-codegen/contract`）：WI5
  （nop-model-compat 2026-12-29-9300）八家族外部生成物契约向量面——实体
  （字段集/std-type 映射 + `_gen` JavaBean 可观察产出形）、DAO（Mapper 接口
  face + `_dao.beans.xml` shape）、xmeta（静态 xmeta 生成 shape + `_` delta
  伴生）、xbiz（wire nop-biz-model corpus 912 投影 + inventory sha256 逐位
  守卫）、API（wire nop-rpc-model corpus 4 ApiModel 操作投影 + ApiSpiFace
  模板落位面）、REST crud（`{Simple}Api.java` + Input/OutputBean shape）、
  DDL（wire nop-orm-model 封闭方言词表 21 + 双方言 CREATE TABLE 形）、
  GraphQL 形（投影级契约 face——上游 schema 无静态模板、由 nop-graphql-core
  运行时从 xmeta/xbiz 构建，故只钉 xbiz action→Query/Mutation/内部注册分类
  + 实体字段→GraphQL 标量映射派生形）。全家族契约 face 派生自已交付投影面 +
  inventory 钉定摘要（`nop-builtin-models.json` 11008 items / asset-java 394
  / pin `5b0e96ca…`），`EXPECTED_*` 冻结常量 fail-closed 计数守卫 + 篡改探针
  （digest 不符即红 + 模板缺失/越级路径 fail-closed）；零实时再生 Java 源码级
  产物，suite 零触碰。

依赖方向：`task` → `render` + nop-core（Value scope 域）；`render` →
nop-core（Value）；`gen` → `task` + `render` + nop-serialization（XNode
模型解析入口）+ nop-xdefs（schema 校验）+ nop-validate（collect-all）。
`contract`（仅测试面）→ `gen` + `task` + `render` + nop-orm-model
（model/ddl 投影）+ nop-rpc-model（ApiModel/SPI face + sha256 守卫）+
nop-biz-model（xbiz corpus/投影）+ nop-core（Value scope 域）。四后端可用。

## 保真/降级表（上游 codegen 面逐项 owner 归属）

| 面 | 上游机制 | 本 module 归属 | 判定 |
| --- | --- | --- | --- |
| 生成编排（targetRootPath/content cache/forceOverride/ITemplateLoader） | `XCodeGenerator extends TemplateFileGenerator`（isAllowWrite/isNotChange/updateCachedText 面） | `task` 契约 + `generate` 编排全保真（绝对路径直通/相对拼接；同文本跳写；forceOverride 强制写出） | ✅ 本期落地面 |
| Maven/ant 包装 | `task/CodeGenTask.java`（main + CoreInitialization） | **不映射**——薄包装非编排器（Draft Review 约束①重正） | ⬇ 宿主面（不映射） |
| 模板执行 | `.xgen` = XplModel + `xpl.invoke(IEvalScope)`（XPL/WI15 面） | 注入 `TemplateRenderer` 契约承载执行点；内置 `MinimalRenderer` 为降级缺省（语义钉定非 XPL 语法）；WI15 对接后换装 | ✅ 注入契约 / ⬇ XPL 降级 |
| `{varName}` 目录循环/codeGenLoop | NestedLoop + `TemplateGenPath` 目录名变量循环 | **不落**——目录级循环展开属模板引擎/嵌套循环族 = Deferred（计划裁决行） | ⬇ Deferred |
| `AbstractGenCode` method-block 去重 | `common/AbstractGenCode.java`（makeMethod/genVar 冲突面） | **不落**——Deferred，随语法生成器族（计划裁决） | ⬇ Deferred |
| GenJava/GenJs 语法级生成器 | `java/GenJava.java` + `js/GenJs.java`（+ Import/StaticImportBlock） | **不落**——Java/JS 语法面 = Java 生态宿主降级（计划裁决行） | ⬇ 宿主降级 |
| Pom/Maven 模型族 | `maven/`（model 四 + parse 三 + MavenModelHelper） | **不落**——Maven 面 = 宿主降级（计划裁决行） | ⬇ 宿主降级 |
| AOP 代理生成 | `task/GenAopProxy.java` | **不落**——宿主/Java 生态面降级 | ⬇ 宿主降级 |
| GraalVM config 生成 | `graalvm/`（11 文件 Reflect/Proxy/Resource/Bundle） | **不落**——宿主/Java 生态面降级 | ⬇ 宿主降级 |
| ClassRenamer/FormatHelper | `utils/`（类改名 + 格式化） | **不落**——宿主/Java 生态面降级 | ⬇ 宿主降级 |
| 增量生成/依赖跟踪 | dependencyManager（runWhenDependsChanged 面） | **不落**——增量生成 = 后续 WI（计划裁决行）；本期 content cache 已承载同文本跳写 | ⬇ Deferred |
| 保留层合并（customization） | `_gen/` 目录 + XGEN 前缀 + 覆盖头标记族 | **不落**——保留层合并算法 = 后续 WI | ⬇ Deferred |
| 空文件自动删除/autoFormat/normalizeText | `renderTemplate` removeEmpty + json/xml 格式化面 | **不落**——文本后处理族 = 宿主面（渲染器换装后随 XPL 面评估） | ⬇ Deferred |
| vue/XplToVueTransformer、AntlrParserConfig、CodeGenTracer、initializer 装配 | `vue/`、`antlr/`、`task/CodeGenTracer`、`initialize/` | **不落**——各 owner 对接面（xpl/vue/宿主运行时） | ⬇ Deferred/宿主降级 |
| gen 示例（模型→骨架） | 上游 orm/api 模型经 xgen 模板产 Java 骨架（guide §5「模型→MoonBit 代码生成器骨架」） | `gen` 最小实体骨架：XNode 模型 + nop-xdefs 校验 + 渲染 → MoonBit struct 骨架（最小落地证明 task/render 契约可用） | ✅ 最小落地（示例面） |
| 外部生成物契约对账（八家族） | `XCodeGenerator` + per-family `.xgen` 模板（orm-entity `_gen`/DAO Mapper+`_dao.beans.xml`/xmeta/xbiz/api/crud-api/DDL `DdlSqlCreator`+deploy-sql；GraphQL schema 无静态模板=运行时构建） | `contract` 契约向量：投影级 contract face（自持 fixture 模板经 `task.generate` 产出形断言 + wire nop-orm-model/nop-rpc-model/nop-biz-model 已交付投影 + inventory 钉定摘要 + `EXPECTED_*` fail-closed + 篡改探针）；不实时再生 Java 源码级产物 | ✅ WI5 契约 face（2026-12-29-9300） |

## 教义核查清单（复审用）

- 三 import 真实使用（绑定③）：nop-serialization = gen 模型 XNode 解析
  入口（`xnode_from_text`）；nop-xdefs = gen schema 校验
  （parse_definition/compile/validate_instance）；nop-core = render/task
  Value scope 域（另 moon.mod 补列 nop-validate = ValidationCollector
  承载所需，labeled 增列声明）。
- 渲染语义钉定（约束②）逐项测试在案：直出/宽松+strict/each 遮蔽/falsy
  五族/`{{` 转义/语法 fail-loud/非标量 unsupported。
- `CodeGenTask.java` 不映射、`AbstractGenCode` 不映射（约束①重正）：
  README 锚点节 + 降级表行钉定。
- 换装点证明：stub renderer 注入 → 输出形变化（render/gen 测试在案）。

## 验证基线（探针 commit 钉，ISS-0045）

- 上游只读探针：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  （HEAD `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，2026-12-28 探针时点；
  TemplateFileGenerator 位于 nop-core 同 worktree）。
- 本 module 门禁：`moon check --deny-warn` / `--target all` / `moon fmt
  --check` / `moon test --target all` 全绿（测试计数见 plan Execution
  回执行）。
