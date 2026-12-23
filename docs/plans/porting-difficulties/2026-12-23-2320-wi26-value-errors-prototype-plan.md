---
status: active
mission: porting-difficulties
work-item: M6-WI26
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2320-wi26-value-errors-prototype-plan 原型：错误模型 + Value + 数值策略（examples/prototypes/value_and_errors/）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M6-WI26（用户 2026-12-23 目标；deps WI6 已满足）
> Related: 已交付方案 `docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`（§6 验收标准）、`03-value-and-numeric-model.md`（§6 A-1…A-10 验收清单）、`02-time-series.md`（BucketWriteQueue 背压可复用先例）

## Current Baseline

- M1–M5 已收口（WI1–WI25，HEAD `528bab2`）：17 份方案文档全部含 [V] scratch 样例；本 WI 是 M6 首个原型 WI，将 scratch 样例正式化为 `examples/prototypes/value_and_errors/` 库包。
- 已有素材：`_tmp/error-model-scratch/`（suberror + ErrCtx，5 测试）、`_tmp/value-numeric-scratch/`（Value enum + Dec 定点 + 提升表，8 测试）——两者已在四后端实测通过，本 WI 整合为单一原型包。
- `examples/prototypes/` 目录尚不存在（roadmap M6 Owner 路径）；仓库 `examples/` 下现有其他示例包（basics/errors/traits 等）可参考 moon.pkg 布局。
- MoonBit 基线全绿（`moon check --deny-warn`、`moon test --target all`；unsupported 为 WI9 起登记的既有差异）。

## Goals

- 交付 `examples/prototypes/value_and_errors/` 原型库包：整合错误模型（域 suberror + ErrCtx 载荷 + Result 边界）与 Value/数值策略（Value enum + `Dec{unscaled, scale}` 定点 + 提升表 + equals-with-scale 双轨）为单一可复用包，公开 API 面（`.mbti` 生成）即 WI15 类型映射的参考实现。
- 包内测试满足已交付方案的两份验收清单的合并子集（下述 Phase 2 逐条列出；以两份方案 §6 为 owner 验收标准，冲突时以更严格者为准）。
- 四后端（wasm/wasm-gc/js/native）全部通过，无 unsupported（纯同步逻辑）。
- 同步更新：`07-porting-difficulties/index.md`（原型索引节登记 WI26 交付物 + WI26 行状态同步为「验收中」措辞，不声称 roadmap tick——README 侧验收后由 coordinator 记 ✅）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不做生产级 API 冻结/发布（原型即验收）。
- 不合并 `_tmp/` 旧 scratch（它们保留为历史证据，原型以本包为准）。
- 不处理 WI27+ 难点。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `implementation-only change`（原型代码）
- Owner Docs: `docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`、`03-value-and-numeric-model.md`（两份 §6 验收标准）、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（原型实现；验收标准已在方案中写死）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`。
- 新包布局随仓库既有 `examples/<topic>/` 惯例（moon.pkg + 源文件 + 内联/黑盒测试）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 原型包实现

Targets: `examples/prototypes/value_and_errors/`
Skill: none

- [x] Add: 创建包 `examples/prototypes/value_and_errors/`（moon.pkg + 错误模型源文件 + Value/Dec 源文件 + 内联测试）：错误模型 = 域 suberror（BizError 变体）+ `ErrCtx{code,status,seq,loc,params,bizFatal,notRollback}` 载荷 + `catch` 边界降级 `Result[T,FailureBean]`；数值 = `Value` enum（VNull/VBool/VInt/VDec/VStr/VList/VMap）+ `Dec{unscaled,scale}`（HALF_UP）+ 提升表 + `dec_compare`/`value_eq` 双轨 equals。实现以两份方案 §5 的已验证设计为准（scratch 代码可移植整合）。
- [x] Proof: `moon check --deny-warn`（根，含新包）exit 0；`.mbti` 生成且 API 面与两方案 §5 签名一致（人工对照记录）。

Exit Criteria:

- [x] 原型包落盘且通过根级 moon check。
- [x] No owner-doc update required（索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 合并验收清单测试与状态同步

Targets: `examples/prototypes/value_and_errors/`（测试补全）, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: 补全合并验收测试（两方案 §6 合并子集，逐条对应）：① 错误模型——域错误 raise 传播/边界 catch 降级 Result/位置信息保留在 FailureBean/错误分类可判定单测/**rollback 语义（notRollback 标志 → should_rollback 判定）正反例**（owner A-5）/**错误码注册表**（error-code registry：错误码→ErrCtx 构造的注册函数 + 重复注册检测；owner §6 WI26 定义项）/**ErrorCodeMapping 映射层**（域错误 → FailureBean 的映射函数，owner §6 WI26 定义项）；② 数值——100 组定点 round-trip（字符串→Dec→字符串恒等）/**提升表 9×9 全格逐格差分**（owner A-4 明文：int/dec/str/bool/null/list/map 等全格组合）/**HALF_EVEN 银行家舍入差分**（owner A-7，与 HALF_UP 对比向量）/**非数值逃逸口断言**（`promote(VStr, VInt) == None` 类，owner A-8）/equals-with-scale 陷阱双断言（结构 Eq false + value_eq true）/JSON 往返恒等（含 2^53+1 repr）；③ Value——null/bool/int/dec/str/list/map 全变体构造与 match 穷尽。
- [x] Proof: `moon test --target all` 四后端全通过无 unsupported；测试计数与清单条目数对照记录。
- [x] Fix: `07-porting-difficulties/index.md`：原型索引节登记 `examples/prototypes/value_and_errors/`（含包路径/内容/WI26 映射/状态 ✅）；WI26 行状态同步（「验收中」措辞，不声称 roadmap tick）。
- [x] Proof: 全部 verify 命令 exit 0；引用无悬空。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI26 记录（包布局、测试数、四后端结果）。

Exit Criteria:

- [x] 合并验收清单全部条目有对应测试且通过；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi26-executor

## Draft Review Record

- dispatch review #review-20261223-wi26-value-errors-prototype-1-31c8e2b5 to wi26-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi26-value-errors-prototype-1-31c8e2b5
  - 无 blocking。P2 ×4 已采纳：rollback 语义测试纳入（owner A-5）；提升表扩为 9×9 全格差分（owner A-4 明文）；HALF_EVEN 差分 + 非数值逃逸口断言纳入（owner A-7/A-8）；错误码注册表 + ErrorCodeMapping 映射层纳入手写交付，自动生成器裁定挂起（记入 Deferred But Adjudicated，reopen trigger WI29）。Nit ×1 已采纳：状态措辞统一为「验收中」。

## Verification

- pass moon-check 20261223-2325 exit=0 payload=14c9f76da0a74ca08d1f9c65d5ed7c41b1e7c430135b9b4d783dada856f8aab8
- pass moon-test 20261223-2325 exit=0 payload=14c9f76da0a74ca08d1f9c65d5ed7c41b1e7c430135b9b4d783dada856f8aab8
- pass age-docs 20261223-2325 exit=0 payload=14c9f76da0a74ca08d1f9c65d5ed7c41b1e7c430135b9b4d783dada856f8aab8
- payload 14c9f76da0a74ca08d1f9c65d5ed7c41b1e7c430135b9b4d783dada856f8aab8 base=528bab2adcdbcf93a205b3d89d4ada97c1bb46b8 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/plans/porting-difficulties/2026-12-23-2320-wi26-value-errors-prototype-plan.md","docs/roadmaps/porting-difficulties-roadmap.md","examples/prototypes/value_and_errors/error_model.mbt","examples/prototypes/value_and_errors/moon.pkg","examples/prototypes/value_and_errors/value_numeric.mbt"]

## Closure

- dispatch audit #audit-20261223-wi26-value-errors-prototype-1-19e4d0aa to wi26-auditor
- accepted #audit-20261223-wi26-value-errors-prototype-1-19e4d0aa payload=14c9f76da0a74ca08d1f9c65d5ed7c41b1e7c430135b9b4d783dada856f8aab8 ownership=whole-files
  - 结论：八节计划全项落地；原型包 examples/prototypes/value_and_errors/ 落盘（error_model.mbt + value_numeric.mbt + moon.pkg）；17 内联测试四后端独立复跑全通过（54/53+1/56/53+2，unsupported 全为 WI9 登记基线且在包外）；合并验收清单逐项覆盖（100 组 round-trip 含负数/9×9 全格/HALF_EVEN 差分/逃逸口断言/equals-with-scale 双断言/rollback 正反例/注册表重复检测/ErrorCodeMapping）；.mbti 签名与两 owner §5 对照一致（get_param Value? 为 03-doc §6 合流注记的有意偏差）；pkg.generated.mbti 经 gitignore 不入 payload 合规；索引原型节登记 + WI26 行「验收中」；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI26 tick（digest 归一化收敛）；nit（get_param Value? 有意偏差已在代码注释与日志登记）不处置。

## Deferred But Adjudicated

- 半径裁定（评审采纳项 4）：owner `01-error-model.md` §6 中「错误码注册表生成」若指从语料 ErrorCode 配置自动生成器，超出本原型范围——本原型交付**手写注册表函数 + 映射层**（上述清单 ①），自动生成器记为后续项（reopen trigger：WI29 delta_merge 原型需要批量错误码时）。其余评审项全部纳入清单。
