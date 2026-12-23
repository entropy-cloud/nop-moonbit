---
status: active
mission: porting-difficulties
work-item: M6-WI32
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-24-0320-wi32-ts-query-prototype-plan 原型：时序查询模型（examples/prototypes/ts_query/）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M6-WI32（用户 2026-12-23 目标；deps WI23 已满足）
> Related: 已交付方案 `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md`（§6 A-1…A-10 为本 WI 验收标准；INV-T1 逐位一致硬不变量）、`nop-platform/05-persistence-boundary.md`（SqlDesc 契约）、已交付 WI22（TelemetryEvent 投影）

## Current Baseline

- WI31 已交付（HEAD `c1e22b6`）：六个原型包落盘；WI23 方案含降采样/分桶/背压语义规格与双实现对拍检验方法（真连对拍按 owner A-7 ② 归生产化后续；本 WI 以语义预期断言替代并登记偏离，R-1 avg ULP 容差登记）。
- `examples/prototypes/ts_query/` 尚不存在。
- MoonBit 基线全绿（根 wasm 106/106、wasm-gc 105+1、js 108/108、native 105+2 = WI31 基线）。
- 语料锚点（已交付方案 §8 可引，只读取证复核）：`PgTelemetryStore.java:275-279` ROW_NUMBER 降采样、`:38-39/:377/:411` 整数除法分桶、`TdengineTelemetryStore.java:550-565 bucketRows`。证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/`。

## Goals

- 交付 `examples/prototypes/ts_query/` 原型库包：时序查询模型端到端——(1) 分桶聚合纯函数：`bucket_index`（整数除法分桶，对齐语料 `(ts-start)/intervalMs`）+ `downsample(rows, start, end, interval_ms) -> Array[AggRow]`（**分桶聚合**：AggRow 携带 count/sum/max/min，owner A-7 判断表口径——**非** rn=1 取最新）+ 窗口边界（`window_start = start + bucket*intervalMs`）；(2) 最新值查询：`query_latest_batch(rows, devices) -> Array[Row]`（per-device ROW_NUMBER rn=1 + **稳定平局裁决**，INV-T3，独立 API 面）；(3) 查询下推模型：查询描述 → PostgreSQL（ROW_NUMBER rn=1 窗口）与 TDengine（INTERVAL 端界差异→拉回分桶）两族参数化 SQL 生成（接 SqlDesc 形态；参数化不退化拼接，INV-T5）；(4) 双实现对拍：kernel 纯函数结果 vs 两族 SQL 语义注释化预期（**真连对拍按 owner A-7 ② 归生产化后续，本 WI 以语义预期断言替代并显式登记与 A-7 字面 exit-0 标准的偏离**，R-1 ULP 容差登记）；(5) 背压复验：有界队列 + 丢弃计数（承接 WI23 BoundedWriteQueue 规格，最小复制并登记）。owner §4 拒绝案例显式纳入：`ts < start` 拒绝、非数值排除（INV-T7）、空窗口、`.agg_` 排除。owner §4 命名表面（`bucket_pushdown`/`tdengine_filter_desc`/`aggregate_desc`/`event_to_row`）以映射注记回显，防第三命名凭空发明。
- 包内测试满足 WI23 §6 A-1…A-10 中标注 WI32 落地的可执行子集（Phase 2 逐条列出，以 owner 方案 §6 实际清单为准）。
- 四后端全通过，新包零 unsupported；根级 unsupported 与既有基线一致。
- 同步更新：`07-porting-difficulties/index.md`（原型索引节登记 + WI32 行「验收中」措辞）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不实现真实数据库连接（PostgreSQL/TDengine 执行归 host；SQL 语义以预期断言验证）。
- 不处理 M7 难点。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `implementation-only change`（原型代码）
- Owner Docs: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md`（§6 A-1…A-10）、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（原型实现）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`。
- 包布局随 `examples/prototypes/` 先例。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 原型包实现（分桶/降采样/下推 SqlDesc/背压）

Targets: `examples/prototypes/ts_query/`
Skill: none

- [x] Add: 创建包 `examples/prototypes/ts_query/`（moon.pkg + 分桶聚合 + 最新值查询 + 下推生成 + 背压 + 内联测试）：`bucket_index(ts, start, interval_ms)`（整数除法，负数/边界处理显式）+ `downsample(rows, start, end, interval_ms) -> Array[AggRow]`（分桶聚合 count/sum/max/min，非 rn=1）+ `window_start(bucket, start, interval_ms)`；`query_latest_batch(rows, devices)`（per-device rn=1 + 稳定平局裁决）；`latest_pushdown_pg(...)`（ROW_NUMBER rn=1 子查询，参数化）与 `bucket_pushdown_tdengine(...)`（INTERVAL 不下推→拉回分桶裁决的 SQL 形态）；`BoundedWriteQueue{capacity}` + 丢弃计数。owner §4 命名表面以映射注记回显。
- [x] Proof: 根 `moon check --deny-warn` exit 0；包编译通过。

Exit Criteria:

- [x] 原型包落盘且通过根级 moon check。
- [x] No owner-doc update required（索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 契约验收测试与状态同步

Targets: `examples/prototypes/ts_query/`（测试补全）, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: 补全契约验收测试（WI23 §6 A-1…A-10 中 WI32 落地子集，逐条对应；以 owner 方案 §6 实际清单为准）：① 降采样确定性——同一输入序列多次求值结果恒等；② 分桶边界——`ts == start`、`ts == start+intervalMs`、窗口末尾点归属正反例（对齐整数除法截断语义）+ **A-3 显式拒绝**（`ts < start` 拒绝、非数值排除（INV-T7）、空窗口、`.agg_` 排除）；③ **A-5 最新值查询**——`query_latest_batch` per-device rn=1 + 稳定平局裁决（同 ts 双行取值确定）；④ 下推 SQL——PG ROW_NUMBER 子查询与 TDengine 拉回分桶两种形态生成、参数化（值不进 SQL 文本）；⑤ 背压——队列满丢弃计数递增不静默；⑥ **逐位一致对拍向量**——kernel 分桶/降采样结果 vs 两族 SQL 语义预期断言（注释化向量表，含 R-1 avg ULP 容差口径登记；与 owner A-7 字面 exit-0 真连对拍标准的偏离已显式登记）。内联测试覆盖全部条款。
- [x] Proof: `moon test --target all` 新包零 unsupported、四后端全通过；根级 unsupported 与既有基线一致；测试计数与清单条目数对照记录。
- [x] Fix: `07-porting-difficulties/index.md`：原型索引节登记 `examples/prototypes/ts_query/`（路径/WI32 映射到 `02-time-series.md`/「验收中」措辞）；WI32 行状态同步（「验收中」，不声称 roadmap tick）。
- [x] Proof: 全部 verify 命令 exit 0；引用无悬空。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI32 记录（测试数、对拍结果、四后端结果、真连对拍归后续生产化登记）。

Exit Criteria:

- [x] 契约验收清单全部条目有对应测试且通过；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi32-executor

## Draft Review Record

- dispatch review #review-20261223-wi32-ts-query-prototype-1-ae12d8f3 to wi32-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 rejected #review-20261223-wi32-ts-query-prototype-1-ae12d8f3
  - blocking ×2：① downsample 语义误解（owner 契约为分桶聚合 count/sum/max/min，非 rn=1 取最新——两函数被合并）——已修复：downsample 改分桶聚合 AggRow，query_latest_batch 作为独立 API 面引入（per-device rn=1 + 稳定平局裁决 INV-T3）；② query_latest_batch/A-5/稳定平局裁决整体缺失——同上补入。P2 ×3 已采纳：A-3 显式拒绝案例（ts<start/非数值 INV-T7/空窗口/.agg_）纳入 ②；与 owner A-7 字面 exit-0 真连对拍标准的偏离显式登记（Deferred + Goals）；基线行 15 措辞改为「归生产化后续」。Nit ×2 已采纳：owner §4 命名表面映射注记回显；A-7 向量组文件 + 对拍脚本交付形态由语义预期断言替代的偏离登记。
- dispatch review #review-20261223-wi32-ts-query-prototype-2-f47c1a92 to wi32-reviewer
- 2026-12-23：iteration 2，共识 pass #review-20261223-wi32-ts-query-prototype-2-f47c1a92
  - blocking ×2 修复经复审确认（downsample=分桶聚合 AggRow；query_latest_batch 独立 API 面 + 稳定平局裁决）；P2 全部落位：A-3 拒绝案例纳入 ②、A-7 偏离实际落盘 `## Deferred But Adjudicated`（向量组文件+对拍脚本交付形态由包内注释化断言替代，reopen trigger 真实 DB 环境接入）、基线锚点标签改为「ROW_NUMBER 最新值查询」、⑥ 补替代形态一句声明。

## Verification

- pass moon-check 20261224-0325 exit=0 payload=b1e1f4e90054d8d5a76c5fc83c63178079939f0c0f94000a60ca41644f4017ac
- pass moon-test 20261224-0325 exit=0 payload=b1e1f4e90054d8d5a76c5fc83c63178079939f0c0f94000a60ca41644f4017ac
- pass age-docs 20261224-0325 exit=0 payload=b1e1f4e90054d8d5a76c5fc83c63178079939f0c0f94000a60ca41644f4017ac
- payload b1e1f4e90054d8d5a76c5fc83c63178079939f0c0f94000a60ca41644f4017ac base=c1e22b6b19c3424206ea8b36fd34ff46bdf2905d paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/plans/porting-difficulties/2026-12-24-0320-wi32-ts-query-prototype-plan.md","docs/roadmaps/porting-difficulties-roadmap.md","examples/prototypes/ts_query/bucket.mbt","examples/prototypes/ts_query/contract.mbt","examples/prototypes/ts_query/latest.mbt","examples/prototypes/ts_query/model.mbt","examples/prototypes/ts_query/moon.pkg","examples/prototypes/ts_query/pushdown.mbt","examples/prototypes/ts_query/queue.mbt"]

## Closure

- dispatch audit #audit-20261223-wi32-ts-query-prototype-1-9a7c11d5 to wi32-auditor
- accepted #audit-20261223-wi32-ts-query-prototype-1-9a7c11d5 payload=b1e1f4e90054d8d5a76c5fc83c63178079939f0c0f94000a60ca41644f4017ac ownership=whole-files
  - 结论：八节计划全项落地；原型包 examples/prototypes/ts_query/ 落盘（7 文件：bucket_index 显式拒绝 + downsample 分桶聚合 AggRow（count/sum/max/min，非 rn=1）+ query_latest_batch per-device rn=1 稳定平局裁决 + PG/TDengine 双族参数化下推 SqlDesc + BoundedWriteQueue 背压 + owner §4 命名表面实名回显）；9 测试四后端独立复跑全通过零 unsupported（根计数 115/114+1/117/114+2 = WI31 基线 +9）；清单 ①–⑥ 逐项覆盖（三重确定性求值、边界截断 + A-3 五向拒绝、rn=1 + 输入序钉死平局、双形态逐字 SQL + INV-T5、丢弃计数不随 drain 重置、注释化 9 行向量表 + INV-T1 双轨逐位一致 + R-1 登记）；⑥ 语义预期对照真实语料 SQL 逐项核验（PgTelemetryStore:273-280/:375-389、Tdengine:550-565）；A-7 字面偏离登记于 Deferred（reopen trigger 真实 DB 环境接入）；索引原型节登记 + WI32 行「验收中」；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI32 tick（digest 归一化收敛）；审计 P2（digest 不可独立复算——hash 方案未文档化）记为流程改进项：后续 WI 的 plan 可在 Verification 节注明 payload 计算命令；nit ×3（contract.mbt:167 注释措辞、既有 garbled 债务）不处置。**M6 原型阶段 7/7 全部完成**（WI26–WI32）。

## Deferred But Adjudicated

- 与 owner A-7 字面标准的偏离登记：owner A-7 ① 要求「向量组文件 + 对拍脚本」交付物、② 要求真连数据库 exit 0 的逐位一致对拍——本原型以**包内注释化向量表 + 语义预期断言**替代（因无真实数据库连接，Non-Goals 已声明）；真连对拍按 owner A-7 ② 归生产化后续（reopen trigger：接入真实 PostgreSQL/TDengine 环境时按 A-7 ①② 重建对拍脚本并补 exit-0 验收）。
