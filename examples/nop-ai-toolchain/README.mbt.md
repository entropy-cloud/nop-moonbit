# nop-ai-toolchain-example — 工具链竖切片样例（M3-WI7）

工具链家族的单样例集成：**离线链路 code → jq → ai**——XLang 表达式文本经
nop-code 索引（CodeUnit/Symbol/CallEdge）→ nop-code analysis（可达/死单元/环）
→ 统计投影为 JSON（nop-serialization json 值域）→ nop-jq 真查询（过滤/计数/
分组）→ 查询结果注入 nop-ai 契约模型（AgentPlan validate + InMemoryVectorStore
用索引统计向量检索），附 nop-codec CRC32 与 nop-http 上传 header 组装两路
独立冒烟——全链零宿主依赖、单一样例内可运行可断言。

## 模块形态（standalone）

本目录是**独立嵌套 moon module**（`entropy-cloud/nop-ai-toolchain-example`），
**不入根 moon.work**——根 `moon` 命令跳过它（与 examples/nop-kernel、
examples/registry、examples/audit_probes 同形隔离），全树四后端测试计数零变化
（1200/1161=1157+4/1163/1205=1203+2 standalone 形不变）；验证走成员级门禁，
在本目录执行：

```bash
export PATH="$HOME/.moon/bin:$PATH"
cd examples/nop-ai-toolchain
moon check --deny-warn && moon test --target all
```

依赖解析：entropy-cloud 各 module 尚未发布到 mooncakes registry，故本模块自带
嵌套 `moon.work`，以 `../../modules/` up-tree 相对路径把兄弟 module 列为本地
member——工作区构建忽略 `@version` 用本地源码（§4.3 钉形先例）；根 moon.work
与根 moon.mod 零触碰。

## 组装叙事（code 索引 → jq 转换 → ai 契约模型）

- **① code 索引**：四段内置 XLang 表达式文本（unit id = 可调用名，使
  `finish()` 按 id 重解调用边）经 nop-code `parse_call_expr`（xpl 封闭文法 +
  调用层回退适配器）→ `IndexBuilder::add_unit_text` → `finish` → `CodeIndex`
  （4 单元 / 15 符号 / 3 调用边，其中 2 条 resolved——`order_flow →
  apply_tax → calc_total` 真依赖链；`legacy_helper → legacy_step` 未解析）。
- **② 分析**：`analyze(CodeIndex, entries=["order_flow"], MAX_DEPTH)` → 可达
  3 单元 / 死单元 `["legacy_helper"]` / 无环；全入口对照面零死单元；未知入口
  fail-loud（EUnknownUnit）。
- **③ JSON 投影**：全部统计（per-kind 符号计数、调用边数、resolved 数、死
  单元）纯由 `CodeIndex`/`AnalysisReport` 计数派生为 nop-core `@value.Value`
  map，经 nop-serialization `to_json().stringify()` 落为确定性 JSON 文本
  （跨后端字节一致，见④冒烟锚）。
- **④ jq**：投影文本喂 `nop-jq run_query`（`input_text` 与 `@value` 同域）：
  `[.symbols[] | select(.kind == "CallTarget") | .name]` 精确输出断言、
  per-kind 分组计数对象（jq 无 group_by → 显式每 kind 投影的封闭组合）、
  死单元计数；malformed 输入 → `EUserError` 单一错误面（底层
  JsonDecodeFailed fail-loud 断言）。
- **⑤ ai 契约**：jq 结果计数（=3）注入 `AgentPlan` SUCCESS 判据数据，
  `plan_with_defaults` 补全后 `validate_plan` 通过；失败路径：空名计划 →
  `EBadConfig`。RAG 面：**向量裁决（Draft Review Record ④）= 仅由索引面计数
  投影 `Array[Double]`**（`[units, symbols, call_targets, call_edges,
  resolved_edges, dead_count]` = `[4, 15, 3, 3, 2, 1]`，测试逐位断言派生），
  `store_add_checked` 入 `InMemoryVectorStore`（含空 id/空向量 EBadConfig
  失败面覆盖于上游单测），精确向量查询余弦降序（primary=1 > variant），
  维度不等文档不可比被跳过。

## 冒烟（独立断言，非链路面）

- **codec**：投影 JSON 文本的 `crc32` —— 跨后端确定性锚 `0x20E0D135`
  （551604533，js/native 双跑实测一致）+ `crc32_update` 独立复算同值。
- **http**：`assemble_binary_upload` 纯函数组装（`x-file-name` /
  `x-file-length` / `x-file-mode` / `x-file-sha256` / octet-stream header 逐项
  断言，承载物 = ③的投影文本长度）。

## 换范式声明

- 代码索引/调用图 → **封闭文法表达式适配器 + 按 id 重解边**（上游
  CodeIndexer 文件系统扫描/编译单元 = 宿主面降级，显式声明）。
- RAG 向量 → **索引统计投影**（禁外部 embedding——评审钉定裁决④；检索质量
  不作语义主张，只作数值检索面证明）。
- AgentPlan 执行 → **validate 契约面 + 缺省补全**（无 LLM 调用；gateway HTTP
  面 = 宿主 Non-Goal）。
- jq 分组 → **显式每 kind 组合投影**（样例封闭词表，非通用 group_by 缺位
  补齐）。

## 脆性声明（WI29 F-5 / WI25 先例）

嵌套 `moon.work` 以 `../../modules/` up-tree 路径列成员——modules/ 目录改名/
移动会静默破坏解析；CI 当前仅跑根 workspace，本样例成员级门禁由交付 WI 手动
跑覆盖（383×4）。后续自动化覆盖候选见 ISS-0048（nop-kernel 同注）。

**成员清单偏差注记**：评审钉定的 12 条目遗漏 `nop-codegen` 自身的传递闭包
（`nop-codegen` 依赖 `nop-xdefs`/`nop-validate`）；解析实测 fail-loud 后按
同一条"传递闭包"裁决原则补足为 **14 条目**（`. + nop-code/nop-jq/nop-ai/
nop-codec/nop-http/nop-serialization + nop-core/nop-graph/nop-xlang/nop-xpl/
nop-codegen + nop-xdefs/nop-validate`）——非新面，闭包完整性修正。上游新探针
零：全部引用已交付 module 的钉值（WI1-WI6 + kernel 先例），无新上游契约面。
