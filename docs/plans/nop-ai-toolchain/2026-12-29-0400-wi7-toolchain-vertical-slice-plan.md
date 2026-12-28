---
status: active
mission: nop-ai-toolchain
work-item: M3-WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-29-0400-wi7-toolchain-vertical-slice-plan 工具链竖切片集成示例（code 索引→jq 转换→ai 契约模型的离线链路）

> Source: `docs/roadmaps/nop-ai-toolchain-roadmap.md` M3-WI7；Deliverable: `examples/nop-ai-toolchain/`；deps WI1-WI6 全 ✓；Owner: module map §6.7
> Related: **形态先例=nop-kernel（kernel-runtime WI25）**：examples/ 非 moon.work member→**嵌套独立 moon module**（自有 moon.mod+嵌套 moon.work up-tree ../../ 路径）、成员级门禁、根全树计数零变化语义；嵌套发布前不可经根 import registry 解析（packaging §4.3 钉形，WI25 偏差①裁定 sound 先例）

## Current Baseline

- moon.work 33 members；M1（codec/http/duckdb/jq）+M2（code/ai）六 module 全交付；examples/nop-kernel 先例在案。
- 上游新探针=无（集成面无新上游契约；引用已交付六 module 的钉值与各 README path@commit pins）。

## Goals

- 新样例 `examples/nop-ai-toolchain/`（嵌套独立 moon module `entropy-cloud/nop-ai-toolchain-example`，嵌套 moon.work up-tree 路径列齐六 module 依赖+传递面）：
  - **离线链路**：XLang 表达式文本 → nop-code 索引（CodeUnit/Symbol/CallEdge）→ 符号表投影为 JSON → nop-jq 查询转换（如 `[.[] | select(.kind == "CallTarget")] | length`、分组统计）→ 查询结果注入 nop-ai 契约模型（AgentPlan validate + tool 契约 + RAG 向量面（InMemory add/query 用索引统计向量））→ 断言端到端。
  - 冒烟：nop-codec（校验和/hash 投影面）+ nop-http（上传 header 组装纯函数）轻冒烟接入链路或独立断言。
- 发布要件：README（组装叙事+换范式声明+嵌套 workspace 脆性声明——WI29 F-5 先例）+ 测试全绿（端到端链路断言+失败路径）；根全树四后端零回退（计数零变化语义）；其余 examples/ 零触碰；Nop 侧/既有 module 零触碰。

## Non-Goals

- 新功能面（纯集成样例）；LLM HTTP 真调用（宿主）；文件系统扫描（宿主）。

## Task Route

- Type: `integration`（跨 module 竖切片集成样例）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd examples/nop-ai-toolchain && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-ai-toolchain/2026-12-29-0400-wi7-toolchain-vertical-slice-plan.md` |

## Phase 1 — 样例落地 + 全树验证

Targets: `examples/nop-ai-toolchain/**`, 本计划

- [x] Add: 嵌套独立 module + 竖切片端到端链路 + 冒烟 + README + 测试；嵌套 moon.work up-tree 成员路径齐（六 module+传递）。
- [x] Proof: 全树 `moon test --target all` 不回退（计数零变化——standalone 形态）；样例成员级四后端全绿；`moon-check/age-docs/plan-check` exit 0；其余 examples/ 零触碰、Nop 侧零触碰。

Exit Criteria:

- [x] 样例就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（链路断言核实+门禁复跑+形态/脆性声明核查）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi7at-1-1 exit=0 payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024
- pass moon-check-all exec-wi7at-1-2 exit=0 payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024
- pass moon-fmt exec-wi7at-1-3 exit=0 payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024
- pass moon-test-all exec-wi7at-1-4 exit=0 payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024
- pass moon-test-member exec-wi7at-1-5 exit=0 payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024
- pass age-docs exec-wi7at-1-6 exit=0 payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024
- pass plan-check exec-wi7at-1-7 exit=0 payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024
- payload 5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024 base=997d24cdfb3a2fcbadefbb4d6c533ad3322d31ef paths=["docs/logs/2026/12-28.md","docs/plans/nop-ai-toolchain/2026-12-29-0400-wi7-toolchain-vertical-slice-plan.md","examples/nop-ai-toolchain/moon.mod","examples/nop-ai-toolchain/moon.work","examples/nop-ai-toolchain/README.mbt.md","examples/nop-ai-toolchain/src/moon.pkg","examples/nop-ai-toolchain/src/slice/moon.pkg","examples/nop-ai-toolchain/src/slice/slice_test.mbt","examples/nop-ai-toolchain/src/slice/slice.mbt"]


## Independence Record

- Plan author: lead · Plan review: wi7at-plan-reviewer · Executor: wi7at-executor · 复审: wi7at-reverifier · Closure audit: wi7at-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261229-0400-wi7-toolchain-vertical-slice-plan-1-a93b57e2 to wi7at-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-0400-wi7-toolchain-vertical-slice-plan-1-a93b57e2
  （无必需修正；一条钉定注记已采纳：**嵌套 moon.work 成员清单枚举**=「.」+六 module（nop-code/nop-jq/nop-ai/nop-codec/nop-http/nop-serialization）+传递闭包（nop-core/nop-graph/nop-xlang/nop-xpl/**nop-codegen**——nop-xpl 依赖 codegen 且为根 member）共 12 条目；**链路面逐 mbti 核实可行**——nop-code parse_call_expr/IndexBuilder::add_unit_text/finish/analyze；JSON 投影经 nop-serialization json（@value 即 nop-core/value，与 nop-jq eval 同域——最简喂入=run_query(input_text~=投影 JSON 文本)）；nop-ai validate_plan/InMemoryVectorStore store_add_checked/query——**向量裁决=仅由 CodeIndex/AnalysisReport 计数派生（每 kind 单元数/调用边分布）投影 Array[Double]**，禁外部 embedding，须断言向量源自索引面；codec/http 冒烟位置自由可接受。）

## Execution

- Executor: wi7at-executor
- 2026-12-29：iteration 1，冷启动独立执行。嵌套 standalone module
  `entropy-cloud/nop-ai-toolchain-example` 落地 examples/nop-ai-toolchain/
  （moon.mod + 嵌套 moon.work + README.mbt.md + src/moon.pkg + src/slice/
  包）——根 moon.work/moon.mod 零触碰，其余 examples/（nop-kernel 等）与 Nop
  侧零触碰（git status 仅本 WI 新增文件）。
  链路：四段内置 XLang 表达式文本 → `parse_call_expr`/`IndexBuilder::
  add_unit_text`/`finish` → CodeIndex（4 单元/15 符号/3 调用边，2 resolved）→
  `analyze(entries=["order_flow"], MAX_DEPTH)`（可达 3/死 `legacy_helper`/无
  环）→ 统计纯由索引面计数派生 `@value.Value` map → `to_json().stringify()`
  确定性 JSON 文本 → `run_query` 三查询（CallTarget 过滤精确输出/per-kind
  计数对象/死单元计数）→ jq 计数（=3）注入 `AgentPlan` SUCCESS 判据 →
  `plan_with_defaults`+`validate_plan` 通过；失败路径两向（空名计划
  EBadConfig、malformed JSON → EUserError + JsonDecodeFailed 底层面）；向量
  按裁决④纯索引计数投影 `[4,15,3,3,2,1]` 逐位断言派生，`store_add_checked`
  入 `InMemoryVectorStore`，余弦降序（primary≈1>variant）+ 维度不等跳过。
  冒烟：codec `crc32` 跨后端确定性锚 `0x20E0D135`（js/native 双跑实测一致，
  551604533）+ `crc32_update` 独立复算；http `assemble_binary_upload` header
  逐项断言（独立断言形态，README 冒烟节记录）。
  门禁：根 `moon check --deny-warn`/`--target all`/`moon fmt --check`/
  `moon test --target all`（1200/1161=1157+4/1163/1205=1203+2 计数零变化）
  全 exit 0；成员级四后端 383×4 全绿；age-docs 三检/receipt-format/
  `plan-status --check`（pending-reverify 预期）exit 0。
  **偏差①（成员清单闭包补足）**：评审钉定 12 条目遗漏 `nop-codegen` 的自身
  依赖（`nop-xdefs`/`nop-validate`）——解析实测 fail-loud（registry 未发布）
  后按同一条"传递闭包"裁决原则补足为 14 条目；非新面，README 脆性节记录。


- 2026-12-28：复审 pass #reverify-wi7at-reverifier-1-4017c720（wi7at-reverifier 冷启动独立，零编辑）：链路断言/失败路径/向量派生逐项源检核实（jq 输出精确三名/per-kind/dead=1；jq 计数注入 AgentPlan SUCCESS+validate 通过；EBadConfig/EUserError+JsonDecodeFailed 两向；向量 [4,15,3,3,2,1] 逐位索引计数派生正面断言；余弦降序+维度跳过）；门禁全复跑 exit 0（root 1200/1161=1157+4/1163/1205=1203+2 计数零变化、成员 383×4、slice 10×4、age-docs/receipt-format/plan-check exit 0）；嵌套 standalone 形态核查通过，14 条目闭包补足裁定 sound（12 列表遗漏 nop-codegen 自身依赖 nop-validate/nop-xdefs→嵌套解析 fail-loud；WI25 偏差①先例，非 scope creep）；冒烟 README 节在案（crc32 锚 0x20E0D135/http 五 header）；快照现值 payload=4017c720… base=997d24c…（与回执 84659929 发散属预期——收口定点按现值重录）；备注 slice_test.mbt:269 注释 hex 笔误已按复审授权修正（0x20E0D135），门禁复验绿
## Closure
- dispatch audit #audit-20261229-0400-wi7-toolchain-vertical-slice-plan-1-b8d0c4f2 to wi7at-closure-auditor
- accepted #audit-20261229-0400-wi7-toolchain-vertical-slice-plan-1-b8d0c4f2: 2026-12-29 closure audit PASS（wi7at-closure-auditor 冷启动独立，零编辑，异于 plan author/reviewer/executor/reverifier）：实质抽检 pass（嵌套 standalone 形态/根零触碰/链路断言源检（jq 精确输出/AgentPlan 注入/失败路径两向/向量派生逐位+余弦降序）/14 条目嵌套 moon.work/脆性声明/nit fix 0x20E0D135 落地零残留/nop-kernel 及其他 examples 零触碰）；回执 grammar/proof 行/复审回执 #reverify-wi7at-reverifier-1-4017c720/Independence Record/log 一节/plan-check exit 0/receipt-format exit 0 全 pass；snapshot 复算 payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024 base=997d24cd… paths=[9] 与 proof line 逐字节一致；复跑 root moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、成员 slice js 10/10。roadmap WI7 勾选 post-commit（payload-excluded）。payload=5485939c9415c6bb175e9dc2490e0c304a4abeae40cf2f1832d7bb6b780af024 ownership=whole-files



## Deferred But Adjudicated

（LLM HTTP 真调用 → 宿主；文件系统扫描 → 宿主；更多 jq 算子链路演示 → jq 降级清单域；性能基准 → 非目标）
