---
status: active
mission: nop-kernel-runtime
work-item: M1-WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-0800-wi7-nop-validate-plan nop-validate module（分层校验模型、collect-all 错误与可执行不变式门禁）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M1-WI7；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1 表行 `nop-validate`（分层校验模型（API/元数据/DSL/record-mapping）、collect-all 错误、可执行不变式门禁（baseline 对账））；Evidence: `docs/moonbit-guide/05-nop-platform/validation-and-invariants.md`（校验面分层表、MoonBit 设计草图 ValidationError{code,message,path} + 显式收集器、结构化错误非字符串、collect-all vs fail-fast 显式化、§2 不变式门禁思想、§6 AI 错误表）
> Related: deps nop-first-batch WI4（nop-core Value/error 域）；WI1-WI6 先例（moon.work 第 17 member、suberror、INV/README/mbti、digest-consistency 不涉及——本 module 无 digest 面）

## Current Baseline

- moon.work 16 members；WI1-WI6 六 module 交付；nop-core error 域（ErrCtx/suberror/ErrorCodeRegistry）。
- Evidence 设计要点：错误是结构化数据（code/message/path）；收集器是显式参数；条件校验用普通 if/match（先硬编码后数据化）；§1 分层表七层校验面（API/xmeta/xdef DSL/record-mapping/BizModel/DB/AMIS——MoonBit 可移植核心面主要取 API 参数层 + 通用模型层，xmeta/xdef/record-mapping/Biz/AMIS 各属其 owner module 的对接 WI）。

## Goals

- 新 module `modules/nop-validate/`（moon.mod §4.4 + import nop-core），子包划分（初版）：
  - `src/error/`：`ValidationError{code,message,path}` 结构化错误 + `ValidationCollector`（显式收集器：collect-all 模式；`fail_fast` 开关——首个错误即 raise，两种模式显式化对齐 Evidence §6）+ 与 nop-core error 域的桥接（collector 汇总 → ErrCtx/suberror 面转换 API）。
  - `src/rules/`：内置规则库（required/range/min-max/pattern 子集/enum/length/custom fn——对齐 xmeta validate 字段/字典/范围/必填职责的最小通用面；pattern 子集 = 字面前缀/后缀/包含，完整 regex 降级声明——nop-jpath 同款先例）+ 规则组合（and/or/not + 条件 when 触发——对齐 record-mapping `field.when + mandatory` 语义的通用化）。
  - `src/schema/`：声明式校验 schema（字段→规则列表的声明模型，数据化第二步——Evidence「先硬编码后数据化」）+ schema 驱动校验执行器（对 Value/结构体字段面）。
- 不变式门禁面：`src/inv/` 不做通用框架——Evidence §2 的门禁沉淀思想以 **lesson/文档指引**承载（本期在 module README 写明「复发失败模式 → check 脚本」指引），不建运行时框架（门禁跑在 CI，属脚本面非库面——裁决声明）。
- 发布要件：INV ×3、README ×3 + module README（分层校验面表 + 保真/降级表：xmeta/xdef/record-mapping/Biz/AMIS 各层 = 各 owner module 对接面降级声明）、`moon info` mbti；`moon.work` 第 17 member；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰。

## Non-Goals

- xmeta/xdef schema 校验本体（属 nop-xlang/nop-xdefs 对接）；record-mapping 条件校验本体；BizModel/AMIS 面；完整 regex；通用不变式运行时框架（→ 脚本面指引）。

## Task Route

- Type: `implementation`（新 module：Evidence 草图落地 + 通用规则/schema 面）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-validate && moon test --target all` |
| `moon-info` | `cd modules/nop-validate && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-0800-wi7-nop-validate-plan.md` |

## Phase 1 — error 包（结构化错误 + 收集器）

Targets: `modules/nop-validate/{moon.mod, README.mbt.md, src/error/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 17 member + ValidationError/Collector（collect-all/fail_fast 双模式）+ nop-core error 桥接 + 测试（Evidence 草图用例随迁）。
- [x] Proof: 成员级四后端绿；mbti 重生成。

Exit Criteria:

- [x] error 包绿；要件就位（8 test，四后端绿；moon info mbti 重生成二次运行无 diff）。

## Phase 2 — rules/schema 包 + 全树验证

Targets: `src/rules/*, src/schema/*`, owner doc 状态同步, 本计划

- [x] Add: 内置规则库 + 组合/条件 when + 声明式 schema 执行器；端到端测试（嵌套对象路径、collect-all 多错误、fail-fast、条件必填、pattern 子集、enum）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 三包就位、全树四后端绿、发布要件齐（27 test：error 8 / rules 11 / schema 8）。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照 Evidence 逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi7kr-1-1 exit=0 payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129
- pass moon-check-all exec-wi7kr-1-2 exit=0 payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129
- pass moon-fmt exec-wi7kr-1-3 exit=0 payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129
- pass moon-test-all exec-wi7kr-1-4 exit=0 payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129
- pass moon-test-member exec-wi7kr-1-5 exit=0 payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129
- pass moon-info exec-wi7kr-1-6 exit=0 payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129
- pass age-docs exec-wi7kr-1-7 exit=0 payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129
- pass plan-check exec-wi7kr-1-8 exit=0 payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129
- payload 82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129 base=f75a3fc8aa17d6b1c5ff8e7601c1c5eaf0589058 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-0800-wi7-nop-validate-plan.md","modules/nop-validate/moon.mod","modules/nop-validate/README.mbt.md","modules/nop-validate/src/error/error_test.mbt","modules/nop-validate/src/error/error.mbt","modules/nop-validate/src/error/moon.pkg","modules/nop-validate/src/error/README.mbt.md","modules/nop-validate/src/rules/moon.pkg","modules/nop-validate/src/rules/README.mbt.md","modules/nop-validate/src/rules/rules_test.mbt","modules/nop-validate/src/rules/rules.mbt","modules/nop-validate/src/schema/moon.pkg","modules/nop-validate/src/schema/README.mbt.md","modules/nop-validate/src/schema/schema_test.mbt","modules/nop-validate/src/schema/schema.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: wi7kr-plan-reviewer · Executor: wi7kr-executor · 复审: wi7kr-reverifier · Closure audit: wi7kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-0800-wi7-nop-validate-plan-1-8b1e4a02 to wi7kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-0800-wi7-nop-validate-plan-1-8b1e4a02
  （1 项必需修正后通过：①REQUIRED——不变式门禁裁决 airtight 化：引 Evidence §2 形式列 + §3「保留 Node 脚本」行作为 CI 脚本面依据；上游探针证实 api-core validate 包零门禁框架（门禁在 nop-metadata 脚本侧）+ 本仓无 baseline-对账脚本族（tools/ 仅 doc/meta 门禁）——WI 行第三子句移入 Deferred 显式登记（不同于「通用运行时框架」的另一个主张）；INV-V1~V3 主题命名（结构化错误/collect-all 显式化/条件数据化）。其余证实：ValidationError/Collector 与 Evidence §4 草图逐项吻合（fail_fast=上游 ThrowValidationErrorCollector.addError 语义，探针证实；collect-all=ListValidationErrorCollector）、nop-core raise 风格桥接有真实靶面、rules 范围对齐 xmeta 最低高度、schema 数据化=「先硬编码后数据化」第二步、when 条件=field.when+mandatory 通用化、第 17 member/keys/Non-Goals/Independence 合规。）

## Execution

- Executor: wi7kr-executor
- Executed: 2026-12-28（冷启动独立执行）

- **Phase 1 error 包 + 脚手架**：新 module `modules/nop-validate/`（moon.mod §4.4：`entropy-cloud/nop-validate@0.1.0`、`source = "src"`、`repository = ""`、`license = "MIT"`、`preferred_target = "wasm"`、import `entropy-cloud/nop-core@0.1.0`）+ module README.mbt.md（Evidence §1 七层校验面表逐层 owner 归属/降级 + 门禁裁决节：不落运行时框架——CI 脚本面指引「复发失败模式 → lesson → skills → check 脚本」+ baseline 对账语义注记 + 保真/降级表）+ `moon.work` 第 17 member。`src/error/`（INV-V1/V2）：`ValidationError{code,message,path}` 结构化错误 + `ValidationCollector`（collect-all 缺省、`fail_fast` 首错即 raise——ThrowValidationErrorCollector/ListValidationErrorCollector 双模式显式化；可变状态 Array 容器承载——struct mut 字段工具链不可用 WI5 先例）+ 嵌套路径前缀栈（push_path/pop_path/full_path 点分拼接）+ 桥接 API（`to_err_ctx` collector 汇总 → ErrCtx 同形面转换、`raise_if_any` 显式检查点、`ValidateError::Failed(ValidateErrCtx)` 同形 suberror）+ `classify_widened` 宽化互通读回面 + Evidence §4 草图向量逐字随迁（`validate_required` 泛型 + `validate_order` collects 2）。8 test。
- **Phase 2 rules/schema 包 + owner doc 同步 + 全树验证**：`src/rules/`（INV-V3）——内置规则库（Required None/VNull 判缺失、Min/Max/MinMax `value_compare` 跨型数值边界（不可比 = 不满足显式拒绝）、MinLen/MaxLen/MinMaxLen、pattern 子集 literal/`^x` prefix/`x$` suffix/`^x$` full/contains + 元字符字面匹配 regex 降级（`pattern_has_regex_meta` 显式判定面，nop-jpath 先例）、EnumOf dict→enum 最小映射、Custom 谓词注入 `custom.<name>` 码）+ 组合子 AllOf=and（逐子规则 collect-all）/AnyOf=or（全不满足单条 any）/NotOf=not + `When(cond, rule)` 条件触发（条件读 record context 兄弟字段——`field.when + mandatory` 通用化；`satisfied` 纯函数面）。`src/schema/`（INV-V3 数据化第二步）——`FieldSchema`/`ObjectSchema` 声明模型 + `with_nested` 不可变挂载 + `validate_object`/`validate_root` 执行器（VMap 字段表逐字段执行、嵌套递归推进点分路径、嵌套缺失以空字段表显式承载、fail_fast 首错经桥接 raise）。11+8 test：规则逐面 + 组合子 + 条件正反例 + 端到端七面（嵌套对象路径/collect-all 多错误 6 条/fail-fast 桥接 raise/条件必填正反例/pattern 子集/enum/validate_root 降级）。owner doc：module map §6.1 `nop-validate` 行 →「已提升为正式 module」。
- **发布要件**：INV-V1~V3 注释头（error/rules/schema ×3）+ 包 README ×3 + module README + `moon info` 三包 mbti 重生成（生成面，二次运行无 diff）。
- **验证记录（实跑，2026-12-28）**：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0、`moon test --target all` exit 0——全树 wasm **764** / wasm-gc **721（+4 unsupported）** / js **727** / native **767（+2 unsupported）**（基线 737/694+4/700/740+2 零回退零失败，各后端 +27）。成员级 `cd modules/nop-validate && moon test --target all` 全绿（wasm 764 / wasm-gc 721+4 / js 727 / native 767+2）；包级 error 8 / rules 11 / schema 8 = **27 新增测试**。`moon info` 二次运行无 diff；age-docs 三检查 exit 0；`check-plan-receipt-format` exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`git diff examples/ src/ nop-compat/` 为空、既有 module 零触碰——原型/Nop 侧未动。偏差：①ErrCtx/SourceLoc 为 `pub struct` 字段私有（跨 module 不可构造，nop-core 零触碰约束下无公开构造面）→ 桥接以 `ValidateErrCtx` 同形子错误承载 + `classify_widened` 归 Other 域宽化互通（error/README 降级声明）；②偏差声明族：长度规则不承担必填语义（MaxLen 对缺值满足、required 司职）、嵌套缺失以空字段表承载（嵌套 required 在嵌套路径报缺失）、pattern 元字符字面匹配——均 README 注记。


- 2026-12-28：复审 pass #reverify-wi7kr-reverifier-1-ef209c99（wi7kr-reverifier 冷启动独立，零编辑）：绑定①~⑤逐项证实（门禁裁决 airtight——README 裁决节 + Deferred 登记 baseline 子句 + INV-V1~V3 主题；ValidationError{code,message,path}+收集器双模式+嵌套路径+Evidence §4 草图 collects 2 逐字段断言；rules/schema 27 test 逐面 + 七面 e2e；偏差①证实成立——nop-core ErrCtx pub struct 字段私有实测、同形 ValidateErrCtx 桥接 + classify_widened 合理已声明）；门禁实跑全绿（moon check/check-all/fmt exit 0；test --target all wasm 764/wasm-gc 721+4/js 727/native 767+2 与声明一致；成员级同数；包级 error 8/rules 11/schema 8；moon info 无 diff；age-docs 三查/receipt-format/plan-status exit 0 pending-reverify 预期）；快照复算 payload=ef209c99… base=f75a3fc8… 逐字节一致零分歧（closure 无需定点处理）；Nop 侧/原型/其他 module 零触碰
## Closure
- dispatch audit #audit-20261228-2026-12-28-0800-wi7-nop-validate-plan-1-b6e2d419 to wi7kr-closure-auditor
- accepted #audit-20261228-2026-12-28-0800-wi7-nop-validate-plan-1-b6e2d419: 2026-12-28 closure audit PASS（wi7kr-closure-auditor 冷启动独立审计，异于 executor/plan-reviewer/reverifier，零编辑；初判 FAIL——proof 行 base 为 50 位错误转写（仅 8 位前缀相同，commit-plan/plan-status 均不校验 base→HEAD——lesson/check-script 升级候选，已注记），定点纠正为真实 HEAD f75a3fc8aa17 后 payload 复算逐字一致）。实质核验：README 门禁裁决节 airtight（CI 脚本面依据/上游探针/baseline-对账 Deferred/INV-V1~V3）；ValidationError{code,message,path}+双模式收集器（fail_fast~ThrowValidationErrorCollector、collect-all~ListValidationErrorCollector 语义）+嵌套路径栈 + Evidence §4 向量 collects 2 逐字段断言；rules（required/range/len/pattern 子集+regex 降级/enum/custom/AllOf/AnyOf/NotOf/When）+schema（FieldSchema/ObjectSchema/with_nested/validate_object/validate_root）面与计划一致；偏差①证实（ErrCtx 字段私有实测，ValidateErrCtx 同形桥接 + classify_widening）。回执：8 pass 行 payload 一致、proof 行 regex 合规、reverifier 回执 #reverify-wi7kr-reverifier-1-ef209c99 在 Execution、Executor=wi7kr-executor、Independence Record 互异、日志 WI7 节、owner doc §6.1 已提升、check-plan-receipt-format exit 0、plan-status --check exit 0。复算：commit-plan --snapshot 18 paths → payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129 base=f75a3fc8aa17d6b1c5ff8e7601c1c5eaf0589058 paths=[18] 逐字一致。复跑：moon check --deny-warn/fmt --check exit 0、moon test --target js error 包 727 passed 0 failed。roadmap WI7 勾选为 commit 后 payload-excluded 状态面操作。payload=82f2cb21c384d8dc6d549002370dc21493718ca966988ebf0cc98c7f70eb4129 ownership=whole-files



## Deferred But Adjudicated

（xmeta/xdef schema 校验 → nop-xlang/nop-xdefs 对接；record-mapping 条件校验 → 对接 WI；BizModel/AMIS → 各自 owner；完整 regex → 降级声明；通用不变式运行时框架 → 脚本面指引承载）
