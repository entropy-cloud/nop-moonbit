# WI5 Deep Audit — nop-compat 阶段 1（M1：格式/schema、runner、首期 case 与 Nop record 口径）

- Auditor: `wi5cs-auditor`（冷启动独立审计者，未参与本 roadmap 任何 plan 的 author/review/executor/closure 四角；未复用 nop-first-batch 各审核 actor）
- Date: 2026-12-27 08:00 (+08:00)
- Repo: `/Volumes/data2/app/nop-moonbit`, branch `main`, 被审基线 HEAD `ccbd4e39be389427d634dda4dddec9d5fe4eb1d6`（WI4 交付 commit；本审计 FIX NOTHING，除本报告与本 plan 回执区外零写入）
- Method: `docs/age-guides/audit-execution.md` + `docs/skills/common/multi-dimensional-audit-prompt.md`（finding = anchor + evidence + severity + why-new + suggested carrier；verdict 规则 = 0 P0 且 0 未裁决 P1；本报告写入即冻结，disposition 只在 carrier）
- Mandate: `docs/plans/nop-compat-suite/2026-12-27-0800-wi5-stage1-deep-audit-plan.md` 清单 ①–⑦
- Owner 契约: `docs/architecture/nop-compat-suite.md` §1–§7；`docs/architecture/nop-compatibility-scope.md`
- Status: **frozen**（写入即冻结；后续状态只在 carrier）

## 结论

**pass**（P0 0 · P1 0 · P2 1 · P3 4）。

首期 2 个 active case 全部只断言外部可见行为（cases 内 grep 零 XNode/AST/内部类引用，XNode 仅出现在 driver 契约的禁止性边界声明里）；dsl case 的 input xdef 与 Nop 上游语料逐字节一致（`cmp` 零差异，SHA-256 `8acbb808…`）；元数据/expected 全部严格 JSON 且无语言特有结构。runner 与 recorder 两实现的 comparator/断言/聚合语义逐行对齐（词面精确、键序无关、类型严格、fail>error>not-run>pass、not-run 强制 reason），唯一实质语义分歧是 **recorder JS 侧经 `JSON.parse`→Number 的词面丢失**（F-1，P2，>2^53 尾数的有限范围精确有理数被合并相等），recorder 自测只声明了 >1e308 一半边界。record/verify 单向性机制证据完整（record 只写 `staging/` 且该目录在 `.gitignore`；verify 全程只读并有字节级自测；MoonBit runner 零文件写路径）。Nop order 事实成立：worktree HEAD 实测 `7154bbd9516ac4a4732376c69363006d8057e3b1` 与 record-meta/case 记录一致，`nop-kernel-cli-2.0.0-SNAPSHOT.jar` 在位，`/tmp/nop-baseline-report.json` pass=2 且 digest 匹配；graphql expected 信封无时间戳/随机/JWT 字段，5 条断言钉稳定字段。格式冻结四面同一口径：suite.json v0.1.1 / schema 8 类断言封闭词汇 / validate-suite / README 一致；digest 算法三处同构且 `validate-suite --digest`、embed-suite 生成头、recorder `suiteDigest` 三方实测同一 `628cd713…`。全部门禁由本审计独立复跑 exit 0（moon 四门禁、validate-suite 16 自测、embed 7 自测、recorder 14 自测、age-docs 三门、plan-check receipt integrity PASS）；`moon test --target all` 计数 wasm 543 / js 506 / wasm-gc 500+4 unsupported / native 546+2 unsupported，与 plan 基线逐位一致。not-run(missing-capability) 裁决测试在 `runner_tests.mbt:882` 且与 cross-cutting 口径吻合。ISS-0042/ISS-0043 均保持 open（正确状态）；WI2–WI4 已登记的 P3 nit 全部核实为真实存在、未静默修复。

## Findings

### F-1 — recorder `json-normalized` 数值比较经 `JSON.parse`→Number 丢词面：>2^53 尾数的不同精确有理数被合并相等，与 runner「词面精确有理数」语义分歧（sync 注记只声明 >1e308 一半边界）

- **Anchor**: `nop-compat/recorder/nop/compare.mjs:96-106`（`jsonNormalized` number 分支 `normalizeNumberLexeme(String(a))`）× `compare.mjs:25`（corpus 文件用 plain `JSON.parse` 读入）× `nop-compat/runner/compare.mbt:131-140`（runner 经 `preserve_number_repr` 保留源词面）× `nop-compat/runner/runner_tests.mbt:323-332`（runner 实测 26 位整数词面可分辨）
- **Evidence**: 本审计实测（node 直调 `compare.mjs`）：`jsonNormalized(10000000000000000000000001, 10000000000000000000000000) === true`、`jsonNormalized(9007199254740993, 9007199254740992) === true`——同一输入在 runner 侧是 `Ok(false)`（`runner_tests.mbt:331` 断言 `json_normalized(a, b) == Ok(false)`）。即：**两个词面不同的精确有理数在 recorder/verify 通道会判 pass**，违反 owner §5「数字按精确有理数比较（从 JSON 数字**词法**转任意精度有理数）」与 `compare.mjs` 文件头「numbers compared as exact rationals via their source lexemes」的自述。`recorder.test.mjs:239-255` 的 sync 注记只披露「beyond ~1e308 the lexeme is Infinity」，未披露 2^53 尾数精度损失这一**有限范围内**的语义合并；「duplicate-of-verified-sync」声明因此只在不触发浮点舍入的数值域成立。
- **Severity**: P2（major-minor）——当前 2 个 active case 数值面全为 ≤2^53 内安全整数（`exitCode`/`status`/`401`），现状零误判；但 verify 是迁移前的 Nop 参考基线工具，未来语料一旦出现大整数/高精度定点（ORM id、金额、`text-exact` 边缘迁移面），Nop 基线 verify 会静默放过 runner 会判 fail 的差异，双向裁决漂移。
- **Why-new**: WI4 execution record 只声明「`compare.mjs` duplicate-of-verified-sync，`recorder.test.mjs` 与 `runner_tests.mbt` 同题正负例对齐」，未审计词面保真这一维度；WI2/WI3/WI4 均未登记。非既有 finding 复发。
- **Suggested carrier**: WI6（按报告自动修复）——两选一：① recorder 改为词面保真解析（自写 strict tokenizer 提取原始 lexeme 再喂 `normalizeNumberLexeme`，validate-suite 已有同型 tokenizer 可参照）；② 保持 JSON.parse 但在 `compare.mjs` 头注 + `recorder.test.mjs` 明确登记「>2^53 尾数词面合并且不判 not-evaluable」的已裁决限制，并在 README 的 verify 适用范围声明该子界。任一方向都需把 `recorder.test.mjs:239` 的 sync 注记改全（补 2^53 边界正反例）。
- **Disposition: → WI6**

### F-2 — 断言短名 `exists`/`absent` 与 owner §5 全名 `json-pointer-exists`/`json-pointer-absent` 不一致（既有已登记 nit，核对现状防误报）

- **Anchor**: `nop-compat/suite/schema/case-1.json` §assertions（`"const": "exists"` / `"const": "absent"`，L179/L187）× `docs/architecture/nop-compat-suite.md` §5（词汇表列 `json-pointer-exists` / `json-pointer-absent`）× `nop-compat/runner/assert.mbt:163-174`（`PointerExists`/`PointerAbsent` 实现）
- **Evidence**: schema 描述明示「exactly eight assertion types」与 8 类一一对应、语义等价（exists=found 即 pass、absent=missing 即 pass，两实现一致）；case 2 实用 `exists`（`cases/graphql/Query/introspection-auth-gate/case.json` assertions）。WI2 收口回执已登记该命名偏差。
- **Severity**: P3（nit）——纯命名表面，语义无分歧；防止后续审核按 owner §5 字面误判 schema 违规。
- **Why-new**: WI2 已登记项的现状复核（非新 deviation）；carrier 不变。
- **Suggested carrier**: 无需新 carrier（既有 WI2 登记项；若 WI6 顺手对齐 owner 全名须同步 schema+两实现+两 case，属可选）。
- **Disposition: none（既有登记延续）**

### F-3 — `numeric-close` 的 NaN / signed-zero / 多容差取首分支无直测（既有已登记 nit，现状核实为真）

- **Anchor**: `nop-compat/runner/compare.mbt:434-441`（`nan_equals_nan`/`signed_zero` 分支）与 `:451-473`（absolute → relative → ulp 的取首优先级）× `nop-compat/runner/runner_tests.mbt:432-444`（唯一 NaN/Infinity 测试只覆盖 ±Infinity 与 `1e999999` 溢出路径，未构造 NaN，也未传 `nan_equals_nan~`/`signed_zero~`/多容差）
- **Evidence**: grep 全 runner/recorder/tools 测试面，`nan_equals_nan`/`signed_zero` 只出现在 `compare.mbt` 定义与文档注释，零测试引用；「多容差取首」无任何多容差同时声明的测试。与 WI3/WI4 收口登记的 nit 清单逐条吻合。
- **Severity**: P3（nit）——当前 suite 无 numeric-close 用例，零行为影响；分支为防御性未达路径。
- **Why-new**: 既有登记项的现状复核；本审计确认其未漂移、未被静默补测。
- **Suggested carrier**: 无需新 carrier（若 WI6 补测，归 runner 测试面，一次性）。
- **Disposition: none（既有登记延续）**

### F-4 — >9 位指数词面被判 invalid lexeme（两实现一致拒绝），与 runner 头注「arbitrary length」的承诺面存在已登记的窄差（既有 nit 现状核实为真）

- **Anchor**: `nop-compat/runner/compare.mbt:73-75`（`dstr.length() > 9 → Err "exponent out of range"`）× `nop-compat/recorder/nop/compare.mjs:74`（同规则 `return null`）× `compare.mbt:8`（「arbitrary length」头注）
- **Evidence**: `runner_tests.mbt` 与 `recorder.test.mjs` 均无 >9 位指数正例；两实现的拒绝行为**互相一致**（同为 invalid → not-evaluable/fail-loudly，不静默放宽），仅与头注修辞有差。WI3 登记项吻合。
- **Severity**: P3（nit）——拒绝即响亮失败，不产生假 pass；JSON 语料实际不可能出现 10 位以上指数词面。
- **Why-new**: 既有登记项现状复核，未漂移。
- **Suggested carrier**: 无需新 carrier。
- **Disposition: none（既有登记延续）**

### F-5 — record 与 verify 的 exit-code 约定不同轴（`2` 分别是「prerequisites missing → not-run」与「usage error」），已有头注声明但无双面对照表（既有 nit 现状核实为真）

- **Anchor**: `nop-compat/recorder/nop/record.mjs:9-10`（`0 产出候选 / 1 失败 / 2 前提缺失（not-run）`）× `nop-compat/recorder/nop/verify.mjs:13-15`（`0 pass / 1 fail|error|not-run / 2 usage`）
- **Evidence**: 两文件头注各自声明；`nop-compat/recorder/nop/README.md` 未提供统一对照表；同一 shell 消费方按退出码聚合两个模式时需分别处理 `2` 的含义。WI4 登记项吻合。
- **Severity**: P3（nit）——文档/人体工学面；两模式本就不同轴（record 的 2 = 合法的 not-run 结果，verify 的 2 = 调用错误），语义各自自洽。
- **Why-new**: 既有登记项现状复核，未漂移。
- **Suggested carrier**: 无需新 carrier（README 补一张两模式 exit-code 对照表即可，归 WI6 可选）。
- **Disposition: none（既有登记延续）**

**合计**: P0 0 · P1 0 · P2 1（F-1）· P3 4（F-2、F-3、F-4、F-5）。无新增 `docs/issues/` 记录必要：F-1 归 WI6；F-2–F-5 为既有登记延续/纯记录。

## 逐项核对记录

### ① 外部边界合规（2 个 active case）

- **grep 实测**：`grep -rni "xnode|AST|exception|stack|class"` 于 `nop-compat/suite/cases/` 零命中；`nop-compat/suite/drivers/` 中 XNode/`ResourceComponentManager`/`XDefinitionParser` 仅出现在 `drivers/dsl/xdef.md:5` 等**禁止性边界声明**（「不做的事：不触及 XNode/AST 方法集或内部 Java API」）与 scope 引用，非被测契约。`title` 均描述外部场景（继承加载校验 / 匿名 introspection 401 门），无内部类/方法名。
- **case 1（dsl:xdef#extends-basic）**：`expected/validate-result.json` 断言面 = `{exitCode, files[{file,status}], summary}`——全部是 cli driver（`nop-kernel-cli validate`）的外部 stdout 结构化投影；4 条断言（`/exitCode=0`、`/files` length=1、`/files/0/status="OK"`、`/files/0/file="_vfs/test/xmeta-ext.xdef"`）全为外部可观察值；`codeChecks: []`。日志时间戳与工作区前缀已在 driver 层剥离（`driver-cli.mjs` `parseValidateOutput`，`recorder.test.mjs:321/337` 正反例覆盖 `[OK]/[FAIL]/[ERROR]` 与非零 exit）。
- **case 2（graphql:Query#introspection-auth-gate，error-envelope case）**：expected 信封只含 `status/headers(content-type)/body`，body 为 HTTP 层 JSON 错误信封（`data:null` + `extensions{nop-error-code,nop-msg,nop-status}`）；断言钉 `http-status=401`、`/body/data=null`、错误码、`nop-status`、`nop-msg` **exists**（值不钉，文本由快照承载）。无内部异常类名、无 Java 栈、无内部语义泄漏——错误期望走 owner §5「外层响应文件中的状态/错误码」通道，`nop.err.auth.not-authorized` 是 Nop 对外错误码（对外语义，非异常类）。
- **checks/**：case 1 的 `checks/README.md` 是纯语义说明（输入语料来源 + 继承结构描述），`codeChecks` 数组为空——符合 §5「能用 expected/断言表达的不引入 code check」。

### ② 输入/期望可复用性

- **input 逐字节对照**：`cmp nop-compat/suite/cases/dsl/xdef/extends-basic/input/_vfs/test/xmeta-ext.xdef /Volumes/data2/app/nop-entropy-wt/nop-entropy-master/_tmp/cg-bench/targets/nop-xlang/src/test/resources/_vfs/test/xmeta-ext.xdef` → 零差异（BYTE-IDENTICAL）；SHA-256 `8acbb808589007392c176a890af87c5429db0710e6062465db268b5cebdb3112`。保留 `_vfs/test/` 原相对路径形态（checks/README.md 记录来源路径与 Nop HEAD）。
- **严格 JSON**：`case.json`×2、`expected/*.json`×2、`suite.json`、`schema/*.json` 均 `JSON.parse` 通过；validate-suite 自带手写 strict tokenizer（`validate-suite.mjs:84-262`：拒绝注释、尾逗号、单引号、无引号键、JSON5 数字、NaN/Infinity、重复键、尾随内容，16 自测含各负例）。
- **无语言特有结构**：metadata 面零 MoonBit/JS/Java 引用；`input/` 保持 Nop 原格式（xdef 为 XML 方言原文件）；request.json 为 §4 通用信封（`method/path/headers/body{query}`）。graphql `nop-msg` 中文文本属 Nop 对外响应原文，非语言构造。

### ③ Comparator/assertion 语义逐行对照（runner vs recorder）

- **词面规范化**：`normalize_number_lexeme`（`compare.mbt:20-124`）与 `normalizeNumberLexeme`（`compare.mjs:41-92`）算法逐步同构（符号/整数位/小数位/指数 ±/去前后导零/`0e0`/>9 位指数拒绝）——**唯一分歧见 F-1**（分歧在喂入端：runner 保词面，recorder 经 double）。
- **json-normalized**：null/missing/`""`/`[]` 互不等价、布尔/字符串/数字不隐式互转、对象键序无关（双侧双向键集核对）、数组序保留——两实现等价（`recorder.test.mjs:256-268` 与 `runner_tests.mbt:341-384` 同题）。
- **text-exact / bytes-exact**：双侧均为序列相等；recorder 明确拒绝 bytes-exact（not-evaluable fail-loudly，`compare.mjs:286-288`），与 recorder 载体限制一致且不静默放宽。
- **8 类断言**：runner 全实现（`assert.mbt:143-258`）；recorder 实现 6 结构类、显式拒绝 2 容差类（文件头注 L17-21 + `compare.mjs:247-251`），失败模式为 not-evaluable（响亮），非静默——合规。JSON Pointer（RFC 6901 只读子集：`~0/~1`、数组索引无前导零、`-` 不支持）双侧逐规则一致。`error-code` 双侧均取 `code` 或 `error.code` 信封；`http-status` 双侧均取 number 或 `output.status`。
- **聚合**：runner `report.mbt:90`（fail(3)>error(2)>not-run(1)>pass(0)，空集=pass）与 recorder `core.mjs:181 aggregateStatuses` 同优先级；not-run 强制 reason ∈ {host-unavailable, unsupported-backend, missing-capability}、其它状态禁 reason——双侧一致（`runner_tests.mbt:695-705` 与 `recorder.test.mjs:203`）。
- **自测非 tautology 抽样（recorder，5 例）**：`recorder.test.mjs:107`（record 只写 staging，断言 active expected 字节未变）、`:135`（verify 前后 suite 树字节级一致）、`:157`（漂移输出与不满足断言均判 fail——真实负例）、`:179`（driver not-run 晋升为 case not-run 且带 reason）、`:239-255`（词面规范化正反例含 `1e`→null、`.5`→null）——均为具体输入/期望断言，非恒真。
- **自测非 tautology 抽样（runner，5 例，见 ⑦）**。

### ④ Record/verify 单向性

- **record 写路径**：`record.mjs` 唯一写点为 `writeStaging(args.out, …)`（`core.mjs:161-170`），落 `<outDir>/<safe-case-id>/{expected/*, record-meta.json, record-summary.txt}`；`--out` 是显式 staging 参数，无任何指向 `suite/cases/.../expected` 的缺省或推导路径。`recorder.test.mjs:107-134` 实测 record 后 active expected 字节未变。
- **staging 隔离**：`.gitignore:11` `nop-compat/recorder/nop/staging/`；`git check-ignore -v` 实测命中，staging 下 2 个 case 的候选均被忽略且未入库（`git status --porcelain` 仅本 audit plan 未跟踪）。
- **verify 只读**：`verify.mjs` 全程仅 `readFile`/`execFile`（驱动 Nop）+ 可选 `--report` 写报告（报告路径与 suite 无关）；`recorder.test.mjs:135-156` 断言 verify 前后 suite 树 byte-identical；verify 还在出口复算 digest 并在失配时 exit 1（`verify.mjs:107-133`）。
- **runner 无 record 路径**：`grep -rn "write" nop-compat/runner/*.mbt` 仅命中 `StringBuilder.write_char`（字符串构造，非文件 IO）；runner 的 FsReader/embed 表均为只读消费面（`embed.mbt` 校验 table digest 形状后只读）。MoonBit 侧不存在任何写 expected 的机制。

### ⑤ Nop order 事实

- **commit pin**：`git -C /Volumes/data2/app/nop-entropy-wt/nop-entropy-master rev-parse HEAD` → `7154bbd9516ac4a4732376c69363006d8057e3b1`，与 `staging/*/record-meta.json` 的 `nopCommit`、`checks/README.md`、WI4 plan 记录三方一致。record-meta 记录命令（cli：`java -jar <nopDir>/nop-kernel/nop-kernel-cli/target/nop-kernel-cli-*.jar validate <inputs> (cwd=<nopDir>)`；http：8080 `/graphql`）、`timestampSource: fixed`，`recordedAt` 仅 review 元数据且注明不入 expected。
- **cli jar**：`nop-kernel/nop-kernel-cli/target/nop-kernel-cli-2.0.0-SNAPSHOT.jar` 实测在位（含 sources/original 变体）。
- **基线报告**：`/tmp/nop-baseline-report.json` 实测 `{schema:"nop-compat-report/1", suiteVersion:"0.1.1", suiteDigest:"628cd713…", results:[dsl pass, graphql pass], summary:{pass:2,…status:"pass"}}`——与 suite.json 当前 digest 精确一致（该报告录制后 suite 未漂移）。
- **graphql 401 信封确定性**：`expected/response.json` 逐键实读——只有 `status/headers{content-type}/body{data,extensions{nop-error-code,nop-msg,nop-status}}`；零 timestamp/jwt/随机/环境路径字段（`nop-msg` 为本 build 确定文本且被 `exists` 而非值断言钉住，WI4 已裁决）；5 条断言全部钉稳定字段。本审计未 boot server，依据 receipts + recorder 自测 + 信封静态审查（plan 允许此路径）。

### ⑥ 格式冻结一致性（四面一口径）

- **suite.json**：`suiteVersion "0.1.1"`、`caseSchema "nop-compat-case/1"`、surface 9 全集、comparator 目录 4、driver 2 条、cases 2 条、`suiteDigest 628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff`。
- **schema**：`case-1.json` 断言词汇恰 8 类封闭（描述明示 owner §5）；`suite-1.json`/`report-1.json` 与 runner report 模型词汇（pass|fail|not-run|error + 3 reason）一致。
- **validator**：`validate-suite.mjs` 实跑 `suite.json + 2 case(s) (registry 2) + digest ok`；`--digest` 输出与 suite.json 相同。
- **READMEs**：`nop-compat/README.md:13/25`（v0.1.1、2 case、57 例四后端、not-run(missing-capability) 口径）与仓库实况一致；runner README 57 例与 `grep -c '^test "'` = 57 及 wasm/native 单包实测 57/57 一致。
- **digest 算法三处同构**：`validate-suite.mjs:583-591`、`embed-suite.mjs:119-126`（同 suite.json 排除、字典序、`\0` 长度前缀 framing、sha256）、`core.mjs:117-127` 同构；实测 `validate-suite --digest` = embed-suite 生成文件头 digest = recorder `suiteDigest` = `628cd713…`。`embed-suite.test.mjs` 7 自测含 digest 同步断言；`validate-suite.test.mjs` 16、`recorder.test.mjs` 14 自测全绿（计数与 plan 基线 16/7/14 一致）。
- **MoonBit 侧 digest 面**：runner 只校验 embed 表 digest 的 64 位 hex 形状（`embed.mbt:59-63`）+ 生成器负责词面一致性——分层合理，无第二算法。

### ⑦ 验证真实性（全门禁独立复跑 + 抽样）

- **门禁复跑**见下节「门禁复跑记录」；`NOP_PG_LIVE_TESTS` 全程未设；moon `0.1.20261207`。
- **not-run(missing-capability) 裁决测试**：`runner_tests.mbt:882-925` 实存——2 个注册 case 构造 `NotRun + Some(MissingCapability)`，断言 case/step 双级 reason、summary not_run=2 且 status=NotRun、`status_to_string`/`reason_to_string` 词面 round-trip——与 owner §7 + cross-cutting「not-run 不计通过、必须带 reason」完全吻合；与 `drivers/dsl/xdef.md:21`、`drivers/graphql/Query.md:20` 的 MoonBit 端 not-run 口径（missing-capability）一致。
- **runner 自测非 tautology 抽样（5 例）**：
  1. `runner_tests.mbt:323-332`（任意长度精确数值）：26 位整数词面区分正反 + `1e25` 词面等价断言——正是 F-1 在 JS 侧做不到的语义，测试真实。
  2. `:414-430`（ULP walk）：`1.0`↔`2.0` 1-ULP 反例 + 注释给出舍入推理的 2-ULP 正/1-ULP 反配对——真实 IEEE 邻域语义。
  3. `:575-611`（unordered-set-equals）：乱序匹配正例、重复元素不能匹配单期望的 bijective 负例——真实集合语义。
  4. `:536-544`（exists/absent）：显式 null 可见性 vs missing——null/missing 不合并的边界真断言。
  5. `:882-925`（not-run 裁决，上述）。
  抽样结论：无 `assert_true(true)` 型恒真断言；负例占比高且具体。
- **receipt 溯源抽样（WI4 execution record vs 仓库实况）**：14 recorder 自测 ✓（实测计数）；staging 进 `.gitignore` ✓；cli 命令/jar/commit ✓；graphql case 5 条断言与裁决记录逐条吻合 ✓；`recorder.test.mjs` 头注的冻结保证清单与实现一致 ✓。WI2（16 自测、8 类词汇、strict tokenizer）、WI3（57 例、四 comparator、embed 校验）receipt 均与实况一致，无虚报。

## 门禁复跑记录（本审计独立实跑，`NOP_PG_LIVE_TESTS` 未设，moon 0.1.20261207，被审基线 HEAD `ccbd4e3`）

| Command | Exit | Result |
| --- | --- | --- |
| `moon check --deny-warn` | 0 | Finished（增量缓存 no work to do；无警告） |
| `moon check --deny-warn --target all` | 0 | Finished（同上） |
| `moon fmt --check` | 0 | Finished（无格式差） |
| `moon test --target all` | 0 | wasm **543/543**；js **506/506**；wasm-gc **500 pass + 4 unsupported**；native **546 pass + 2 unsupported**——与 plan 基线逐位一致；unsupported 均为声明性（postgres/graphql-exec 后端矩阵），非失败 |
| `node nop-compat/tools/validate-suite.mjs nop-compat/suite`（+ `--digest`） | 0 | `suite.json + 2 case(s) (registry 2) + digest ok`；digest `628cd713…` |
| `node --test nop-compat/tools/validate-suite.test.mjs` | 0 | tests 16 / pass 16 / fail 0 |
| `node --test nop-compat/tools/embed-suite.test.mjs` | 0 | tests 7 / pass 7 / fail 0；embed 生成头 digest = suite.json（本审计另实测 `embed-suite.mjs … /tmp/wi5-audit-embed.mbt` 输出同 digest） |
| `node --test nop-compat/recorder/nop/recorder.test.mjs` | 0 | tests 14 / pass 14 / fail 0 |
| `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` | 0 | 167 active docs；garbled 0（allowlist 6） |
| `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-0800-wi5-stage1-deep-audit-plan.md` | 0 | receipt integrity **PASS**；「not delivery-ready」各项均为收口前合法未达状态（verification 行/executor/closure 待回执流程填充），无格式缺陷 |

补充事实核查（非 gate）：`git rev-parse`（Nop worktree）= `7154bbd9516…`；cli jar 在位；`/tmp/nop-baseline-report.json` pass=2 且 digest 匹配；`cmp` input xdef 逐字节一致；ISS-0042/ISS-0043 frontmatter `status: open`。

（本报告写入即冻结；findings 修复归 WI6，开放式审核归 WI7。）
