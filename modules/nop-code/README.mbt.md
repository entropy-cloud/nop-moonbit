# nop-code

`entropy-cloud/nop-code` 是 nop 平台 MoonBit 移植的多语言代码索引/执行流/图分析 module 的 **WI5 封闭子集**：XLang **表达式级**单元索引（A2 封闭模型 Unit/Symbol/Ref/CallEdge）+ 调用图/死代码判定（A3 = nop-graph 复用 + 合成补集）。moon.work 第 32 member。

## Derivation 声明

上游 `nop-entropy-wt/nop-entropy-master` 的 `nop-code/`（17 子模块）= **索引模型的结构参照**（`CodeUnresolvedRef` 未解析引用形状、`CodeSymbolKind` kind 枚举的最小投影思想）；**算法面 = nop-graph 既有实现复用 + 死代码补集合成**，零 Java 转写。上游 `DeadCodeDetector` 的 Spring 注解/装饰器入口启发、nop-code-flow 的 `ExecutionFlow`/`FlowDetector` 流敏感分析 = 降级/不在子集（见降级表）。

## 上游来源（只读探针，path@commit，ISS-0045 形）

`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-code/`（pin 实测为 HEAD `43705cac5a9a354e85f624d768383ad0963a66ac` 祖先）：

- `nop-code-api/`：`CodeSymbolKind`/`CodeUnresolvedRef` 等 symbol/ref 契约形状参照（93 java）。
- `nop-code-core/`：`DeadCodeDetector` 入口集/可达性补集结构参照（121 java）。
- `nop-code-flow/`：`ExecutionFlow`/`FlowDetector` 流敏感面 = **不在子集**（18 java）。
- `lang-java`(19)/`lang-typescript`(13)/`lang-go`(10)/`lang-csharp`(10)/`lang-python`(10)/`lang-rust`(9)：非 XLang 适配器 = **全部降级**（计数口径 `find <sub> -name '*.java' -not -path '*/target/*' | wc -l`）。
- `codegen/cli/dao/meta/service/web/app`：宿主/生成面，不在索引/图分析子集。

## A1 语言适配器（偏差面）

适配器锚 = `modules/nop-xpl::parse_expr_text` → `@nop-xlang.Expr`（`pub(all)` 13 构造子封闭集，表达式级——无函数/类定义）。**偏差（裁决回退条款启用）**：nop-xpl 表达式文法无调用产生式（`ECall` 不可达）→ `index::parse_call_expr` 启用最小调用层回退：调用点改写为保留前缀占位符（`__nopcode_call_N`）→ 改写文本整体委托 nop-xpl 解析（字面量/运算符/成员链/括号零重写）→ 结构回填占位 `EVar` 为 `ECall`。nop-xpl 消费面保持（全部非调用解析委托）。

## 包布局（`source = "src"`）

- `index`（`entropy-cloud/nop-code/index`）：INV-I1~I3——A2 封闭索引模型 + A1 适配器 + `CodeError`（EDuplicateUnit/EUnknownUnit）。详见包 README。
- `analysis`（`entropy-cloud/nop-code/analysis`）：INV-N1~N7——调用图构建（`@core.InMemoryGraph`，`edge_type="calls"`）、显式入口集 BFS 可达性（`@algo.traverse_with_depth`）、死代码 = 补集、SCC 环报告/拓扑调用序。详见包 README。

## A4 保真 / 降级表（裁决封闭清单逐项）

| 上游 nop-code 面 | 本 module 形态 | 判定 |
| --- | --- | --- |
| 6 个 lang-* 适配器（java/ts/go/csharp/python/rust） | 单一 XLang 表达式适配器（A1）；其余语言全部不在子集 | ⬇ 降级声明 |
| 类/函数/字段级符号 kind（CLASS/METHOD/FIELD 等 19+ kind） | kind 封闭枚举 = CallTarget/Variable/Member/Unit（最小投影）；**表达式级单元**（Expr 无函数/类定义） | ⬇ 降级声明 |
| 源码 span/行列 | Expr 无源码位置 → 无 span，显式降级 | ⬇ 降级声明 |
| 增量/变更分析（`ChangeAnalyzer`/diff） | 不落 | ⬇ 降级声明 |
| 流敏感分析 + 框架入口启发（nop-code-flow 全家族；`DeadCodeDetector` Spring 注解/装饰器入口模式） | 死代码 = 显式入口单元集合的不可达补集；入口由调用方显式给入 | ⬇ 降级声明 |
| 文件系统扫描 / CLI | 宿主面，不落 | ❌ 宿主 |
| 字节码分析 | 不落（nop-bytecode 域低优先） | ⬇ 降级声明 |
| IDE/LSP 级索引、持久 scope 表 | 不落（最小即建即弃作用域面） | ⬇ Deferred |

**依赖披露**：权威对账点 = `docs/architecture/nop-moonbit-module-map.md` §6.7 nop-code 行标注（WI26 声明未消费口径）。落地形态：`nop-core` 为 moon.mod 声明导入、包级零消费；`nop-xlang`（Expr AST 面）、`nop-xpl/parse`（解析面）、`nop-graph/{core,algo}`（图与算法面）为实消费。

**遮蔽面注记**：`Expr` 13 构造子封闭集无 let 类绑定构造 → 变量遮蔽不可行使；全部 `EVar` 为自由变量引用（`resolved=true`，对齐 nop-xlang eval 的 Env 自由变量语义）——A2「最小作用域」落为即建即弃、不建持久 scope 表。

## 测试

15（index 6 + analysis 9）：多单元调用链精确符号/引用/边集、成员链、字面量/逻辑构造子零符号、调用层回退适配器（嵌套/多参/字符串参/成员链调用）、EDuplicateUnit、未知 callee resolved=false、调用图 edge_type=calls 与 unresolved 边不入图、三单元链/孤儿/空入口/环/菱形/深度层/未知入口 fail-loud。

## 验证基线

workspace 四后端 `moon test --target all` 不回退（WI4 基线 1140/1101=1097+4/1103/1145=1143+2 → 本 WI 1155/1116=1112+4/1118/1160=1158+2，各后端 +15 uniform）；`moon check --deny-warn`（含 `--target all`）、`moon fmt --check`、`moon info` 零 diff。验证命令见 `docs/context/project-context.md`。
