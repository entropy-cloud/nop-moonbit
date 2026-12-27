# 2026-12-28-1500-wi19-stage2-open-audit — 阶段 2 独立开放式（对抗式）审核（M3 四 module + 跨模块接缝 + 工具卫生复发族，HEAD `d51fc9f`）

- Auditor: wi19-open-auditor（冷启动独立；非 wi17-deep-auditor、非 wi9/wi11 阶段 1 审计者、非 wi1kr–wi16kr 任一 actor、非 lead）
- Date: 2026-12-28（Asia/Shanghai）
- Audited object: stage 2 四 module（`modules/{nop-xdefs,nop-codegen,nop-xpl,nop-xpath}`，commits 3126865 / a4ddecde / 5bf94a7f / eef1cd44）+ WI18 修复（d51fc9f）+ 跨模块接缝（xpl→codegen 孤儿 impl、xdefs/codegen/xpath→xlang eval）+ 工具卫生复发族（ISS-0044/0045）+ M3 四 plan/log/module map 面交付卫生。方法按 `docs/skills/common/open-ended-audit-prompt.md`（findings first、P0–P3、why-new、carrier）。
- Basis: AGENTS.md、`docs/roadmaps/nop-kernel-runtime-roadmap.md` WI17–WI19、`docs/audits/2026/2026-12-28-{1200,1300,1400}-wi*.md`、`docs/issues/ISS-0044`、`ISS-0045`、`docs/architecture/nop-moonbit-module-map.md` §6.1、`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`、M3 四 plan 与 `docs/logs/2026/12-28.md`、被审源码/测试逐文件。
- 本报告为冻结记录；disposition 只活在各 finding 的 carrier。

## Verdict

**passes open-ended audit** — 零 P0、零 P1；P2 ×2 + P3 ×3，全部显式 carrier。按 audit guide 门槛（无 P0、无未裁决 P1 即 pass；P2 不阻塞）不阻塞 WI19 accept；P2 两项建议进 WI20（或登记 `docs/issues/`）。

对抗式检查的「干净面」先列证（均为本审实跑/实读，非引用回执）：

- **门禁全绿实跑**（本审）：`moon check --deny-warn` / `moon fmt --check` / age-docs 三检（references/timeliness/garbled --blocking）全 exit 0；`moon test --target all` wasm 941/941、wasm-gc 898+4 unsupported、js 904/904、native 944+2 unsupported——与 WI17 基线逐位一致，WI18 纯文档改动零计数漂移。
- **交付卫生干净**：4 个 M3 交付 commit + d51fc9f 均 `git show --check` 零 whitespace/malformed 命中；无 fixup/amend churn（`git log --all | grep fixup` 零命中）；4 个 M3 plan `plan-status --check` 全 delivery-ready；ISS-0044 追记 2 的两类复发（行尾空格卡 pre-commit、hash token 污染）在 stage 2 四交付 **未复发**。
- **边界声明是测试钉定的，非 README-only**：xpl 11 内置 `is_builtin_tag` 正反例（`ast_test.mbt:10-18`，`c:foreach`/`c:script`/`c:try`/`macro:var` 显式拒）+ parse 负例（`parse_test.mbt:46`）；xdefs BodyType 三值 + 三负例（`model_test.mbt:73-80`）、Override 全值往返 + `merge-only` 负例（`model_test.mbt:103-107`）；xpath 轴/`$var` fail-loud、根上 `..` 拒、STag 命中/不命中双测试（WI17 已核，本审抽读未复发）。
- **owner doc 已同步**：module map §6.1 四行（xdefs/codegen/xpl/xpath）均「已提升为正式 module」+ deps 列与 `moon.mod` 实际 import 逐项一致（xpl 四依赖 / xpath 三依赖 / codegen 四依赖 / xdefs 三依赖实核）；WI13 日志漏同步已在 d51fc9f 补记；guide `xlang-xpl-xpath.md` 为上游参考面、无交付状态声明，零漂移。
- **ISS-0045 探针钉在位**：M3 四 module README/包 README/INV 均载 `5b0e96ca…`；本审实测上游 worktree HEAD `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 逐位一致。
- **eval 契约无第二求值器**：xpl 缺省 evaluator = `@xlang.eval` 直通（`exec.mbt:24-29`）；xpath PExpr/XT Script 同（`path.mbt:256`、`rule.mbt:289`）；xpl `Scope` 父链 lookup 与 `to_env` 扁平化（近层覆盖远层）语义自洽，与 `Env::from_array` 覆盖序一致——未发现 scope/Env 分叉。

## Findings

### F-1 · P2 · codegen 换装点从未被端到端行使：孤儿 `impl TemplateRenderer for XplRenderer` 只在 xpl 侧直调测试，没有任何测试用 XPL 渲染器驱动 nop-codegen 的 `generate` 流水线

- **Anchor**: `modules/nop-xpl/src/exec/exec_test.mbt:286`（「renderer contract swap」测试只直调 `@render.TemplateRenderer::render`）；`modules/nop-codegen/src/gen/gen_test.mbt:89,117`（`generate` 流水线只用 `MinimalRenderer` / 测试本地 `UppercaseRenderer` stub）；`modules/nop-xpl/src/exec/moon.pkg:2`（仅 import `nop-codegen/render`，不含 `nop-codegen/task`）
- **Evidence**: 全仓唯一涉及 XplRenderer 的测试即上述直调两例（render 成功 + 错误映射）；`grep -rn "XplRenderer" modules/` 无任何 `@task.generate(..., XplRenderer…)` 组合。即 WI14 交付的编排四要素（装载→渲染→targetRootPath→cache 判定→写出）从未被 XPL 后端真实走过一遍——XPL 模板文本经 codegen `generate` 的 cache/forceOverride/targetRootPath 组合路径是 **dead code until WI-later**。且 nop-xpl exec 包当前只依赖 `nop-codegen/render`，补端到端测试需在测试依赖中增列 `nop-codegen/task`（moon.pkg `import` 可加 test import，无环：codegen 零 import xpl）。
- **Why this level**: 无现行为缺陷（两 trait 各自测试在案、契约面一致），但这是 roadmap 明示的模块间「换装点」，其集成缝从未被证明可组合——一旦后续 WI（M4 代码生成消费 XPL 模板）接线，第一处断裂大概率在此缝（如 XplRenderer 的 `raise` 域 vs task 期望、模板文本来自 loader 而非字面量等）；属弱证明/脆性接缝，P2。
- **Why-new**: WI17 深度审核 ③ 只核「孤儿 impl 无环 + xpl 侧换装契约测试在案」，未核 codegen 侧是否曾以 XPL 渲染器跑过 `generate`；本审首次从「接缝可组合性」方向核对。
- **Carrier**: WI20（修法建议：nop-xpl exec 测试增列 `nop-codegen/task` 测试依赖，补一条端到端测试——`loader` 提供 XPL 模板文本 + `XplRenderer` 注入 `task.generate`，断言产出文件内容与 cache-skip 行为；若 WI20 裁决延后，须在 nop-codegen README INV-R1 行与 module map codegen 行显式标注「XPL 后端未端到端行使 = Deferred」）
- Disposition: → WI20

### F-2 · P2 · ISS-0044 升级链（lesson → prompt → check script）跨整个 stage 2 仍未执行——「随下个交付 WI 落地」的载体已过期四个交付 WI 而零落地

- **Anchor**: `docs/issues/ISS-0044-test-count-transcription-recurrence.md`（建议 1/2/3 + 两则追记的规则补强「grep 验证目标串已变」「纯 [0-9a-f]{64} 才落 token」只存在于 issue 文件内文）；`docs/lessons/`（8 篇无一属计数转写/静默 no-op 族）；`tools/`（无 `check-test-counts.mjs`，无 edit-verify 类门禁）
- **Evidence**: 该族已复发 3+ 次（WI8、WI12、WI14 追记 2）；ISS-0044 载体明言「升级动作随下个交付 WI 落地」——此后 WI13–WI16 四个交付 WI 全部完成，lesson、`tools/check-test-counts.mjs`、回执措辞规范均未出现（本审 `ls docs/lessons/ tools/` 实核）。stage 2 交付本身这次没复发（好消息），但门禁缺席意味着下次仍是人肉链式算术复核（WI17 §⑤ 即此成本）。
- **Why this level**: 不是新缺陷而是**已登记问题族的过程性失约**：AGENTS 规则 9「repeated error pattern → lesson → prompt → check script」的升级链在 4 个交付周期内未执行且无显式阻塞/改期记录。不阻塞本审 pass（issue 在案、open 状态诚实），但持续零落地本身构成新的过程风险 → P2。
- **Why-new**: WI11 F-2 只认定「升级未执行」当时态；本审认定的是「stage 2 四 WI 亦未执行、载体承诺已过期」——时间维度的失约首次被记录。
- **Carrier**: WI20（至少落地最小件：`docs/lessons/` 新 lesson（计数取 `tail -1` 原始行 + 订正后 grep 验证 + token 纯 hex）；`tools/check-test-counts.mjs` 若裁决延后则 ISS-0044 载体行改指明确 WI 或转 `docs/issues/` 显式改期，不留悬空「随下个 WI」）
- Disposition: → WI20

### F-3 · P3 · ISS-0045 建议的 `<worktree-path>@<commit>` 钉形只落了半截：M3 四 module README 记 commit 但 worktree 只写短名 `nop-entropy-master`，无绝对路径

- **Anchor**: `modules/nop-xpl/README.mbt.md:7-8`、`modules/nop-xpath/README.mbt.md:13-14` 及 xdefs/codegen 同族行（「探针时点 worktree `nop-entropy-master` HEAD = `5b0e96ca…`」）
- **Evidence**: 钉形缺 path 段；全路径 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 只出现在 audit 报告与 ISS-0045 内文。本审实测该 worktree HEAD 与钉值一致（可复现性当前成立），但ISS-0045 建议 1 的形是 `<worktree-path>@<commit>`——短名在多 worktree/快照迁移场景不可解析，历史复验仍需靠审计报告考古。
- **Why this level**: 纯文档锚形缺口、无行为影响，且 commit 钉本身已在位（ISS-0045 的主诉求已满足）→ P3。
- **Why-new**: WI17 只核「钉值与 HEAD 一致」，未核钉形是否符合 ISS-0045 建议 1 的 path 形。
- **Carrier**: WI20（同族 README 行统一补 path 段；后续 WI 触及同文件时顺手改亦可）
- Disposition: → WI20

### F-4 · P3 · 跨 eval 接缝的类型化 `EvalError` 被双点字符串化（xpl `PEval` / xpath `PEval` 均经 `eval_err_text` 归并为 message），下游丧失程序化判别 EUndefinedVar/EBadOperand 等

- **Anchor**: `modules/nop-xpl/src/exec/exec.mbt:24-29`（`raise @parse.PEval("expression evaluation failed: " + to_string)`）；`modules/nop-xpath/src/path/path.mbt:256-258`、`modules/nop-xpath/src/xt/rule.mbt:289`（`PEval("predicate expr: " + eval_err_text(err))`）
- **Evidence**: 两接缝都把 `@xlang.EvalError` 五变体折叠成文本；消费方只能 match 到 `PEval(String)`，无法区分「变量未定义」与「操作数非法」等上游可判别面。单一错误谱系未破（仍为本域 suberror），仅信息保真降级。
- **Why this level**: 当前无消费方依赖该判别面，且 README 未虚称保真 → P3。若后续 WI（xt.xdef 对接、宿主错误面板）需要判别，再扩 `PEval(EvalError)` 形即可。
- **Why-new**: WI17 ④ 核「单一谱系成立」，未核跨接缝错误信息保真方向；首次记录。
- **Carrier**: `docs/issues/` 登记（eval-seam 错误类型化 = Deferred 候选；不必进 WI20 修复面）
- Disposition: → docs/issues

### F-5 · P3 · `c:for` items=VNull 的「零次迭代宽松缺省」只在源码注释，README/module map 边界表均未披露——labeled 偏差声明的漏网一行

- **Anchor**: `modules/nop-xpl/src/exec/exec.mbt:290`（注释「VNull 零次迭代宽松缺省」）vs `modules/nop-xpl/README.mbt.md` 保真表 / `src/exec/README.mbt.md`（均无此行）；`docs/architecture/nop-moonbit-module-map.md` §6.1 xpl 行（亦无）
- **Evidence**: 上游 XPL 对 null items 的行为面未在本仓任何 owner-doc 声明为本地宽松决策；这是全审发现的唯一一处「代码内注释承载、owner doc 零披露」的语义决策（其余偏差族——转义决策表、互斥校验、缺省 evaluator——均已 README 化）。
- **Why this level**: 行为影响极小（VNull→0 次迭代是合理缺省），但项目口径是「诚实降级、非静默改义」，披露面应与源码一致 → P3。
- **Why-new**: WI17 抽样断言实质与互斥校验，未横向扫「源码注释有、owner doc 无」的决策行。
- **Carrier**: WI20（README 保真表 c:for 行补「items 求值为 VNull → 零次迭代（本地宽松缺省声明）」一句）
- Disposition: → WI20

## 残余关注点（不构成 finding，列作后续守望）

- `Scope::to_env` 对**每个表达式求值**都做一次全链扁平化 + 新建 `Env`（`exec.mbt:429`）——模板大/变量多时 O(depth×vars)/表达式；当前测试规模无感，XPL 面扩大后值得一次复测。
- xpl `xpl:is` 动态派发按需解析标签实现，未缓存；同上，性能面非语义面。
- `nop-xdefs` 上游 doc 级 12 项属性 = 宿主降级披露（WI17 F-1 已修），struct 不扩字段——后续 nop-ioc/WI23 消费若真要读这些元数据，届时是新增字段 WI 而非修 bug。
- ISS-0044 追记 2 的 WI6 记录疑点（694+4 vs 721 张力）仍 open 于 issue 内文，属历史记录面，stage 2 无涉。

## Provenance（who / when / how）

- **Who**: wi19-open-auditor，冷启动独立开放式审核（本会话首次读取被审对象；异于 wi17-deep-auditor、wi9/wi11 审计者、wi1kr–wi16kr 全体 actor、lead）。
- **When**: 2026-12-28（Asia/Shanghai），审计 HEAD `d51fc9f`，工作树零改动（本报告为唯一新增文件）。
- **How**: 全部门禁本机实跑（`NOP_PG_LIVE_TESTS` unset；`moon check --deny-warn` / `moon fmt --check` / `node tools/check-{doc-references,doc-timeliness,docs-garbled}.mjs --blocking` 全 exit 0；`moon test --target all` exit 0，wasm 941 / wasm-gc 898+4 / js 904 / native 944+2 逐位合 WI17 基线）；交付卫生实核（4+1 commit `git show --check`、`git log --all` fixup 检索、4 plan `plan-status --check`）；上游 worktree 只读 `git rev-parse` 实测 HEAD 与探针钉逐位一致；边界声明以测试文件逐读核「负例是否真实在案」；跨接缝以 `grep XplRenderer` / moon.pkg import 面实核接缝可组合性。
