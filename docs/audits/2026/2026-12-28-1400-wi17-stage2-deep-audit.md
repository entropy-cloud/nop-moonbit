# 2026-12-28-1400-wi17-stage2-deep-audit — 阶段 2 独立深度审核（累计 16 module 全量复核，M3 四 module 深检：契约保真 / 无反射 / 跨层契约 / Value-error 谱系 / 后端矩阵与证据口径，b7ea5bd）

- Auditor: wi17-deep-auditor（冷启动独立；非本 roadmap 任一 executor / reviewer / reverifier / closure-auditor（wi1kr–wi16kr 全体 actor），非 lead，异于阶段 1 审计者 wi9-deep-auditor / wi11-open-auditor）
- Date: 2026-12-28（Asia/Shanghai）
- Audited object: nop-kernel-runtime WI1–WI16 交付的全部 **16 个 module**——数据/序列化 8：`modules/{nop-serialization,nop-vfs,nop-cache,nop-dataset,nop-graph,nop-jpath,nop-validate,nop-security}` + 元模型/语言 4：`modules/{nop-xdefs,nop-codegen,nop-xpl,nop-xpath}`（stage-2 emphasis）+ 本仓其余已交付 module（nop-core/nop-xlang，作为 Value/eval 谱系锚一并复核）（HEAD `b7ea5bd`，工作树零代码改动，仅本报告与审计临时日志 `_tmp/wi17-*.log`）。注：roadmap WI17 行文「累计 12 个 module」为 8+4 口径；本审按指示覆盖仓内全部 16 个已交付 module，重点深检 M3 四 module。
- Basis: `docs/architecture/nop-moonbit-module-map.md` §6.1/§6.2、`docs/roadmaps/nop-kernel-runtime-roadmap.md` WI1–WI16、各 module `README.mbt.md`/包 README/INV 注记、`docs/plans/nop-kernel-runtime/2026-12-28-{1000,1100,1200,1300}-wi1{3,4,5,6}-*-plan.md`（含 Draft Review 绑定①–⑥）、`docs/age-guides/audit-execution.md`、阶段 1 报告 `docs/audits/2026/2026-12-28-1200-wi9-stage1-deep-audit.md`（F-1 已于 WI10 修复，本审按 dedup 复核未复发）、AGENTS.md
- 方法：`export PATH="$HOME/.moon/bin:$PATH"`；`NOP_PG_LIVE_TESTS` 全程 unset；全部门禁与计数为本次实跑（非引用回执）；上游 worktree `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 只读（git rev-parse / grep / 逐文件机械比对，HEAD 实测 `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 与各 README 探针钉逐位一致）
- 本报告为冻结记录；disposition 状态只活在各 finding 的 carrier，不回写本报告。

## Verdict

**pass-with-findings** — 零 P0、零 P1；P2 ×2 + P3 ×1，全部显式 carrier（WI18）。按 audit guide 门槛（无 P0、无未裁决 P1 即 pass；P2 不阻塞）不阻塞 WI17 accept。

全量门禁独立复跑全绿且四后端计数与期望基线逐位一致（§Provenance）；M3 四 module 的 Draft Review 绑定约束①–⑥逐条落地核实（BodyType 三值 / Override 8 值 / XDefinition 实态字段 / xdef-meta 命名空间零 `xdef:` 字面 / codegen 锚点重正 / xpl c:for 六属性 + 11 内置钉定 + 孤儿 impl 无环 / xpath STag 根自检 + 子集边界钉定）；Value/error 单一谱系在全部 16 module 成立；无反射/显式注册表约束成立；ISS-0045 探针 HEAD 钉在 M3 四 module 全部在位且与上游 worktree 实测 HEAD 逐位一致。

## 逐维度审计结论（①–⑥）

### ① Nop 语义保真（M3 四 module 深检 + 全量抽查）

- **nop-xdefs 元模型 vs 上游 xdef 契约**（上游 `io.nop.xlang.xdef` 逐文件机械比对，探针 HEAD `5b0e96ca…` 实测一致）：
  - BodyType 三值 list/union/map（`model.mbt:14` + `body_type_from_text` 精确匹配无大小写折算 = 上游 `XDefBodyType.fromText` textMap 实态）；SchemaKind 独立五值枚举（`model.mbt:34`）；Override 全 8 值 + `override_from_text`/`to_text` 精确 text 形（`model.mbt:46`）——Draft Review 绑定①②逐字落地。
  - `XDefinition` struct（`model.mbt:419`）承载 xdslSchema/xdslTransform（上游 `impl/XDefinition.java:33-35` 私有扩展字段实态）+ refSchemas/xdefVersion/rootNode/xdefDefines/checkNs/propNs/defaultExtends（`_XDefinition.java` 生成字段实态）+ doc 级 check 五表/def-types，无虚构 targetXdslType/schemaKind 字段——绑定③落地。**但上游 doc 级属性仍有 12 项未承载且未披露**（→ F-1，P2）。
  - 命名空间绑定④：`resolve_keys` xmlns→schema URL 注入判别，全 src `grep "xdef:"` 零字面命中（仅注释引述上游警告面），`<xdef-meta:unknown-tag>` 自举 fixture 测试在案——XDefinitionParser.java:720 警告面语义保真。
  - 前缀语法绑定⑤：`parse_type_decl` ~!/&# 任序 + stdDomain[domain] + :options + =default + @attr: 逐族测试在案；裸词默认值宽化 VStr 为 README 显式 labeled 偏差（诚实降级）。
- **nop-codegen task face vs XCodeGenerator/TemplateFileGenerator**：`GenTask{target_root_path, force_override, cache}`（`task.mbt:128`）+ generate 编排「装载→渲染→targetRootPath 前缀→cache 判定（同文本非 forceOverride 跳写）→写出」（`task.mbt:231`）与上游 `XCodeGenerator extends TemplateFileGenerator` 四要素对齐；CodeGenTask.java 薄包装不映射的重正裁决在 README/INV 显式披露；gen 包三 import 真实接线核实（xnode_from_text → parse_definition/compile/validate_instance → 注入渲染器 → task.generate）。
- **nop-xpl tag surface vs XplCompiler**：c:for 六属性面 var/items/index/begin/end/step + items 与 begin/end 互斥校验（`parse.mbt:237-256`，ERR_XPL_FOR_TAG_NOT_ALLOW_BOTH_ITEMS_AND_BEGIN_END 面）+ 二选一必备；11 内置钉定 `is_builtin_tag`（`ast.mbt:26`）负例测试含 `c:foreach`/`c:script`/`macro:*` 显式拒（绑定①③落地）；`xpl:is` → TDynamic 求值重派发 + 自身剥除防环；xlib 声明面 only、slot named 最小面 + 缺失 PSlot fail-loud；宏标签/slot extends 合并 = Deferred 裁决行在 README 表逐项标注。
- **nop-xpath subset boundary vs XPathSelectorParser/xt 规则族**：Step 六形 SRoot/SCurrent/SParent/SCascade/STag/SChild + Pred 四形 + 终端算子 4 个（`path.mbt`）；**STag = 根后首组件标签自检**（`path.mbt:39-41` 注记上游 CurrentTagSelector 实态；`path_test.mbt:125/133` 命中/不命中双测试）；轴语法/`$name` PUnsupported/POpUnknown fail-loud、根上 `..` 显式拒（`path_test.mbt:66-67`）；XT 13 指令 landed-8/deferred-5 在 module README 逐项标注——绑定①②③边界声明落地。
- **ISS-0045 探针钉**：M3 四 module 的 module README + 包 README/INV 均载 `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`；本审实测上游 worktree HEAD 逐位一致，探针可复现。
- 阶段 1 抽查面（8 个数据/序列化 module）本期零代码改动，F-1 修复（vfs README 零消费披露句）复核在案、未复发。

### ② 无反射 / 显式注册表约束

- 全 16 module `src` grep `reflect|dlopen|dynamic load|new Function` 族：零反射逃逸命中（唯一 `eval` 命中均为本仓自有 AST `nop-xlang::eval` 纯函数求值，非宿主动态执行）。
- 注册表全部显式：xdefs StdDomainHandler 注入契约、serialization poly `PolyFamily` tag→ctor 编译期注册表、xpl 内置 c: 族钉定 + xlib 实现注入（未注册 fail-loud）、codegen TemplateLoader/FnOutputTarget 注入 stub、xpath 规则表 `Array[RuleEntry]` 显式 first-match-wins。约束成立。

### ③ 跨层契约

- **nop-xpl→nop-codegen 孤儿 impl 无环**：`nop-xpl/moon.mod` import nop-codegen（`moon.mod:24`）；nop-codegen 零 import nop-xpl（moon.mod 全文 grep 空）——依赖单向，孤儿 `impl @render.TemplateRenderer for XplRenderer`（`exec/renderer.mbt:24`）+ 换装契约测试（`exec_test.mbt:286`）在案。
- **→nop-xlang eval 复用一致性**：nop-xpl 缺省 `XlangEvaluator` = `nop-xlang::eval` 直通（`exec.mbt:27`）；nop-xpath PExpr/RScript 均 `@xlang.eval`（`path.mbt:256`、`xt/rule.mbt:289`）——两 module 无第二迷你求值器。nop-codegen 不 import nop-xlang（经 `TemplateRenderer` 注入间接承载，设计一致）；nop-xdefs require condition 为注入 `(String)->Bool` 求值器契约（表达式编译 = 宿主降级声明，非绕行再造）。
- **moon.work 22 member** 实数核实（xdefs/codegen/xpl/xpath 为第 19–22 member）。

### ④ Value / error 谱系（全 16 module）

- **Value 单一出口**：nop-xlang 自身 `src/moon.pkg` 唯一 import 即 `entropy-cloud/nop-core/value`（`@vae`）；M3 四 module 包级 import 逐包核对——xdefs model/check（默认值/collect-all 承载）、codegen task/render/gen、xpl ast/exec、xpath path/xt 全部以 nop-core `Value` 为动态值出口；阶段 1 八 module 谱系本期未动。无第二值模型。
- **error 风格**：M3 四 module 均为显式 suberror 域——`XDefError{PSyntax/PRef/PUnsupported}`、`CodeGenError` 四分类 + `RenderError` 三分类、`XplError{PSyntax/PUnsupportedTag/PEval/PSlot}`、`XPathError` 族；可 `match` 判别、`raise` 受检传播；nop-validate `ValidationCollector` collect-all 桥接在 xdefs/gen 复用（点分节点路径）。无第二错误模型。

### ⑤ 测试 / 验证真实性（M3 抽样实质断言）

- 门禁全实跑（§Provenance）：`moon check --deny-warn`、`--target all`、`moon fmt --check`、`moon test --target all` 全 exit 0；age-docs 三门（references/timeliness/garbled --blocking）全 exit 0。
- 成员级计数（包级 `-p` 逐包求和，本审实跑）：serialization 35 / vfs 24 / cache 26 / dataset 41 / graph 24 / jpath 36 / validate 27 / security 19（与阶段 1 逐位一致，本期零改动）；**xdefs 36（model 10/parse 12/check 14）/ codegen 39（task 10/render 20/dbg 1/gen 9）/ xpl 45（ast 4/parse 23/exec 18）/ xpath 38（path 22/xt 16）**——codegen/xpl/xpath 与 module map 状态列逐位一致；xdefs 计数 36 与包级分布一致（module map 行本身未更新，见 F-2）。
- 断言实质抽样（M3 测试文件逐读）：xdefs `check_test.mbt` 端到端 fixture 矩阵（unique/mutex/require/ref/def-type 五族 + PRef 装载失败注入 stub + collect-all 点分路径）；xpl `exec_test.mbt` 渲染契约换装 + c:for 双形态 + 遮蔽/转义；xpl `parse_test.mbt` 23 测试含互斥/必备负例；xpath `path_test.mbt` STag 命中/不命中 + 根上 `..` 拒 + cascade/union；codegen `render_test.mbt` 19 + `task_test.mbt` 10 含 cache-skip/forceOverride 断言。**无 vacuous test（无恒真断言、无空测试体、无只测不抛）。**

### ⑥ 后端矩阵与证据口径

- 四后端全绿且计数与期望基线逐位一致：wasm 941/941、wasm-gc 898+4 unsupported、js 904/904、native 944+2 unsupported（`moon test --target all` 本审实跑）；16 module 内零 unsupported（4+2 个 unsupported 全部位于 `examples/` async 测试）。
- 证据口径：M3 四 module README 探针 HEAD 钉一致（5b0e96ca…）且与上游 worktree 实测一致；module map codegen/xpl/xpath 状态行计数与实跑一致；xdefs 行证据面缺失（F-2）；codegen/xpl 行 deps 列与 moon.mod 实际 import 存在漂移（F-3）。
- 交接基线对账：本审 wasm 941 − 阶段 1 WI10 后基线（wasm 783+WI13–16 新增 36+39+45+38=158）= 941 ✓；wasm-gc/js/native 同法对账一致。

## Findings

### F-1 · P2 · nop-xdefs `XDefinition` 保真表宣称「字段 = 上游实态全保真」，实际缺载上游 12 项 doc 级属性且无任何披露/降级行

- **Anchor**: `modules/nop-xdefs/src/model/model.mbt:419-434`（`XDefinition` struct 14 字段）+ `modules/nop-xdefs/README.mbt.md`「保真/降级表」XDefinition 字段行（「`model` 全保真（绑定③，无 targetXdslType/schemaKind 字段）」）+ model 包 INV-X 注记（「绑定③：XDefinition 字段 = 上游实态」）
- **Evidence**: 上游 `impl/_gen/_XDefinition.java` 生成字段全集含 `xdefAllowUnknownStdDomain`/`xdefBase`/`xdefBeanPackage`/`xdefModelNameProp`/`xdefModelVersionProp`/`xdefParseForHtml`/`xdefParseKeepComment`/`xdefParserClass`/`xdefPostParse`/`xdefPreParse`/`xdefTransformerClass`（+ impl 层 `defKeys`/`defaultExtendsNode`），MoonBit struct 一概未承载；`grep -rniE "parser_class|parse_for_html|keep_comment|transformer_class|bean_package|model_name_prop|pre_parse|post_parse|xdef_base|allow_unknown_std|def_keys|default_extends_node" modules/nop-xdefs/` **零命中**——README/INV 无一披露为 Deferred/宿主降级/裁剪。
- **Why this level**: 行为影响限于本 module 未消费的元数据面（当前 check/parse 消费路径不读这些属性，无错误行为），但违反项目「诚实降级、非静默改义」口径：保真表以「全保真」标签覆盖了一个部分承载的字段面，后续消费方（nop-ioc/WI23 以降、xt.xdef 对接）按 README 引用 `XDefinition` 会误以为元数据面完备——契约/文档缺口将复现，属 P2（clarity/consistency + 未来 rework 面），不到 P1（无现行为缺陷）。
- **Why-new**: WI13 Draft Review 绑定③只钉定「无虚构字段 + 已列 9 字段实态」，未做上游 `_XDefinition` 生成字段全集的逐项对账；WI13–WI16 各自独立交付，阶段审核首次做全集比对。
- **Carrier**: WI18（修法建议：README 保真表 XDefinition 行改「核心字段全保真」+ 增列一行「上游 doc 级属性 parseForHtml/keepComment/parserClass/base/modelNameProp/beanPackage/allowUnknownStdDomain/transformerClass/preParse/postParse/defKeys/defaultExtendsNode = Deferred/宿主降级逐项标注」；struct 不必本期扩字段）
- Disposition: → WI18

### F-2 · P2 · module map §6.1 `nop-xdefs` 行未随 WI13 交付提升为正式 module（仍为「盘点」），deps 列与 moon.mod 实际 import 漂移

- **Anchor**: `docs/architecture/nop-moonbit-module-map.md:130`（`| \`nop-xdefs\` | … | \`nop-core\`、\`nop-serialization\` | …；盘点 |`）；对照同表 :134（codegen）/ :139（xpl）/ :140（xpath）均已更新「**已提升为正式 module** `modules/…`（N 包 N 测试，四后端绿；…）」
- **Evidence**: 本审实跑 xdefs 包级测试和 = 36（model 10/parse 12/check 14）；`modules/nop-xdefs/moon.mod:23` 实际 import nop-core + nop-serialization + **nop-validate**（labeled 增列，check 包 collect-all 真实消费），map 行 deps 列缺 nop-validate；`docs/logs/2026/12-28.md` WI13 节无「owner doc：module map §6.1 …行」句（WI16 节有），WI13 交付漏做 map 行更新且日志未暴露该缺口。
- **Why this level**: module map 是命名/状态权威面（AGENTS.md 文档地图 + WI26 依赖对账的输入）；权威面与仓内实态（正式 module、三依赖、36 测试）不一致会直接误导 WI26 对账与后续消费方检索——owner-doc 缺口非纯 cosmetic，但无行为影响 → P2。
- **Why-new**: WI13 为 M3 首 个 module 交付，其「owner doc 更新」未被 plan 发布要件显式列硬门（WI14–16 plan 均列）；阶段 2 深度审核首次横向核对 M3 四行的 map 状态一致性。
- **Carrier**: WI18（修法建议：map :130 行按 codegen/xpl/xpath 同形补「已提升为正式 module」段——三包 36 测试四后端绿 + INV-X1~X8 摘要 + deps 列补 nop-validate）
- Disposition: → WI18

### F-3 · P3 · module map codegen/xpl 行 deps 列与 moon.mod 实际 import 不一致（codegen 缺 nop-core/nop-validate、xpl 缺 nop-core 之外的注记口径漂移）

- **Anchor**: `docs/architecture/nop-moonbit-module-map.md:134`（codegen deps 列「`nop-xdefs`、`nop-serialization`」）+ `modules/nop-codegen/moon.mod`（实际 import nop-core/nop-serialization/nop-xdefs/nop-validate 四项）；对照 :139 xpl 行 deps 列已列全四依赖
- **Evidence**: 本审包级 import 逐包核对：codegen task/render 消费 nop-core（Value scope 域）、gen 消费 nop-validate（ValidationCollector）——均为真实消费非名义声明；xpl 行同表已按全依赖口径书写，两行口径不一致。
- **Why this level**: 与 F-2 同族但 codegen 行主体已提升、仅 deps 列漂移，且 nop-validate 在该行正文教义清单内有提及（「moon.mod 补列 nop-validate」），误导面小 → P3。
- **Why-new**: F-2/WI11 F-5（声明未消费披露）均审「声明多于消费」方向；本项为「消费多于 deps 列记载」的反向漂移，首次核对。
- **Carrier**: WI18（deps 列补 nop-core、nop-validate，与 xpl 行四依赖口径统一）
- Disposition: → WI18

## Provenance（who / when / how）

- **Who**: wi17-deep-auditor，冷启动独立深度审核（本会话首次读取被审对象；异于 wi1kr–wi16kr 全体 actor、lead、wi9-deep-auditor、wi11-open-auditor）。
- **When**: 2026-12-28 06:46–07:0x（Asia/Shanghai），审计 HEAD `b7ea5bd`，工作树零代码改动（仅 `_tmp/wi17-audit-gates.log`/`_tmp/wi17-audit-test-all.log`/`_tmp/wi17-member-counts.log` 审计临时日志）；上游 worktree `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 只读（git rev-parse/grep/逐文件比对，实测 HEAD `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。
- **How — 独立复跑**（全部本机实跑，`NOP_PG_LIVE_TESTS` unset）：

| Gate | Command | Exit | Evidence |
| --- | --- | --- | --- |
| typecheck | `moon check --deny-warn` | 0 | 无 warning（`_tmp/wi17-audit-gates.log`） |
| 全后端 typecheck | `moon check --deny-warn --target all` | 0 | 同上 |
| format | `moon fmt --check` | 0 | 同上 |
| 全量测试 | `moon test --target all` | 0 | wasm 941/941；wasm-gc 898+4 unsupported；js 904/904；native 944+2 unsupported（`_tmp/wi17-audit-test-all.log`） |
| 成员级计数 | `moon test --target wasm -p entropy-cloud/<m>/<pkg>` 逐包求和 | 0 | 16 module：serialization 35 / vfs 24 / cache 26 / dataset 41 / graph 24 / jpath 36 / validate 27 / security 19 / xdefs 36 / codegen 39 / xpl 45 / xpath 38（`_tmp/wi17-member-counts.log`） |
| age-docs 三门 | `node tools/check-doc-references.mjs` / `check-doc-timeliness.mjs` / `check-docs-garbled.mjs --blocking` | 0/0/0 | 本审实跑 |

- 与基线对账：四后端计数与 lead 给定期望（wasm 941 / wasm-gc 898+4 / js 904 / native 944+2）逐位一致；与阶段 1 WI10 后基线 + WI13–16 新增测试数（36+39+45+38）线性对账一致；unsupported 4+2 全部在 `examples/`。
- 上游保真对账方法：worktree HEAD 实测钉核 + `_XDefinition.java`/`IXDefinition.java`/`impl/XDefinition.java` 生成/接口字段逐项机械比对 + MoonBit 侧实现/测试逐行读；未运行任何上游 Java。
