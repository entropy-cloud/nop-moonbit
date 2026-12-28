# nop-ai

`entropy-cloud/nop-ai` 是 nop 平台 MoonBit 移植的 AI 网关纯逻辑 + 契约模型 module：
gateway failover 封闭面（错误分类 / 熔断状态机 / 账号选择 / 流式切换窗口 / 指标投影）+
tool/MCP 契约、RAG 数据模型、agent DSL 声明式 struct 契约面。

## 包布局（`source = "src"`）

- `gateway`（`entropy-cloud/nop-ai/gateway`，INV-A1~A6）：裁决 1 全保真面——7 值
  `ErrorClassification` + 映射矩阵（含 errorMappings 配置通道与 fail-open）、三态熔断
  （惰性探活 + 探活独占 + CooldownEventType 三事件，时钟注入）、`DeclarationOrderStrategy`
  声明序选择（三跳过 + 权威 `allowCall` 复查 + `ENoCandidate` fail-loud + pluggable
  trait）、流式窗口 N=10/T=1000ms 先到者越窗（Resubscribe/BreakStream 二分支）、十二
  counter + timer + property 七键 + ATTR_ROUTER 逐字封闭集文本投影。
- `contract`（`entropy-cloud/nop-ai/contract`，INV-C1~C3）：裁决 2 最小封闭面——agent
  DSL 声明式 struct 契约 + 缺省/校验、tool/MCP 契约 struct（parameters 以 nop-core
  `Value` 承载）、RAG 数据模型 struct 面 + InMemory 向量库测试替身 + classifier struct
  契约。

依赖方向：`contract` → `gateway`（错误域复用）+ `entropy-cloud/nop-core/value`（仅
parameters JSON-Schema 形对象承载）；`gateway` 零包级 import。

## deps 偏差裁决登记（WI2/WI3/WI5 先例口径）

module map §6.7 规划行依赖 `nop-core、nop-serialization、nop-xlang`。实测裁决（Draft
Review Record 裁决 2）：契约 struct 的 JSON Schema 以普通 struct/`Value` 承载，JSON 编
解码只在宿主 HTTP/传输边界发生，module 内零序列化需求 → **不 import nop-serialization**；
agent DSL 已降级为 struct 契约面 → **不 import nop-xlang**。落地口径：

- `nop-serialization`、`nop-xlang`：不 import（偏差裁决登记，非声明导入面）。
- `nop-core`：唯一 import（moon.mod `entropy-cloud/nop-core@0.1.0`）；包级消费点仅
  `contract` 的 `parameters : Map[String, Value]`；`gateway` 零包级消费（声明导入面）。

## 上游探针锚（path@commit，ISS-0045 形）

`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（执行者复钉：`git merge-base --is-ancestor 5b0e96ca… HEAD` 实测 ANCESTOR-OK，worktree
HEAD `43705cac…`；ISS-0045 path@commit 存在且为 HEAD 祖先形）。

子模块 java 文件计数（`find <sub> -name '*.java' -not -path '*/target/*' | wc -l`，执行者
复现）：agent=1056 core=217 gateway=139 toolkit=145 dao=83 shell=62 api=49 code-analyzer=43
service=43 coder=33 rag=33 tools=34 dsl-orm=6 app=1 meta=1 codegen=1 web=2
mcp-server=0 spring-mcp-server-support=0 spring-mcp-server=3（与计划 Draft Review 记载
coder=34 差 1——以本次 `find` 复现实态 coder=33 钉定，其余逐项一致）。

逐文件语义钉定见各包 README「契约来源」节。

## 保真 / 降级表

| 面 | 处置 | 载体 |
| --- | --- | --- |
| 错误分类 / 熔断 / 选择 / 流窗口 / 指标名 | **全保真** | `gateway`（裁决 1） |
| LLM HTTP 传输 / 凭据管理 | 宿主 | Non-Goals |
| 扫码登录编排 | 宿主或降级 | Non-Goals |
| AI shell 沙箱 / coder / code-analyzer / dao / service / web / app / meta / codegen 子模块 | 降级清单（结构参照外不落） | Non-Goals |
| agent DSL 完整 XDef 文法引擎 | **裁决已定 = 降级宿主**；MoonBit 侧仅 struct 契约面 | `contract/agent.mbt` |
| MCP 服务端 | 宿主（mcp-server=0 文件实态）；仅 tool 契约 struct | `contract/tool.mbt` |
| 流式首段缓冲时钟 | 注入（宿主单调时钟） | `gateway/window.mbt` |
| 指标落点 | 文本投影（宿主 metrics 后端） | `gateway/metrics.mbt` |
| 向量后端 PgVector | 宿主；InMemory = 测试替身 | `contract/rag.mbt` |
| nop-serialization / nop-xlang import | 裁决已定 = 不 import，偏差披露 | 本 README deps 节 |

## 契约来源

- Evidence：`docs/moonbit-guide/05-nop-platform/remaining-modules.md` §nop-ai-gateway、
  `ai-and-tooling.md` §nop-ai 子系统。
- Owner：`docs/architecture/nop-moonbit-module-map.md` §6.7 `nop-ai` 行。
- 裁决：本计划 `docs/plans/nop-ai-toolchain/2026-12-29-0300-wi6-nop-ai-plan.md`
  Draft Review Record 裁决 1/2（binding）。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                 # workspace 全树四后端
cd modules/nop-ai && moon test --target all            # 成员级四后端
```
