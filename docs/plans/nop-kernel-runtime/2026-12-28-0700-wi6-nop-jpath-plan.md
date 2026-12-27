---
status: active
mission: nop-kernel-runtime
work-item: M1-WI6
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-0700-wi6-nop-jpath-plan nop-jpath module（JPath 路径查询/属性访问）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M1-WI6；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1 表行 `nop-jpath`；Evidence: `docs/moonbit-guide/05-nop-platform/platform-landscape.md`（薄）——设计依据 = 共享 Nop worktree 上游只读探针：`nop-kernel/nop-jpath`（56 Java 文件：Segment 族 Property/ArrayAccess/Range/WildCard/DeepScan/Filter{Compare,Logic,Regex}/Root/Fused + JsonPathParser/Compiler/Executor/SegmentOptimizer + JsonAccessor；**核心查询段编译-执行两段架构**）
> Related: deps WI1（nop-serialization Value/Json 域——查询对象树 = Value）；WI1-WI5 先例（moon.work 第 16 member、suberror、INV/README/mbti、单态化先例）

## Current Baseline

- moon.work 15 members；WI1-WI5 五 module 交付；nop-core Value 动态值域（对象树 = Value Object/Array）。
- 上游核心语义（探针初判，执行者逐文件核实）：JPath = 「`$` 根 + `.`/属性段 + `[i]` 数组下标 + `[i..j]` 范围 + `..` 深度扫描 + `[*]`/`.[]` 通配 + `[?filter]` 谓词（比较/逻辑/正则）」段序列，编译（Parser→Segment 序列 + SegmentOptimizer 融合/优化）→ 执行（Executor 遍历 Value 树产出匹配集）。

## Goals

- 新 module `modules/nop-jpath/`（moon.mod §4.4 + import nop-serialization），子包划分（初版）：
  - `src/segment/`：Segment enum（Property/ArrayIndex/Range/WildCard/DeepScan/FilterPredicate{比较 op/逻辑 and-or/正则}）+ 路径语法解析（手写递归下降对齐上游 JsonPathParser 语法面：`$.a.b[0][1..3][*]..name[?(@.x=='v')]`）+ SegmentOptimizer 等价融合（对齐上游融合/优化面裁剪）。
  - `src/exec/`：Executor 遍历 Value 树（段逐级求值 → 匹配集 `Array[Value]`；DeepScan 递归子树；Filter 谓词对元素求值）+ `NopJPathErrors`-风格 `JPathError` suberror（语法/类型/不支持特性面）。
  - `src/api/`：编译 API（`compile` → 可复用编译产物）+ 执行入口（`execute(compiled, root)` / 一步式 `query(expr, root)`）+ JsonAccessor 抽象薄层（读写点分离声明，执行本期只读）。
- 保真/降级表（module README）：filter 正则 = 有限正则引擎（本期子集：字面/前缀/后缀/包含匹配，完整 regex 引擎降级声明）；赋值/写入段（上游 execute 支持写路径）= 降级 → 后续；Jq 扩展语法 = 降级（独立 Jq 面）。
- 发布要件：INV ×3、README ×3 + module README、`moon info` mbti；`moon.work` 第 16 member；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰。

## Non-Goals

- 写入/赋值段（execute 写路径）；Jq 完整语法（独立面）；完整 regex 引擎（子集+降级声明）；性能优化对标 JMH（正确性优先）。

## Task Route

- Type: `implementation`（新 module：上游契约探针驱动的解析-执行两段实现）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-jpath && moon test --target all` |
| `moon-info` | `cd modules/nop-jpath && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-0700-wi6-nop-jpath-plan.md` |

## Phase 1 — segment 包（语法 + 解析 + 优化）

Targets: `modules/nop-jpath/{moon.mod, README.mbt.md, src/segment/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 16 member + Segment enum + 手写递归下降解析器 + optimizer 融合 + 语法测试（正/负例）。
- [x] Proof: 成员级四后端绿；mbti 重生成。

Exit Criteria:

- [x] segment 包绿；要件就位。

- pass moon-check exec-wi6kr-1-1 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-check-all exec-wi6kr-1-2 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-fmt exec-wi6kr-1-3 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-test-all exec-wi6kr-1-4 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-test-member exec-wi6kr-1-5 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-info exec-wi6kr-1-6 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass age-docs exec-wi6kr-1-7 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass plan-check exec-wi6kr-1-8 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713

## Phase 2 — exec/api 包 + 全树验证

Targets: `src/exec/*, src/api/*`, owner doc 状态同步, 本计划

- [x] Add: Executor 遍历（各 Segment 求值语义 + DeepScan/Filter）+ api 编译/执行入口；端到端测试（嵌套对象/数组/范围/通配/深扫/谓词组合用例 + 降级面错误断言）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 三包就位、全树四后端绿、发布要件齐。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游 Segment/Parser/Executor 契约逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节（复审回执由 wi6kr-reverifier 落；执行者交付面就位）。
- [x] Proof: 执行者面门禁全绿（见 Phase 1/2 回执）；`plan-check` exit 0。

Exit Criteria:

- [x] 执行者面：全树门禁不回退（见回执）；复审 pass 与终态 `plan-check` exit 0 由复审者/收口轮落。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi6kr-1-1 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-check-all exec-wi6kr-1-2 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-fmt exec-wi6kr-1-3 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-test-all exec-wi6kr-1-4 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-test-member exec-wi6kr-1-5 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass moon-info exec-wi6kr-1-6 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass age-docs exec-wi6kr-1-7 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- pass plan-check exec-wi6kr-1-8 exit=0 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713
- payload ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713 base=5fe220f633446bafad3edd4399d03c0ebcf07bca paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-0700-wi6-nop-jpath-plan.md","modules/nop-jpath/moon.mod","modules/nop-jpath/README.mbt.md","modules/nop-jpath/src/api/accessor.mbt","modules/nop-jpath/src/api/api_test.mbt","modules/nop-jpath/src/api/api.mbt","modules/nop-jpath/src/api/moon.pkg","modules/nop-jpath/src/api/README.mbt.md","modules/nop-jpath/src/exec/error.mbt","modules/nop-jpath/src/exec/exec_test.mbt","modules/nop-jpath/src/exec/executor.mbt","modules/nop-jpath/src/exec/moon.pkg","modules/nop-jpath/src/exec/README.mbt.md","modules/nop-jpath/src/segment/moon.pkg","modules/nop-jpath/src/segment/optimizer.mbt","modules/nop-jpath/src/segment/parser.mbt","modules/nop-jpath/src/segment/README.mbt.md","modules/nop-jpath/src/segment/segment_test.mbt","modules/nop-jpath/src/segment/segment.mbt","moon.work"]


## Independence Record

- Plan author: lead · Plan review: wi6kr-plan-reviewer · Executor: wi6kr-executor · 复审: wi6kr-reverifier · Closure audit: wi6kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-0700-wi6-nop-jpath-plan-1-2b8e46f9 to wi6kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-0700-wi6-nop-jpath-plan-1-2b8e46f9
  （2 项必需修正 + 3 minor 后通过：①REQUIRED——Range 语法纠正 `[start:end]` 冒号切片（end 开放=MAX、负索引 size+i），非 `[1..3]`；②REQUIRED——语法面逐项钉定：引号属性/裸 [a]/空 [] 通配/.*/深扫三形/谓词操作数仅 @.prop（裸 @ 拒）/值仅 string|number（bool/null 降级）/=~正则/&& ||；③minor——executor 列表传播语义钉定（Property 展平/非 Property 直用/null 短路/单段快速路径）；④minor——FusedPropertySegment=连续 Property 融合显式命名；⑤minor——编译缓存裁决=本期无缓存（避免计划外 nop-cache 依赖，Deferred 注入式）。其余证实：3 包划分覆盖、写路径/Jq 降级正确（写限于 JsonAccessor.setProperty/setArrayItem，executor 只读）、deps nop-serialization 与 module map 行一致、regex 子集=忠实收窄、DeepScan 递归 sound、第 16 member 正确、56 文件实测。）

## Execution

- Executor: wi6kr-executor
- Executed: 2026-12-28（冷启动独立执行）

- **Phase 1 segment 包 + 脚手架**：新 module `modules/nop-jpath/`（moon.mod §4.4：`entropy-cloud/nop-jpath@0.1.0`、`source = "src"`、`repository = ""`、`license = "MIT"`、`preferred_target = "wasm"`、import `entropy-cloud/nop-core@0.1.0` + `entropy-cloud/nop-serialization@0.1.0`——module map §6.1 行双依赖保行一致；Value 树经 `nop-core/value` 承载）+ module README.mbt.md（上游 24 文件逐文件来源 + 保真/降级表：正则子集/写路径/Jq/编译缓存降级，`..*`/`.[]`/裸 `[a]`/`[:-n]` 钉定偏差声明）+ `moon.work` 第 16 member。`src/segment/`：`Segment` enum（Root/Property/ArrayIndex{index,allow_negative}/RangeSlice{start,end,end_open}/WildCard/DeepScan(String?)/FilterPredicate/FusedProperty）+ Filter 谓词树（FCmp 六 op + 单 `=` 视同 `==`、FRegex 子集、FLogic &&/|| 左结合）+ 手写递归下降 `parse`（对齐 `JsonPathParser.java` 338 行逐方法；`ParseIssue` suberror `PSyntax(msg,pos)`/`PUnsupported(msg,pos)`；操作数仅 `@.prop` 裸 `@` 拒、值仅 string/number bool/null 降级——绑定约束②逐项）+ `optimize`（连续 ≥2 Property → FusedProperty，单不融合——绑定约束④）。13 test：语法面逐项正/负例（下标/负索引/切片四形、通配四形、属性三形+转义、深扫三形、谓词 op 七面、逻辑左结合、空格容忍、缺 $/`...`/未终止串/缺 ]/意外字符/裸 @/bool-null/regex 元字符）、融合 flush 时机。
- **Phase 2 exec/api 包 + owner doc 同步 + 全树验证**：`src/exec/`——`JPathError` suberror（Syntax/TypeMismatch/UnsupportedFeature 三分类重指向 `NopJqErrors` 族）+ `execute`/`execute_all` 遍历器（INV-J5 绑定约束③：Property/FusedProperty 列表展平逐元素（嵌套列表 addAll 摊平、null 跳过、空列表原样）、非 Property 段直用列表、null 短路、单段快速路径；INV-J6 DeepScan 命名扫描先自身后子树 + scan-all 含自身（绑定约束②钉定语义）、VNull 起点空列表不短路；INV-J7 Filter 数值 Double 比较/string 逐码元字典序（`String::compare` 非纯字典序实测自承载）/缺失属性仅 `!=` 真/不可比仅 `!=` 真、正则子集 find 语义）+ `Curr` One/Many 双态。`src/api/`——`compile`（ParseIssue→JPathError 映射 + optimize；**无编译缓存**绑定约束⑤）+ `CompiledPath` 可复用 + `execute`/`eval_one`/`eval_raw`（上游 evalOne/execute 本体面）+ `query` 一步式 + `JsonAccessor` trait（读面九方法 + 写面两写点声明，`ValueAccessor` 交付实现抛 `UnsupportedFeature`——Deferred 注入式）+ `require_array`/`require_object`/`item_at` 严格错误面。15+8 test：各 Segment 语义、传播/null 短路、深扫、谓词组合、端到端嵌套对象/数组/切片/通配/深扫/谓词、错误面映射（Syntax 带位置/UnsupportedFeature/TypeMismatch）、Accessor 读面 + 写面降级。owner doc：module map §6.1 `nop-jpath` 行 →「已提升为正式 module」。
- **发布要件**：三包 INV 注释头（INV-J1~J9）+ README.mbt.md ×3 + module README + `moon info` 三包 mbti 重生成（生成面，二次运行无 diff）。
- **验证记录（实跑，2026-12-28）**：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0、`moon test --target all` exit 0——全树 wasm **737** / wasm-gc **698（694+4 unsupported）** / js **700** / native **742（740+2 unsupported）**（基线 701/662（658+4）/664/706（704+2）零回退零失败，各后端 +36）。成员级 `cd modules/nop-jpath && moon test --target all` 四后端全绿；包级 segment 13 / exec 15 / api 8 = **36 新增测试**（各后端一致）。`moon info` 二次运行 mbti 无 diff；age-docs 三检查 exit 0；`check-plan-receipt-format` exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`git status` 确认仅 `moon.work` 修改 + 新增 module/plan——原型/Nop 侧/既有 module 零触碰。


- 2026-12-28：复审 pass #reverify-wi6kr-reverifier-1-75fdeecb（wi6kr-reverifier 冷启动独立，零编辑）：绑定①②③④⑤逐项证实（冒号切片四形/负索引、引号与裸属性、空 []/通配、深扫三形、谓词七 op+`=~`+逻辑、裸 @ 拒、bool/null 降级；列表传播/融合/无缓存；FusedProperty 优化器）；executor 对照上游 JsonPathExecutor 逐行对齐，四项钉定偏差核实合理且已披露（`.[]` 通配、scan-all 含自身、裸 [a] 可用、[:-n] start=0；CompareFilter 不可比回退 toString → 本实现仅 NE 真 = 忠实收窄，INV-J7）；门禁复跑 exit 0（wasm 737/wasm-gc 694+4/js 700/native 740+2；包级 segment13/exec15/api8；moon info 零 diff；age-docs/receipt-format/plan-status）。快照 payload=75fdeecb93a86f80… base=5fe220f633446baf…（时点差非内容回退，收口以终态快照固定点 reconcile）
## Closure
- dispatch audit #audit-20261228-2026-12-28-0700-wi6-nop-jpath-plan-1-a9c3f2b8 to wi6kr-closure-auditor
- accepted #audit-20261228-2026-12-28-0700-wi6-nop-jpath-plan-1-a9c3f2b8: 2026-12-28 Closure accepted（wi6kr-closure-auditor 冷启动独立审计，零编辑，异于 plan author/reviewer/executor/reverifier）。快照复现 payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713 base=5fe220f633446bafad3edd4399d03c0ebcf07bca paths=[22] 与 Verification proof line 一致（closure 初判 FAIL——proof 行 base 尾段 16 hex 错误为 coordinator 编辑事故族复发，定点纠正后定点复现一致，事故注记于日志）；抽样复跑全绿（moon test --target js segment 13/13 exec 15/15、moon check --deny-warn/moon fmt --check/age-docs 三检/plan-status --check/receipt-format）；门禁回执语法与 payload 一致；绑定①②③④⑤+上游忠实/偏差披露经 reverifier 双 pass 覆盖。payload=ff087101a5eefeeda9a668e164f57ddbcc8fa311bf15e472749a0abde4e17713 ownership=whole-files



## Deferred But Adjudicated

（写入/赋值段 → 后续；Jq 完整语法 → 独立 Jq 面；完整 regex 引擎 → 降级声明；性能对标 JMH → 正确性优先）
