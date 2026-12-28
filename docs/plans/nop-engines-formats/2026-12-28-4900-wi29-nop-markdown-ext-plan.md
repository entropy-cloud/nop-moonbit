---
status: active
mission: nop-engines-formats
work-item: WI29
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-4900-wi29-nop-markdown-ext-plan nop-markdown-ext module（Markdown 扩展——纯逻辑有界子集）

> Source: `docs/roadmaps/nop-engines-formats-roadmap.md` WI29；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6（deps nop-core）；Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`
> Related: deps WI22 ✓ + nop-first-batch WI4（nop-core ✓）；moon.work 第 61 member。上游 `nop-format/nop-markdown-ext`（6 main java，429 行，极小模块——宿主库为 **commonmark（org.commonmark）** 非 flexmark，且**无 XXmlNode 引用**，见 Closed Adjudication；允许极小/近空面）。

### Closed Adjudication（评审冷启动亲验，2026-12-29，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）

上游 HEAD `7baf095f252b…`，`git merge-base --is-ancestor 5b0e96ca2489…` 亲验通过。6 main java 实测 429 行，逐文件行锚：

**(a) 闭可移植面（math fence 判定/转义扫描/serialize 语义/标题层级归一纯函数，commonmark 框架无关）：**
- `math/MathBlockParser.java`（87 行）内纯谓词：`checkOpener`/`tryClosing`（L68-83）——`$$` 围栏开/闭判定（`count==2 && trim=="$$"`、indent<CODE_BLOCK_INDENT 守卫）。
- `MarkdownNormalizer.java`（223 行）内纯算法（均在 `NormalizeVisitor` 静态/可提取方法）：`maxBacktickRunLength`（L152-165，反引号连续 run 扫描——fence 长度= `max(3, run+1)` 防提前闭合规则 L146-149）；`collectUntilUnescapedDollar`（L210-222，反斜杠转义感知的 `$` 扫描）；`normalizeMathNode` 配对逻辑（L167-207，未配对 `$` 原样保留不吞——上游修复注释 L180/L188）；标题层级归一算法（`visit(Heading)` L117-138：首标题→1、h1→2、levels 栈相对再层级）。
- serialize 语义：`math/MathNodeRenderer.java`（44 行）`render` L26-37——`$$\n<literal>\n$$`+block / `$<literal>$` 发射规则（commonmark `MarkdownWriter`=载体，字符串发射规则可移植）。
- `math/MathNode.java`（22 行）/`math/MathBlock.java`（15 行）：literal 载体（commonmark CustomNode/CustomBlock 子类=基类宿主，字段语义可移植为纯 struct）。

**(b) 宿主绑定面（显式裁定零转写；宿主=commonmark 非 flexmark，无 XXmlNode）：**
- `MarkdownNormalizer.java` 主管线（L14-66）：commonmark `Parser`/`MarkdownRenderer` + Tables/Math 扩展装配 + `parse`/`render` 循环 + nop-core `IResource`/`ResourceHelper`/`FileResource` 资源 IO（L68-90）+ `NormalizeVisitor extends AbstractVisitor` 的 commonmark AST 遍历载体（算法按 (a) 提取转写，AST 载体不转写）。
- `math/MathBlockParser.java` 框架面：`AbstractBlockParser`/`Factory`/`BlockContinue`/`tryContinue`/`addLine`/`closeBlock`（commonmark block parser SPI）。
- `math/MathExtension.java`（38 行）：commonmark `ParserExtension`/`MarkdownRendererExtension` SPI 装配（含注释掉的内联 parser）。
- `math/MathNodeRenderer.java` 载体面：`NodeRenderer`/`MarkdownNodeRendererContext`/`MarkdownWriter`（发射规则按 (a) 提取）。

**(c) deps 实态：** pom 直接依赖 `nop-markdown`、`nop-commons`、`commonmark`、`commonmark-ext-autolink`、`commonmark-ext-gfm-tables`（+test junit）；`io.nop.core.resource.*`（L4-8）经 nop-markdown 传递可达。module map §6.6 deps `nop-core` 口径一致（接口子集）；MoonBit 侧规划依赖 nop-core，无 flexmark/XXmlNode 依赖。

**(d) 排除确认：** Non-Goals 三项成立（宿主库为 commonmark）：commonmark 解析/渲染管线、tables/autolink 扩展、AST 遍历载体、资源/目录遍历 IO 均宿主。

**规模裁定：可移植面真实但小（~2 文件内约 120 行纯算法 + fence 谓词 + serialize 规则），非近空——最小单包模块成立（WI28/WI17 先例），1 包收口。**

## Current Baseline

- moon.work 60 members；WI1-28 交付。
- 上游只读探针锚（实 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD 祖先，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-markdown-ext/`（6 main java；评审者诚实圈定可移植纯逻辑子集——若 flexmark/XXmlNode 绑定则面近空，如实裁定）。

## Goals

- 新 module `modules/nop-markdown-ext/`（moon.mod §4.4，import 按裁决），子包划分（评审后定稿，1 包）：
  - 闭裁决圈定的可移植纯逻辑（若近空则最小面+诚实降级表）。
- 发布要件：INV、README + module README（保真/降级表：commonmark 解析/渲染管线+AST 遍历载体=宿主；资源 IO=宿主）、`moon info` mbti；moon.work 第 61 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- commonmark 解析/渲染管线与 AST 遍历载体（宿主库域）；资源/目录遍历 IO（宿主）；完整 Markdown 规范（宿主库域）。

## Task Route

- Type: `implementation`（新 module：Markdown 扩展纯逻辑有界子集）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-markdown-ext && moon test --target all` |
| `moon-info` | `cd modules/nop-markdown-ext && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engines-formats/2026-12-28-4900-wi29-nop-markdown-ext-plan.md` |

## Phase 1 — 纯逻辑包 + 全树验证

Targets: `modules/nop-markdown-ext/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 61 member + 闭裁决圈定纯函数 + 错误面 + README/INV + mbti + 测试。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 纯逻辑包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nef29-1-1 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass moon-check-all exec-nef29-1-2 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass moon-fmt exec-nef29-1-3 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass moon-test-all exec-nef29-1-4 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass moon-test-member exec-nef29-1-5 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass moon-info exec-nef29-1-6 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass age-docs exec-nef29-1-7 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass plan-check exec-nef29-1-8 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass check-plan-receipt-format exec-nef29-1-9 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass check-test-counts exec-nef29-1-10 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- pass check-log-order exec-nef29-1-11 exit=0 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b
- payload f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b base=68b6b466265e2c669cfccd961d18c7d696f366ff paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-engines-formats/2026-12-28-4900-wi29-nop-markdown-ext-plan.md","modules/nop-markdown-ext/moon.mod","modules/nop-markdown-ext/README.mbt.md","modules/nop-markdown-ext/src/markdown/errors.mbt","modules/nop-markdown-ext/src/markdown/markdown_wbtest.mbt","modules/nop-markdown-ext/src/markdown/math_fence.mbt","modules/nop-markdown-ext/src/markdown/moon.pkg","modules/nop-markdown-ext/src/markdown/normalize.mbt","modules/nop-markdown-ext/src/markdown/README.mbt.md","modules/nop-markdown-ext/src/markdown/serialize.mbt","moon.work"]

RAW 尾行（`moon test --target <t> | tail -1`，全树）：

- wasm `Total tests: 1795, passed: 1795, failed: 0.` · wasm-gc `Total tests: 1756, passed: 1752, failed: 0, unsupported: 4.` · js `Total tests: 1758, passed: 1758, failed: 0.` · native `Total tests: 1800, passed: 1798, failed: 0, unsupported: 2.`（= 新基线 1795/1756=1752+4/1758/1800=1798+2，对基线 1784/1745=1741+4/1747/1789=1787+2 均匀 +11 零回退零失败）

## Independence Record

- Plan author: lead · Plan review: nef29-plan-reviewer · Executor: nef29-executor · 复审: nef29-reverifier · Closure audit: nef29-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-4900-wi29-nop-markdown-ext-plan-1-5b0e96ca to nef29-plan-reviewer

- 2026-12-28：iteration 1，共识 pass #review-20261228-4900-wi29-nop-markdown-ext-plan-1-5b0e96ca
  - nef29-plan-reviewer 冷启动独立评审：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 祖先性亲验（HEAD `7baf095f252b`，`git merge-base --is-ancestor` 通过）；6 main java（429 行）逐文件盘点行锚钉入 Closed Adjudication (a)-(d)（闭面：MathBlockParser `$$` fence 谓词 L68-83 + NormalizeVisitor maxBacktickRunLength/collectUntilUnescapedDollar/normalizeMathNode 配对含未配对 `$` 保真 + 标题层级栈归一 L117-138 + MathNodeRenderer serialize 发射规则 + MathNode/MathBlock literal 载体；宿主：**commonmark（org.commonmark）Parser/MarkdownRenderer/AbstractVisitor/block-parser/renderer SPI 装配**——计划原猜 flexmark/XXmlNode 均不成立，已在本轮更正 Related/L22/L26/L83）；deps 实态=pom `nop-markdown`+`nop-commons`+`commonmark`×3，nop-core 经 nop-markdown 传递可达，§6.6 deps nop-core 口径一致；Non-Goals 三项（宿主名更正后）确认；规模裁定可移植面真实但小（非近空），最小单包模块成立（WI28/WI17 先例）；moon.work 实测 60 member、增列后第 61 ✓；gate keys 8 项/Non-Goals/独立性五方互异（lead/nef29-plan-reviewer/nef29-executor/nef29-reverifier/nef29-closure-auditor）在案；`## Verification` 保持 WI24-28 形位置（Phase 后独立节），本轮不改；无 required fix，verdict pass。

## Execution
- Executor: nef29-executor

- 2026-12-29：executor nef29-executor 冷启动独立执行 Phase 1（runId exec-nef29-1）。上游只读探针亲验：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 对上游 HEAD `7baf095f252b…` `git merge-base --is-ancestor` 通过（ISS-0045 形）；6 main java 实测 429 行。闭裁决 (a)-(d) 逐项落地于新 module `modules/nop-markdown-ext/`（§4.4 元数据、repository=""、source="src"、preferred_target="wasm"、import nop-core@0.1.0）单包 `src/markdown`：(a) ①math_fence.mbt——`is_math_fence_open`/`is_math_fence_close`（checkOpener/tryClosing L68-83，`count==2 && trim=="$$"`，count=skip('$')）+ `try_start`（Factory.tryStart L60-73，indent>=CODE_BLOCK_INDENT=4 → Err(EFenceOverIndent) 类型化拒绝投影，其余 Ok(checkOpener(line,nextNonSpace))）；②normalize.mbt——`max_backtick_run_length` L152-165 + `math_fence_length`=max(3,run+1) L146-149 + `collect_until_unescaped_dollar` L210-222（转义序列双字符、尾随 `\` 单字符）+ `normalize_math_node` L167-207 → Segment(Text/Math) 序列（未配对 `$` 原样保留不吞——上游修复注释 L180/L188 镜像；对间文本复用 buf 下轮冲刷、appendText 空跳过）+ `should_normalize_math`（visit(Text) 守卫 L192-198）+ `HeadingNormalizer` L117-138（首标题→1、h1→2、levels 栈 pop-while/push、新层级=栈深）；③serialize.mbt——MathNodeRenderer render L26-37 发射规则 → `Emit`(Raw/Line/Block) 序 + `MathNodeLit`/`MathBlockLit` literal 载体 struct（get/set 语义，set_literal 方法承载 mut liveness）+ `render_emission_text` 投影（Line→"\n"、Block→"\n\n"，MarkdownWriter 载体=宿主降级声明）；④errors.mbt——MarkdownError::EFenceOverIndent（上游可移植面无失败路径，类型化拒绝投影声明）。(b) 宿主零转写：commonmark Parser/MarkdownRenderer 管线+Tables/Math 装配、AbstractVisitor AST 载体、block-parser/renderer SPI、IResource/目录 IO、MathExtension SPI。(c) moon.mod 按 owner 行声明 nop-core，包级实测零 import——WI11「声明未消费」口径登记（先例族）。moon.work 第 61 member；INV-MD1~MD7（包头注+包 README）+ module README（derivation+关键发现 commonmark 非 flexmark/无 XXmlNode+降级表 9 行+逐文件探针钉表）+ `moon info` mbti ×1（gitignored，二次运行无 diff）。测试 11（wbtest 黑盒：fence 谓词、try_start 守卫、backtick run/fence 长度、转义 `$` 收集、守卫、配对、未配对保留、标题栈、block/node 发射+载体、错误面）。工具链事实：`#[derive]` 非法→`#derive(Eq, Debug)`（无方括号）；`{ literal }` ambiguous_block→`{ literal, }`；struct `mut` 字段 mutability 仅主代码计 liveness（测试面赋值不救）→ set_literal 主代码方法承载（WI5 Array-cell 先例异形同解）；assert_eq 对 Result 需 Show → outcome-form helper 承载。偏差：①MarkdownError 为守卫类型化拒绝投影（上游无错误路径，README 降级表登记）；②Line/Block 文本投影 "\n"/"\n\n" 为载体约定（README 降级表登记）；③Phase 2 复审不自签——复审回执留 nef29-reverifier。


- 2026-12-28：复审 pass #reverify-nef29-reverifier-1-fe5bf58a（nef29-reverifier 冷启动独立，零编辑）：闭裁决 (a)-(d) 逐项源亲验全 pass（fence 谓词 L76-87（plan 记 L68-83 系含 tryStart 区段）count==2&&trim=="$$"+Java trim ≤' ' 语义逐镜像；backtick run L152-165+fence 长度 max(3,run+1) L146-149；collect_until_unescaped_dollar L210-222 转义对/尾随 lone \ +1；normalize_math_node L167-207 配对+未配对 $ 原样保留（上游修复注释 L180/L188 镜像）；标题栈 L117-138 逐级向量亲验；serialize L26-37 发射序；宿主零转写；零 import 实测+WI11/§6.6 行同步）；偏差①③ sound 非自签；实质抽查 pass（"a $x b"全保留/"\$x\$"不配对/"$a$ b $c"分段/标题栈 3→1,3→2,2→2,5→3,1→2）；门禁全复跑 exit 0（1795/1756=1752+4/1758/1800=1798+2、包 11×4、moon info sha256 前后零 diff、counts/log-order）；snapshot 零 divergence payload=fe5bf58ab36fddac0249cd1c121540380bab178e1b7677110542a6b7c56d72b8 base=68b6b466265e2c669cfccd961d18c7d696f366ff
## Closure
- dispatch audit #audit-nef29-closure-auditor-1-9a491134 to nef29-closure-auditor
- accepted #audit-nef29-closure-auditor-1-9a491134: 2026-12-29 WI29 nop-markdown-ext 冷启动独立收口审计 pass（nef29-closure-auditor 零编辑，HEAD 68b6b466）：snapshot 13 声明路径逐位复现 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b base=68b6b466（复审回执后散文续写 lesson-10 renewal，fe5bf58a 为历史回执值）；实质抽检全 pass（math_fence.mbt checkOpener/tryClosing count==2+Java trim ≤' ' 投影+CODE_BLOCK_INDENT=4 守卫；normalize.mbt backtick run/fence 长度/转义收集/配对含未配对 $ 保留/标题栈；serialize Emit Raw/Line/Block 投影+literal holders；零 import（moon.pkg 无 import 块，仅注释提及）+WI11 口径/moon.work L62 第 61 member/§6.6 行同步含 commonmark-not-flexmark 勘误）；回执面 pass（11 pass 行语法合规直置 Verification、payload 行 base=68b6b466、复审回执 #reverify-nef29-reverifier-1-fe5bf58a、Draft Review 机读对 canonical、Executor 在案、Independence 五方互异、log WI29 节 L1、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(226 tasks)/moon fmt --check/age-docs 三检 exit 0、js 全树 1758/1758（含模块 11）。roadmap WI29 勾选 post-commit（payload 外）。 payload=f3757ddb696f20035dae330c81322913a4edb6ebf6dea1c3d332d64a30a7c98b ownership=whole-files



## Deferred But Adjudicated

（commonmark 解析/渲染管线 + AST 遍历载体 → 宿主；资源/目录 IO → 宿主；未圈定面 → 后续 WI 扩展）
