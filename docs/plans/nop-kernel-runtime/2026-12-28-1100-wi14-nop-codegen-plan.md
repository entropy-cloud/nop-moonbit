---
status: active
mission: nop-kernel-runtime
work-item: M3-WI14
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-1100-wi14-nop-codegen-plan nop-codegen module（模型驱动代码生成，输出目标可插拔）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M3-WI14；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1 表行 `nop-codegen`（模型驱动代码生成：模型→代码，输出目标可插拔）；Evidence: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`（模型为唯一源头；两条 codegen 路径：首次骨架 gen 模板 + 日常迭代 postcompile xgen；§移植结论行：codegen ✅ 移植（纯数据+树））；WI13 nop-xdefs 已交付（模型 schema 面）
> Related: deps WI13 ✓；WI1（XNode）、WI15-WI16 未交付（XPL 模板引擎——**上游 codegen 的模板执行面依赖 XPL：本期以注入渲染器契约承载，XPL 到来前用内置最小字符串模板渲染器**——Deferred 裁决，WI15 对接后可换装）；WI1-WI13 先例（moon.work 第 20 member）

## Current Baseline

- moon.work 19 members；WI1-WI13 交付；nop-xdefs 元模型面（模型 = XNode 树 + xdef schema）。
- 上游只读探针锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-kernel/nop-codegen/src/main/java/io/nop/codegen/`（41 文件——核心生成面 CodeGenTask/AbstractGenCode/CodeGenConstants/CodeGenErrors + 模板渲染经 XPL（宿主降级）+ Pom 模型族（Maven 面=宿主降级）——执行者逐文件核实并钉 worktree HEAD，ISS-0045）。

## Goals

- 新 module `modules/nop-codegen/`（moon.mod §4.4 + import nop-core + nop-serialization + nop-xdefs），子包划分（初版，按上游核心面裁剪——评审后定稿）：
  - `src/task/`：`CodeGenTask` 契约——模型集（XNode 树）+ 输出目标接口（`OutputTarget`：write(path, content)，内存/FS 注入实现）+ 生成编排（遍历模型 → 渲染器 → 输出；对齐 CodeGenTask/AbstractGenCode 的任务面）。
  - `src/render/`：渲染器契约 `TemplateRenderer`（注入）+ 内置最小字符串模板渲染器（`{{var}}`/`{{#each}}`/`{{#if}}` 子集——XPL 到来前的降级实现，WI15 对接后可换装；对齐模板驱动生成思想而非 XPL 语法）。
  - `src/gen/`：最小实用生成器示例面（由声明模型生成实体骨架文本：字段/属性/构造——对齐 AbstractGenCode 产出形态的 MoonBit 端最小落地，证明 task/render 契约可用）。
- 发布要件：INV ×3、README ×3 + module README（保真/降级表：XPL 模板执行=注入契约（内置最小渲染器为降级实现，WI15 换装）；Pom/Maven 模型族、Java/JS 语法级生成器（GenJava/GenJs）、AOP 代理、GraalVM config、ClassRenamer=宿主/Java 生态面降级；增量生成/customization 保留层=后续）、`moon info` mbti；`moon.work` 第 20 member；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰；探针钉 worktree HEAD（ISS-0045）。

## Non-Goals

- XPL 模板引擎本体（WI15）；Pom/Maven 模型族；Java/JS 语法级代码生成器；AOP/GraalVM 面；增量生成与保留层合并算法（后续）。

## Task Route

- Type: `implementation`（新 module：契约/编排纯实现 + 降级渲染器）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-codegen && moon test --target all` |
| `moon-info` | `cd modules/nop-codegen && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-1100-wi14-nop-codegen-plan.md` |

## Phase 1 — task/render 包

Targets: `modules/nop-codegen/{moon.mod, README.mbt.md, src/task/*, src/render/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 20 member + OutputTarget/CodeGenTask 编排 + TemplateRenderer 契约 + 内置最小渲染器 + 测试（探针 HEAD 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 钉于 README/INV 注释；CodeGenTask=Maven 薄包装不映射——锚点重正为 XCodeGenerator extends TemplateFileGenerator 面）。exec-wi14kr-1。
- [x] Proof: 成员级四后端绿（wasm 858 / wasm-gc 815+4 / js 821 / native 861+2，各后端 +39）；三包 mbti 经 `moon info` 重生成。exec-wi14kr-1。

Exit Criteria:

- [x] task/render 绿；要件就位（INV/README/mbti ×3 在案）。

## Phase 2 — gen 包 + 全树验证

Targets: `src/gen/*`, owner doc 状态同步, 本计划

- [x] Add: 实体骨架生成器（模型→文本）+ 端到端测试（XNode 模型 → 生成文本断言；换装点演示：注入 stub 渲染器；gen 三 import 全真实接线——nop-serialization=模型解析入口/nop-xdefs=schema 校验/nop-core=Value scope 域；moon.mod 另列 nop-validate=ValidationCollector 承载所需，labeled 增列声明）。exec-wi14kr-1。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（wasm 858 / wasm-gc 815+4 / js 821 / native 861+2，各后端 +39，WI13 基线 819/776+4/782/822+2 零回退）；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 三包就位、全树四后端绿、发布要件齐。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游契约逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节（复审 pass 留 wi14kr-reverifier 回执位）。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi14kr-1-1 exit=0 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b
- pass moon-check-all exec-wi14kr-1-2 exit=0 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b
- pass moon-fmt exec-wi14kr-1-3 exit=0 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b
- pass moon-test-all exec-wi14kr-1-4 exit=0 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b
- pass moon-test-member exec-wi14kr-1-5 exit=0 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b
- pass moon-info exec-wi14kr-1-6 exit=0 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b
- pass age-docs exec-wi14kr-1-7 exit=0 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b
- pass plan-check exec-wi14kr-1-8 exit=0 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b
- payload 20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b base=154619c8262635b9081c4709fb47d33594e00044 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-1100-wi14-nop-codegen-plan.md","modules/nop-codegen/moon.mod","modules/nop-codegen/README.mbt.md","modules/nop-codegen/src/gen/gen_test.mbt","modules/nop-codegen/src/gen/gen.mbt","modules/nop-codegen/src/gen/moon.pkg","modules/nop-codegen/src/gen/README.mbt.md","modules/nop-codegen/src/render/dbg_test.mbt","modules/nop-codegen/src/render/moon.pkg","modules/nop-codegen/src/render/README.mbt.md","modules/nop-codegen/src/render/render_test.mbt","modules/nop-codegen/src/render/render.mbt","modules/nop-codegen/src/task/moon.pkg","modules/nop-codegen/src/task/README.mbt.md","modules/nop-codegen/src/task/task_test.mbt","modules/nop-codegen/src/task/task.mbt","moon.work"]
## Independence Record

- Plan author: lead · Plan review: wi14kr-plan-reviewer · Executor: wi14kr-executor · 复审: wi14kr-reverifier · Closure audit: wi14kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-1100-wi14-nop-codegen-plan-1-d4e6b931 to wi14kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-1100-wi14-nop-codegen-plan-1-d4e6b931
  （3 项必需修正后通过：①REQUIRED——task/gen 锚点重正：上游 CodeGenTask=Maven/ant 薄包装非编排器，编排面实为 XCodeGenerator extends TemplateFileGenerator（targetRootPath/content cache/forceOverride/ITemplateLoader）；AbstractGenCode=method-block 去重 helper 属 Deferred 语法生成器族不映射；②REQUIRED——最小渲染器语义钉定（无转义/each 嵌套遮蔽/if falsy 定义/未知变量宽松+严格开关/{{ 字面转义）；③REQUIRED——gen 示例接线 nop-xdefs schema 校验（三 import 全落地，避免装饰性依赖）。评审证实：模板执行面表述准确（.xgen=XplModel+xpl.invoke(IEvalScope)，{varName}+codeGenLoop）、注入渲染器裁决合先例、gen 最小实体骨架足量（guide §5 明示「模型→MoonBit 代码生成器骨架」）、第 20 member/keys/phases/Non-Goals/independence/探针钉合规。）

## Execution

- Executor: wi14kr-executor
- 2026-12-28：iteration 1 冷启动执行（绑定约束①-③逐项落地；上游只读探针
  `nop-kernel/nop-codegen`（41 文件）+ TemplateFileGenerator（位于
  `nop-kernel/nop-core/.../resource/tpl/`）+ CodeGenConstants/CodeGenErrors
  逐文件核实；探针 HEAD `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 钉于
  module/包 README + INV 注释，ISS-0045）。新 module `modules/nop-codegen/`
  （moon.mod §4.4、`repository=""`、`source="src"`、
  `preferred_target="wasm"`、import nop-core/nop-serialization/nop-xdefs
  ——另列 nop-validate@0.1.0（labeled 增列：gen 校验 collect-all 的
  ValidationCollector 承载所需，模块级依赖））三包：`task`（INV-T1：
  OutputTarget 契约 + InMemoryOutputTarget（files 最终态 + log 写动作
  分离）+ FnOutputTarget 注入 stub、TemplateLoader 契约
  （MapTemplateLoader/FnTemplateLoader）、GenTask targetRootPath +
  forceOverride + content cache、generate 编排（装载→渲染→前缀→cache
  判定→写出，GenReport written/skipped；getTargetPath 绝对直通/相对
  拼接/空路径与 `..` 越级 GBadPath 显式拒）、CodeGenError 四分类
  suberror——锚点 = XCodeGenerator extends TemplateFileGenerator，
  CodeGenTask=Maven/ant 薄包装不映射（约束①））、`render`（INV-R1/R2：
  TemplateRenderer `pub(open)` 注入契约 + MinimalRenderer 降级缺省——
  语义钉定（约束②）`{{var}}` 无转义直出 / `{{#each}}` 可嵌套 + 内层
  同名遮蔽（元素 VMap 键值并入内层作用域）/ `{{#if}}-else` falsy =
  None/空串/空列表/0（含小数零）/false / 未知变量空串宽松 + strict
  开关 raise / `\{{` 转义字面 / 语法面 fail-loud / 非标量直出
  RUnsupported；RenderError 三分类 suberror）、`gen`（INV-E1：XNode
  模型经 nop-serialization `xnode_from_text` 解析（模型解析入口）→
  打包最小实体 xdef 经 nop-xdefs parse_definition+compile+
  validate_instance schema 校验（绑定③三 import 真实接线；stub 注入
  RefSchemaRegistry/RefIndex）→ 字段类型最小映射（string/int/bool/
  double → String/Int/Bool/Double，其余 EUnsupportedType 显式降级）→
  注入渲染器 → task.generate 编排写出 `<Entity>.mbt` 骨架
  （字段/props/new）。测试 39（render 20 / task 10 / gen 9）：语义
  钉定逐项矩阵 + cache/forceOverride/前缀负例 + 校验失败族 + 端到端
  文本断言 + 换装演示（stub renderer → 输出形随实现变化）。
  工具链事实：`match`/`catch` 分支 `=>` 形（WI8 先例）；零字段 struct
  构造面不可用 → 单变体 enum 承载 stub（WI3 先例族）；trait 方法不可
  dot 调用 → `Trait::method(recv, …)` 显式形（WI4 先例族）；
  `try?` 已移除 → `try { Ok(…) } catch { e => Err(e) }` 承载（WI4
  先例族）；positional 实参不可后续 labeled → 契约函数参数全 labeled
  形；`String[i]`/`for ch in s` + `StringBuilder.write_char/
  write_string`（timeseries 先例族）；`inspect` 非 String 值走
  Show 已 deprecated → `assert_eq/assert_true` 断言面（xdefs 先例）。
  渲染器实现偏差修订记录：if/else 边界初版以 else 体起点兼作真体终点
  （真体越界吞入 `{{else}}` → RSyntax），修复为 find_block 四元组
  （闭标签起点/else 开标签起点/else 体起点/闭标签后）+ truthy 体至
  else 开标签起点；each 初版仅同名绑定循环变量（元素字段不可见），
  修复为元素 VMap 键值并入内层作用域（README 载语义）。
  偏差声明：①moon.mod 除三绑定 import 外补列 nop-validate@0.1.0
  （validate_instance 签名必需 ValidationCollector；README 教义清单
  labeled 增列）；②moonbit 类型映射最小面 4 型（其余显式
  EUnsupportedType，不静默放行）；③上游 xgen 目录级 `{varName}` 循环
  展开/空文件删除/autoFormat/依赖跟踪 = Deferred（计划裁决行，
  README 降级表）。
  验证（runId exec-wi14kr-1-*，实跑）：`moon check --deny-warn` /
  `--target all` / `moon fmt --check` 全 exit 0；`moon test --target
  all` 全树 wasm **858** / wasm-gc **819（815+4 unsupported）** / js
  **821** / native **863（861+2 unsupported）**（WI13 基线 819/776+4/
  782/822+2 零回退零失败，各后端 +39）。成员级
  `cd modules/nop-codegen && moon test --target all` 四后端全绿
  （wasm 858 / wasm-gc 819+4 / js 821 / native 863+2）；包级 render 20
  / task 10 / gen 9 = **39 新增**。`moon info` 三包 mbti 重生成
  （gitignored 生成面，二次运行无 diff）；age-docs 三检查 exit 0；
  `check-plan-receipt-format` exit 0；`plan-status --check` exit 0
  （pending-reverify 符合预期）；`git status` 仅 moon.work + module
  map 修改 + 新增 module/计划文件——原型/Nop 侧/既有 module 零触碰。


- 2026-12-28：复审 pass #reverify-wi14kr-reverifier-1-25eed10a（wi14kr-reverifier 冷启动独立，零编辑）：绑定①②③逐项证实（XCodeGenerator extends TemplateFileGenerator 面 L57/L81/L165/L70/L128/L343/L440 逐行命中、CodeGenTask=Maven 薄包装未映射、渲染器语义钉定含 VDec 零与 VMap 键提升、三 import 真实接线+nop-validate labeled 增列）；探针 HEAD 实测 5b0e96ca 一致；门禁复跑全绿（check/fmt exit 0；全树 wasm 858/wasm-gc 815+4/js 821/native 861+2 与回执一致；包级 render 20/task 10/gen 9=39 以测试声明数核证）；snapshot payload=25eed10ab163f4d3cdc83a37c34f3b406e82efa2f00c594c366fd1e62d6fad9f base=154619c8（与回执 8cea8aec 发散=dbg_test.mbt 增列 18→19 路径，收口期重录定点）
## Closure
- dispatch audit #audit-20261228-2026-12-28-1100-wi14-nop-codegen-plan-1-2f9a71c4 to wi14kr-closure-auditor
- accepted #audit-20261228-2026-12-28-1100-wi14-nop-codegen-plan-1-2f9a71c4: 2026-12-28 accepted pass（wi14kr-closure-auditor 冷启动独立，零编辑，异于 plan author/reviewer/executor/reverifier）：实质抽查过（task 编排 targetRootPath/cache/forceOverride/loader 锚 XCodeGenerator extends TemplateFileGenerator、render 语义钉定含 find_block 四元组边界修复、gen 三 import 真实接线+nop-validate labeled 增列、探针 HEAD 5b0e96ca README/INV 钉、module map nop-codegen 行已提升同步在快照内）；回执齐备（8 pass 行 payload=7c654a6d… 一致、proof 行合规、reverifier 回执 #reverify-wi14kr-reverifier-1-25eed10a 在 Execution、Independence Record 互异、日志 WI14 节、plan-status --check exit 0、check-plan-receipt-format exit 0）；snapshot 复现 payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b base=154619c8… 19 路径与 proof 行完全一致；复跑 moon check --deny-warn/moon fmt --check/age-docs 三查/抽样 moon test --target js render 20/20 全绿；roadmap WI14 勾选按序 post-commit（payload 外）。payload=20113f7af7f0be2bb7959f64688e0a9ed507bc5a7b66355a418b29696fc5b74b ownership=whole-files



## Deferred But Adjudicated

（XPL 模板引擎 → WI15 对接换装；Pom/Maven 族、GenJava/GenJs 语法生成器、AOP/GraalVM → Java 生态宿主；增量生成/保留层合并 → 后续 WI）
