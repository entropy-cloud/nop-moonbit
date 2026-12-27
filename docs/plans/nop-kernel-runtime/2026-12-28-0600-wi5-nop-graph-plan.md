---
status: active
mission: nop-kernel-runtime
work-item: M1-WI5
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-0600-wi5-nop-graph-plan nop-graph module（图模型 + BFS/PageRank/Tarjan SCC 核心算法）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M1-WI5；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1 表行 `nop-graph`；Evidence: `docs/moonbit-guide/05-nop-platform/platform-landscape.md`（图算法行：BFS/PageRank/Tarjan SCC 等，评级高，无专用深挖文档——设计依据 = 共享 Nop worktree 上游只读探针：`nop-graph/nop-graph-api+nop-graph-core` 36 Java 文件，IGraph/InMemoryGraph/Edge/Bfs/PageRank/TarjanSCC/PathQuery/LabelPropagation/Leiden/Betweenness/Impact/Differ 族）
> Related: deps 无（nop-graph 上游行规划依赖「—」）；WI1-WI4 先例（moon.work 第 15 member、suberror 风格、INV/README/mbti 要件）；nop-core Value 不强制依赖（图算法纯泛型）

## Current Baseline

- moon.work 14 members；WI1-WI4 四 module 交付（serialization/vfs/cache/dataset）。
- 上游只读探针：`nop-graph/nop-graph-api`（IGraph/Edge/PathQuery/NopGraphErrors 契约面）+ `nop-graph-core`（算法实现：Bfs/PageRank/TarjanSCC/InMemoryGraph/LabelPropagation/LeidenDetector/BetweennessCentrality/ImpactPropagator/GraphDiffer/GraphExporter）。

## Goals

- 新 module `modules/nop-graph/`（moon.mod §4.4，无外部依赖——纯泛型算法），子包划分（初版，按上游核心算法面裁剪）：
  - `src/core/`：`Graph` trait/表示（节点 id + 有向/无向边集；泛型节点负载可选）+ `InMemoryGraph` 实现 + `Edge` + `GraphError` suberror（对齐 IGraph/InMemoryGraph/Edge/NopGraphErrors）。
  - `src/algo/`：核心算法——BFS（可达性/最短跳数，对齐 Bfs/BfsResult）、PageRank（迭代幂迭代 + 阻尼系数 + 收敛阈，对齐 PageRank.java）、Tarjan SCC（强连通分量，对齐 TarjanSCC.java）、拓扑排序（DAG 判定 + 环检测报错——上游基础面补充）。
  - `src/path/`：PathQuery 最短路（无权 BFS 最短路径 + 路径回溯，对齐 PathQuery/PathQueryExecutor 范围裁剪）。
- 发布要件：INV ×3、README ×3 + module README（保真/降级表：LabelPropagation/Leiden 社区检测、BetweennessCentrality、Impact 传播、GraphDiffer/GraphExporter = 高级/分析面降级 → Deferred 声明）、`moon info` mbti。
- `moon.work` 第 15 member；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰。

## Non-Goals

- 社区检测（LabelPropagation/Leiden）、介数中心性、Impact 传播、GraphDiffer/Exporter（分析面 → Deferred）；可视化/宿主渲染；持久化图存储。

## Task Route

- Type: `implementation`（新 module：上游契约探针驱动的纯泛型算法实现）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-graph && moon test --target all` |
| `moon-info` | `cd modules/nop-graph && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-0600-wi5-nop-graph-plan.md` |

## Phase 1 — core 包

Targets: `modules/nop-graph/{moon.mod, README.mbt.md, src/core/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 15 member + Graph 表示/InMemory 实现/Edge/Error + 构造/遍历测试。
- [x] Proof: 成员级四后端绿；mbti 重生成。

Exit Criteria:

- [x] core 包绿；要件就位。

## Phase 2 — algo/path 包 + 全树验证

Targets: `src/algo/*, src/path/*`, owner doc 状态同步, 本计划

- [x] Add: BFS/PageRank/Tarjan SCC/拓扑排序 + PathQuery hop 约束过滤遍历；正确性测试（已知小图断言：BFS 跳数、PageRank 手算近似 + 质量守恒 + 全悬挂、SCC 分组、拓扑序合法性 + 环判、execute 过滤/hop 边界；边界：空图/自环/非连通）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 三包就位、全树四后端绿、发布要件齐。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游算法契约逐项 + 数值/正确性抽查 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- payload 9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe base=1cacbfcf3456f75d69f127890a9680e7e5ebdfa7 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-0600-wi5-nop-graph-plan.md","modules/nop-graph/moon.mod","modules/nop-graph/README.mbt.md","modules/nop-graph/src/algo/algo_test.mbt","modules/nop-graph/src/algo/bfs.mbt","modules/nop-graph/src/algo/moon.pkg","modules/nop-graph/src/algo/pagerank.mbt","modules/nop-graph/src/algo/README.mbt.md","modules/nop-graph/src/algo/tarjan.mbt","modules/nop-graph/src/algo/topo.mbt","modules/nop-graph/src/core/graph_test.mbt","modules/nop-graph/src/core/graph.mbt","modules/nop-graph/src/core/moon.pkg","modules/nop-graph/src/core/README.mbt.md","modules/nop-graph/src/path/moon.pkg","modules/nop-graph/src/path/path_test.mbt","modules/nop-graph/src/path/path.mbt","modules/nop-graph/src/path/README.mbt.md","moon.work"]
- pass moon-check exec-wi5kr-1-1 exit=0 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe
- pass moon-check-all exec-wi5kr-1-2 exit=0 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe
- pass moon-fmt exec-wi5kr-1-3 exit=0 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe
- pass moon-test-all exec-wi5kr-1-4 exit=0 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe
- pass moon-test-member exec-wi5kr-1-5 exit=0 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe
- pass moon-info exec-wi5kr-1-6 exit=0 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe
- pass age-docs exec-wi5kr-1-7 exit=0 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe
- pass plan-check exec-wi5kr-1-8 exit=0 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe

## Independence Record

- Plan author: lead · Plan review: wi5kr-plan-reviewer · Executor: wi5kr-executor · 复审: wi5kr-reverifier · Closure audit: wi5kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-0600-wi5-nop-graph-plan-1-77e0b4a6 to wi5kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-0600-wi5-nop-graph-plan-1-77e0b4a6
  （4 项必需修正后通过：①REQUIRED——PageRank 钉上游实态：damping=0.85 常量、固定 iterations 无收敛检查（CONVERGENCE_THRESHOLD 声明未用）、dangling 重分配公式、出度一次预计算；收敛变体须注册显式偏差；②REQUIRED——拓扑排序为上游 TopologicalSort.java Kahn 核心算法（环判=结果数≠节点数），非「补充」；③REQUIRED——图契约面单态化预判（WI3 偏差①泛型 trait parse error 先例），节点 id 钉 String（上游 javadoc）；④REQUIRED——GraphError 重指向保留族真实错误面（NopGraphErrors 两码属 Deferred 介数族）。minor 采纳——path 包钉 PathQuery hop 约束过滤遍历语义（edgeType/minHops/maxHops≤16/nodeFilter→命中节点集）。其余证实：3 包划分覆盖 WI5 行具名三算法、高级族 Deferred 合理（WI line「等」+评审环模式）、纯泛型零依赖与 module map 行「—」一致且有零依赖先例、moon.work 15 member 正确。）

## Execution

- Executor: wi5kr-executor
- Executed: 2026-12-28（冷启动独立执行）

- **Phase 1 core 包 + 脚手架**：新 module `modules/nop-graph/`（moon.mod §4.4：`entropy-cloud/nop-graph@0.1.0`、`source = "src"`、`repository = ""`、`license = "MIT"`、`preferred_target = "wasm"`、**零 import**——上游行「—」零依赖先例）+ module README.mbt.md（上游逐文件来源 + 保真/降级表：社区检测/介数/Impact/Differ/Exporter 与 k 最短路径 = Deferred）+ `moon.work` 第 15 member。`src/core/`：`Edge` 值语义四字段（对齐 `Edge.java`；weight 默认 1.0、type 默认 None；attrs = 调用方/宿主面）+ `Graph` trait（`pub(open)`，get_out_edges/get_in_edges 两方法面，**单态 trait = 上游实态**——裁决③：上游 IGraph 无类型参数、节点 id String 钉 javadoc；泛型 trait 工具链不支持 WI3 偏差①先例）+ `InMemoryGraph`（幂等 add_node 保插入序、add_edge 隐式补节点、出/入边表追加序（平行边保留，上游 ArrayList 语义）、edge_count 值去重（上游 Set<Edge>）、防御拷贝读面、未知名空数组、自环允许、`out_degree` 出度直达面——PageRank 一次预计算支撑 5.6-W-07）+ `GraphError` suberror `InvalidArgument`/`CycleDetected`/`HopLimitExceeded`（裁决④保留族真实错误面，非 NopGraphErrors——两码属 Deferred 介数族）。8 test：Edge 值语义、隐式补节点 + 插入序、重复节点/边幂等、自环、空图/未知名、防御拷贝、有向语义、加权/typed 边 + out_degree。
- **Phase 2 algo/path 包 + owner doc 同步 + 全树验证**：`src/algo/`——`traverse`/`traverse_with_depth`（INV-G3：不含起点、max_depth<=0 空集、get_depth 未达 -1）、`DAMPING_FACTOR = 0.85` + `compute`（INV-G4 裁决①：固定 iterations 无收敛检查、悬挂重分配 `(1-d)/n + d·danglingSum/n`、出度一次预计算、入边源不在 nodes 集跳过）、`compute_scc`（INV-G5：迭代式显式帧栈 + 子树回传 lowLink 合并，上游 audit G11-15-01）、`topological_sort`（INV-G6 裁决②：Kahn，环判 = 结果数 ≠ 节点数 → `CycleDetected`）；10 test 含 PageRank 迭代 1 手算近似（0.303125/0.196875/0.409375/0.090625，eps 1.0e-12）+ 质量守恒 + 全悬挂恒定 0.5、SCC 分组/单点/自环、Kahn 序合法性性质断言、空/环/自环边界。`src/path/`——`PathQuery` 纯配置不可变 builder（`with_edge_type`/`with_min_hops`/`with_max_hops`/`with_node_filter`；默认 1/3；校验面：min<1/max<1 `InvalidArgument`、max>16 `HopLimitExceeded`、16 边界可过）+ `execute`（INV-G7 minor 裁决：全局 visited 首达剪枝、被过滤节点不进结果且不可穿越（start 例外）、min_hops 生效、edge_type 出边过滤）；6 test 全语义逐项 + 环图线性终止。owner doc：module map §6.1 `nop-graph` 行 →「已提升为正式 module」。
- **发布要件**：三包 INV 注释头（INV-G1/G2/G3~G6/G7）+ README.mbt.md ×3 + module README + `moon info` 三包 mbti 重生成（gitignored 生成面，不入 payload）。
- **验证记录（实跑，2026-12-28）**：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0、`moon test --target all` exit 0——全树 wasm **701** / wasm-gc **662（658+4 unsupported）** / js **664** / native **706（704+2 unsupported）**（WI4 基线 677/634+4/640/680+2 零回退零失败，各后端 +24）。成员级 `cd modules/nop-graph && moon test --target all` 四后端全绿；包级 core 8 / algo 10 / path 6 = **24 新增测试**（各后端一致）。`moon info` 无源面漂移；age-docs 三检查 exit 0；`check-plan-receipt-format` exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`git diff examples/ src/ nop-compat/` 为空——原型/Nop 侧未动；既有 module 零触碰。
- **偏差注记**：①`PathQuery` 上游链式 setter → 不可变 builder（`with_*` 返回新配置）——struct `mut` 字段本工具链不可用（unused_mut/parse 拒实测），校验面/默认值语义逐项保真（README/INV-G7 载口径）；②计划「泛型节点负载可选」未落独立泛型结构体——上游 IGraph/InMemoryGraph 本无类型参数、节点 id String（裁决③），无泛型残余需求，INV-G1 声明；③计划正文「PathQuery 最短路（BFS 最短路径 + 路径回溯）」按 Draft Review minor 裁决收敛为 hop 约束过滤遍历（命中节点集），`findKShortestPaths` = Deferred；④工具链事实族：struct `mut` 字段、`&mut` 引用参数不可用（分别以不可变 builder、单元素 Array 单元承载）、黑盒测试 `@pkg.` 限定（含同包 pub API `@algo.`/`@path.`）、`try?` 已移除（本地枚举 catch，WI4 先例）、浮点字面量 `1.0e-9` 形、续行禁前导中缀运算符。


- 2026-12-28：复审 pass #reverify-wi5kr-reverifier-1-e06b792b（wi5kr-reverifier 冷启动独立，零编辑）：binding ①PageRank 忠实（DAMPING_FACTOR=0.85 逐字、固定循环无收敛检查、悬挂重分配逐式对齐、出度一次预计算；迭代1手算独立复算 0.303125/0.196875/0.409375/0.090625 全符+质量守恒）②Kahn 拓扑环判同据 ③String id 单态 trait ④GraphError 保留族三 face ⑤PathQuery hop 约束/过滤语义全过；Tarjan 迭代帧栈/BFS 语义/已知 SCC 分组断言核实；上游 Java 源实读无漂移。门禁复跑 exit 0（wasm 701/wasm-gc 658+4/js 664/native 704+2 零回退；成员级同绿；mbti 无漂移；age-docs/plan-check）。snapshot payload=e06b792bf173f36179afd8e9ede2c91337a80e7445c730108e0d9eefa94bedd6 base=1cacbfcf… 与执行者一致零分歧；零触碰原型/Nop 侧
## Closure
- dispatch audit #audit-20261228-2026-12-28-0600-wi5-nop-graph-plan-1-63a9be14 to wi5kr-closure-auditor
- accepted #audit-20261228-2026-12-28-0600-wi5-nop-graph-plan-1-63a9be14: 2026-12-28 验收 pass（wi5kr-closure-auditor 冷启动独立 closure 审计，零编辑，异于 plan author/reviewer/executor/reverifier）：抽样复核 PageRank 忠实（0.85 常量/固定迭代无收敛检查/悬挂重分配公式/出度一次预计算）、Kahn 环判、String id 单态 trait、GraphError 保留族三 face、PathQuery hop 边界与过滤语义全符；抽样 moon test --target js algo 10/10 path 6/6 绿；moon check --deny-warn/moon fmt --check/age-docs 三检查 exit 0；plan-status --check exit 0；check-plan-receipt-format exit 0；snapshot 复现 payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe base=1cacbfcf… paths=[21] 与 proof 行逐字节一致；证据链完整（8 pass 行 + 复审 receipt #reverify-wi5kr-reverifier-1-e06b792b + 独立性互异 + owner doc §6 行 + 日志 WI5 节）；注记 tools/age-drift.mjs exit 1 漂移全为 HEAD 既有非本期回归。payload=9a45d98fc9cb65f9be7fdd649b5bb96d2bc8e187f412f923650400584d9f0afe ownership=whole-files



## Deferred But Adjudicated

（社区检测 LabelPropagation/Leiden、介数中心性、Impact 传播、GraphDiffer/Exporter → 分析面 Deferred；可视化 → 宿主；持久化图存储 → 后续）
