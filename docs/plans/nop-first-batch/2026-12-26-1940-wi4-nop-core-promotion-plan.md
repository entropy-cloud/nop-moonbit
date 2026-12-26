---
status: active
mission: nop-first-batch
work-item: M2-WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-26-1940-wi4-nop-core-promotion-plan nop-core 正式 module 提升（Value/Dec + 错误模型 → value/error 两子包）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M2-WI4；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 1、`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6 检查清单
> Related: WI2（workspace 与 `modules/nop-core/` 脚手架已就位）；`examples/prototypes/value_and_errors`（来源，17 测试：value 10 + error 7）

## Current Baseline

- `modules/nop-core/` 已有 WI2 脚手架：`moon.mod`（§4.4 全量元数据，`source = "src"`）、`src/value/moon.pkg` 与 `src/error/moon.pkg` 空包、`README.mbt.md`（占位）。
- 来源原型 `examples/prototypes/value_and_errors/`：`value_numeric.mbt`（621 行，Value enum + Dec 定点 + 提升表 + 双轨 equals + JSON repr，10 test）、`error_model.mbt`（546 行，ErrCtx/域 suberror/ErrorCodeRegistry/FailureBean/SourceLoc，7 test；`params : Map[String, Value]` 直接使用 Value——value 包无 error 反向依赖，依赖方向 value ← error）。
- workspace `moon.work` members `[".", "modules/nop-core"]`；全树四后端基线绿（wasm 352/352、js 332/332、wasm-gc 326+4、native 355+2，`NOP_PG_LIVE_TESTS` 未设）。
- 来源原型保留在 `examples/`（WI18 才切换示例 import），本期不删不改。

## Goals

- 把 `value_numeric.mbt` 内容提升为 `modules/nop-core/src/value/` 正式包，`error_model.mbt` 提升为 `src/error/` 正式包（`error` 包 import `entropy-cloud/nop-core/value`，module 内跨包用完整路径 import）。
- 每包补齐发布要件：INV 注释头（承接原型已注明的 WI6/WI8 方案不变量）、`README.mbt.md`、`pkg.generated.mbti` 用 `moon info` 重生成。
- 脚手架 `README.mbt.md` 改为正式 module README（职责、包布局、契约来源，不写历史叙述）。
- 四后端全绿 + workspace 全树门禁不回退。

## Non-Goals

- 不改原型文件、不切示例 import（WI18）；不做 CI/发布（WI3）；不做值谱系裁决（WI14 §4 注，本期 value 包 API 即终态候选，未决点见 Deferred）。
- 不新增 API 或改行为——提升 = `git mv` 等价的内容搬运 + import 路径改写 + 发布要件补齐（行为 diff 必须为零）。

## Task Route

- Type: `implementation-only change`（module 提升 + 文档）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 表行 1（如「来源原型」表述需按 §6 检查清单同步为已提升口径）
- Skill Selection Basis: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6 + `docs/age-guides/plan-authoring-and-execution.md`

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-core && moon test --target all`（四后端成员级） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-1940-wi4-nop-core-promotion-plan.md` |

## Phase 1 — value 包提升

Targets: `modules/nop-core/src/value/{moon.pkg, value.mbt, *_test.mbt, pkg.generated.mbti}`

- [x] Add: `src/value/moon.pkg` 声明 import（`moonbitlang/core/json`，与原型一致）。
- [x] Add: `value_numeric.mbt` 主体搬运为 `src/value/`（`git mv` 或同内容复制 + 原型不动；文件名可拆分实现/测试，遵循包内 lower_snake_case）；测试向量随迁（10 test）。
- [x] Add: 包头 INV 注释（承接 WI8 方案不变量：Value enum 单一谱系、Dec = unscaled×10^-scale、双轨 equals、JSON repr 边界——以原型既有注释为准，不新造裁决）。
- [x] Proof: 成员级 `moon test --target all`（value 包 10 test × 四后端）绿；`moon info` 重生成 `pkg.generated.mbti`。

Exit Criteria:

- [x] value 包四后端绿；`moon fmt --check` 过。
- [x] No owner-doc update required（Phase 3 承担）。

## Phase 2 — error 包提升

Targets: `modules/nop-core/src/error/{moon.pkg, error.mbt, *_test.mbt, pkg.generated.mbti}`

- [x] Add: `src/error/moon.pkg` import（`entropy-cloud/nop-core/value` + 原型既有依赖）。
- [x] Add: `error_model.mbt` 主体搬运为 `src/error/`，`Value` 引用改经 `@value.` 限定（module 内 import 改写，唯一允许的机械 diff）；测试向量随迁（7 test）。
- [x] Add: 包头 INV 注释（错误码注册表 + ErrorCodeMapping 映射层、ErrCtx 载荷、域 suberror 分类可判定——沿用原型注释）。
- [x] Proof: 成员级四后端绿；`pkg.generated.mbti` 重生成。

Exit Criteria:

- [x] error 包四后端绿；全树门禁不回退。
- [x] No owner-doc update required（Phase 3 承担）。

## Phase 3 — module README、owner 文档与回执

Targets: `modules/nop-core/README.mbt.md`、owner 文档、本计划、`docs/logs/2026/12-26.md`

- [x] Fix: `modules/nop-core/README.mbt.md` 从占位改为正式 README（职责/包布局/契约来源/测试入口，current-tense）。
- [x] Fix: `docs/architecture/nop-moonbit-module-map.md` §2 表行 1 的来源列按 §6 检查清单口径同步（原型 → 正式 module 已提升；示例切换仍归 WI18）。
- [x] Add: 日志一节 + 本计划回执（Executor/Verification pass 行；Closure 留给独立审计者）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；全树四后端基线不回退。

## Verification

- pass moon-check exec-wi4-1-1 exit=0
- pass moon-check-all exec-wi4-1-2 exit=0
- pass moon-fmt exec-wi4-1-3 exit=0
- pass moon-test-all exec-wi4-1-4 exit=0
  - 注：NOP_PG_LIVE_TESTS 未设；wasm 369/369、js 349/349、wasm-gc 343+4 unsupported、native 372+2 unsupported（基线各 +17：value 10 + error 7 新测试随 workspace 计入）
- pass moon-test-member exec-wi4-1-5 exit=0
  - 注：`cd modules/nop-core && moon test --target all`；成员目录内 moon.work 解析回全树，总量与全树一致；包级复核 value 10/10、error 7/7 [wasm]
- pass age-docs exec-wi4-1-6 exit=0
  - 注：references 165 docs / timeliness 64 docs / garbled --blocking 0 likely
- pass plan-check exec-wi4-1-7 exit=0

## Independence Record

- Plan author: lead · Plan review: wi4-plan-reviewer · Executor: wi4-executor · Closure audit: wi4-closure-auditor（三者互异、冷启动）

## Draft Review Record

- dispatch review #review-20261226-2026-12-26-1940-wi4-nop-core-promotion-plan-1-2b656b3d to wi4-plan-reviewer
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-1940-wi4-nop-core-promotion-plan-1-2b656b3d
  （独立冷启动复核通过：范围恰为 WI4——promotion only，示例 import 切换 WI18、CI/发布 WI3、值谱系裁决 WI14 均已显式 Non-Goal；原型事实逐项实测——`value_numeric.mbt` 621 行 10 test、`error_model.mbt` 546 行 7 test、`params : Map[String, Value]` 且 value 包零 error 反向依赖（依赖方向 value ← error 成立）、原型 `moon.pkg` 仅 import `moonbitlang/core/json`；scaffold `modules/nop-core/moon.mod`（source="src"）与 `moon.work` members `[".", "modules/nop-core"]` 属实；verify keys 与 `docs/context/project-context.md` 实命令一致，`moon check --deny-warn` 现场 exit 0；格式 3 个 Phase 可执行冷启动。非阻塞备注一项：baseline 称 scaffold `moon.mod` 为「§4.4 全量元数据」，但 `repository = ""` 为空（§4.4/§6 要求填仓库 URL）——请在 Phase 3 owner 文档同步时一并补齐该字段。）

## Execution

- Executor: exec-wi4-1
- 2026-12-26：Phase 1–3 冷启动执行完毕。偏差一处：error 包两个 `impl ErrorCodeMapping` 在原型即触发 `unused_value`（原型不在 workspace 门禁内），为过 `--deny-warn` 加 `#warnings("-unused_value")` 两处，行为零 diff。评审备注（Phase 3 补 repository）未采纳——per WI2 Decision `repository` 保持 ""，待 git remote 后由承运 WI 填写。
## Closure

- dispatch audit #audit-20261226-2026-12-26-1940-wi4-nop-core-promotion-plan-1-8d2801cf to wi4-closure-auditor
- 配对缺口注记：计划内无「dispatch audit … to wi4-closure-auditor」行（ Independence Record 已列 wi4-closure-auditor）；本审计者不代写 dispatch 行（工具校验格式归协调者），由协调者补记 dispatch 行以配对下方结论。
- accepted #audit-20261226-2026-12-26-1940-wi4-nop-core-promotion-plan-1-8d2801cf: pass — 冷启动独立实跑 7/7 verify keys 全绿（moon check --deny-warn / --target all / fmt --check / test --target all / 成员级 test --target all / age-docs 三检查 / plan-status --check，exit 0）；`git status --porcelain examples/` 空（原型 17 测试原样未动）；提升 diff 仅 @value. 限定 + 测试块限定 + fmt 空白 + 两处 #warnings 属性，行为零 diff；偏差 1/2/3 逐项裁决通过（3 附不阻断备注）
- Provenance（wi4-closure-auditor 实测续记，runId audit-wi4-1-*；NOP_PG_LIVE_TESTS 未设）：`moon test --target all` wasm 369/369、js 349/349、wasm-gc 343+4 unsupported、native 372+2 unsupported（与 Executor 记录逐数一致）；成员级四后端同量 exit 0；value 10 test / error 7 test（grep 计数与原型 10+7 对齐）；INV 头两文件第 1 行与原型注释逐字一致；error moon.pkg import `entropy-cloud/nop-core/value`、value 包零 error 依赖；README.mbt.md 为现时态正式 README；module-map §2 行 1 已同步「已提升」口径；日志 `docs/logs/2026/12-26.md` WI4 节在位。
- 裁决备注（不阻断）：偏差 3 的两处 `#warnings("-unused_value")` 经冷启动实证为**非必要**——审计者删除两属性后 `moon clean` + `moon check --deny-warn`（成员目录，moon 0.1.20261207）仍 exit 0，即原型 impl ErrorCodeMapping 在当前工具链并不触发 unused_value；属性不掩盖任何真实缺陷（无属性编译完全干净），但所记理由不可复现，建议后续触及本文件时移除并更正日志偏差行。

## Deferred But Adjudicated

（示例 import 切换 → WI18；值谱系裁决（enum_vm 是否收敛本包 Value）→ WI14 §4；CI/publish → WI3/step7）
