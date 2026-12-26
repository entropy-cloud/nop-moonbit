# WI7 Stage-1 Open-Ended Audit — nop-compat 格式/runner/首期 case（对抗式）

- Auditor: `wi7cs-auditor`（冷启动独立开放式审计者，≠ wi5cs-auditor，未参与本 roadmap 任何 plan 的 author/review/executor/closure 四角）
- Date: 2026-12-27 10:00 (+08:00)
- Repo: `/Volumes/data2/app/nop-moonbit`, branch `main`, 被审基线 HEAD `07b0f86843567bafddab463a1fdb4f24ac21f2cd`（WI6 修复 commit；本审计 FIX NOTHING，除本报告与本 plan 回执区外零写入）
- Method: `docs/skills/common/open-ended-audit-prompt.md` + `docs/age-guides/audit-execution.md`（finding = anchor + evidence + severity + why-new + suggested carrier；verdict = 0 P0 且 0 未裁决 P1；本报告写入即冻结，disposition 只在 carrier）
- Mandate: roadmap WI7 行五点名风险面（格式歧义、跨语言比较漂移、record 污染、input/expected 不可复用、code check 泄漏）+ 开放惯例面（mock-vs-real 驱动漂移、脆性路径、未登记假设、重复失败模式）
- Dedup baseline: `docs/audits/2026/2026-12-27-0800-wi5-stage1-deep-audit.md`（F-1..F-5 不重复，允许现状抽查）、`docs/issues/ISS-0042`/`ISS-0043`（open）、WI2–WI4 各 P3 nit 登记、roadmap WIs。

## 结论

**needs revision**（P0 0 · P1 1 · P2 3 · P3 4）。

WI6 的 F-1 修复（`parseJsonLexeme`）修复了 expected/语料读入侧的词面保真，但**引入了一个新的 P1 活缺陷**：断言求值器对 `http-status`/`array-length` 用 `Number(a.value)` 取断言值，而语料经 `parseJsonLexeme` 读入后数字值是 `JsonNumber` 包装对象，`Number(JsonNumber)` = `NaN`，**两个 active case（graphql 的 `http-status 401`、dsl 的 `array-length 1`）在 recorder verify 通道必然判 `failed`**（本审计 node 直调实测）。19 项 recorder 自测全部用 plain-object 断言值，未覆盖「语料读入后的断言值」这一真实 feed 形态，门禁全绿属窄验证盲区。此外 F-1 修复声明「both feed sites」不完整：driver 实际输出侧（driver-http `JSON.parse` → `verifyCase` `JSON.stringify` 回文本）词面仍然坍缩为 IEEE double（>2^53 差异在 verify 实际通道仍会假 pass；`1e400`→`Infinity`→stringify 成 `null`、`-0`→`0` 静默变形）。record 污染面：record/verify 单向性机制依旧完整（record 只写 staging、verify 只读+digest 交叉核对、runner 零写路径），但 record-meta **不含 suite digest/输入文件 pin**，staging→active 人工审核无法机械识别「陈旧候选」；cli 通道的 Nop commit pin 靠 `git rev-parse HEAD`，**不校验 target/ 下 cli jar 的构建来源**，oracle 溯源有缺口。code check 面：两 case `codeChecks: []`、`checks/README.md` 纯语义说明，无泄漏。input/expected 复用面：严格 JSON、相对路径、无语言特有结构维持 WI5 结论。全部门禁本审计独立复跑 exit 0（wasm 543 / js 506 / wasm-gc 500+4 / native 546+2；validate-suite digest 复确认 `628cd713…`；16/7/19 自测；age-docs 三门；plan-check PASS）。

## 1. Scope

WI5/WI6 后的同一 stage-1 对象：`nop-compat/suite/`（schema/suite.json/2 active case/drivers/checks）、`nop-compat/runner/`（compare/assert/report 模型）、`nop-compat/recorder/nop/`（record/verify/compare/drivers/自测，重点 WI6 改动 `parseJsonLexeme`）、`nop-compat/tools/`（validate-suite/embed-suite）。Out of scope：Nop server boot（plan 禁止）、M3+ 语料面、WI8 修复本身。

## 2. Adversarial search directions actually pursued

1. **WI6 修复的二次效应（本审计核心增量）**：`parseJsonLexeme` 把所有语料数字变成 `JsonNumber` 后，逐个追踪每个消费点——comparator（正确处理）、断言值（**H-1 断**）、record-meta、driver 信封——node 直调实测每个分支。
2. **跨语言比较漂移（runner vs recorder）**：`-0`（双侧同归 `0e0`，一致）；>9 位指数（双侧同拒，一致）；`\u` 转义/孤立代理项（`parseJsonLexeme` 用 `String.fromCharCode` 逐单元解码，与 `JSON.parse` 语义一致；MoonBit 侧无对应直测，见 H-8 watch）；重复键（recorder 解析器 last-wins 静默接受，validator 拒绝——digest 字节守卫掩盖此歧义，H-7）；BOM（双侧同拒）；driver 实际输出侧词面坍缩（H-2）。
3. **record 污染**：record 写路径复核（仅 `writeStaging`，`--out` 显式；无任何指向 active expected 的缺省推导——WI5 结论维持）；新增面：staging 键名碰撞（H-5）、`--out` 不拒 suite 目录内路径（H-6）、record-meta 缺 digest/input pin（H-3）。
4. **input/expected 可复用**：路径全部 case 相对、编码 UTF-8、无绝对路径进 expected；xdef case 依赖 cli jar 的 classpath VFS（`/nop/schema/*.xdef`），jar 在位即可复现，但 jar↔commit 绑定无校验（H-4）；graphql 401 信封无时间戳/JWT/随机字段（WI5 结论维持，本审计未复 boot，静态复核 expected 无漂移）。
5. **code check 泄漏**：`checks/README.md` 仅描述输入语料来源与继承结构；`codeChecks: []`；grep 两 case 零 XNode/AST/内部类引用——无泄漏。
6. **mock-vs-real 驱动漂移**：`recorder.test.mjs` 头注自declared「mock drivers only」；mock cli 直接返回结构对象，绕过 `resolveCliJar`/work-root 拷贝清理/exit-code 捕获（这三段仅 `parseValidateOutput` 有直测），mock http 走注入 fetchImpl 绕过真实 fetch/Hophead——见 H-8。
7. **脆性路径**：`safeCaseDirName` 的 `_` 替换是双射性破坏点（H-5 实测碰撞）；`record.mjs` `parseArgs` 值以 `--` 开头会被当旗标（当前无此值形态，非活缺陷）；verify 先写 `--report` 再查 digest mismatch 后 exit 1（顺序无害）。

## 3. Commands run（本机实测；`NOP_PG_LIVE_TESTS` 未设；moon 0.1.20261207；未 boot Nop server）

| Command | Exit | Result |
| --- | --- | --- |
| `moon check --deny-warn` | 0 | green |
| `moon check --deny-warn --target all` | 0 | green |
| `moon fmt --check` | 0 | clean |
| `moon test --target all` | 0 | wasm **543/543**；js **506/506**；wasm-gc **500+4 unsupported**；native **546+2 unsupported**——与 plan 基线逐位一致 |
| `node nop-compat/tools/validate-suite.mjs nop-compat/suite --digest` | 0 | `628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff`（**digest 复确认**，与 suite.json/plan 基线一致） |
| `node nop-compat/tools/validate-suite.mjs nop-compat/suite` | 0 | suite.json + 2 case(s) (registry 2) + digest ok |
| `node --test nop-compat/tools/validate-suite.test.mjs` | 0 | 16/16 |
| `node --test nop-compat/tools/embed-suite.test.mjs` | 0 | 7/7 |
| `node --test nop-compat/recorder/nop/recorder.test.mjs` | 0 | 19/19 |
| `node tools/check-doc-references.mjs && check-doc-timeliness && check-docs-garbled --blocking` | 0 | 167 active docs；garbled 0（allowlist 6） |
| `node tools/check-plan-receipt-format.mjs` | 0 | 90 plans，0 malformed |
| `node tools/plan-status.mjs --check <wi7 plan>` | 0 | receipt integrity **PASS**（执行前合法「not delivery-ready」项待回执区填充） |

**非 gate 探针（findings 证据，node 直调 recorder 模块）**：

- `parseJsonLexeme('{"type":"http-status","value":401}')` → `a.value instanceof JsonNumber === true`；`evalAssertion(a, {status: 401})` → **`'failed'`**（应为 passed）；`array-length value:1` 对 `{files:[{}]}` → **`'failed'`**；`json-pointer-equals value:401` 对 `{n:401}` → `passed`（comparator 路径正确，唯 `Number(a.value)` 两分支断）。
- verify 实际通道词面坍缩：`compareByComparator('json-normalized', '9007199254740992\n', JSON.stringify(JSON.parse('9007199254740993'), null, 2)+'\n')` → **`'pass'`**（runner 同输入 `Ok(false)`）；`JSON.stringify(JSON.parse('1e400'))` → `'null'`；`JSON.stringify(JSON.parse('-0'))` → `'0'`。
- `safeCaseDirName('dsl:x#y_z') === safeCaseDirName('dsl:x_y#z') === 'dsl_x_y_z'`（碰撞成立）。
- `parseJsonLexeme('{"a":1,"a":2}')` → 静默 last-wins（validator 的 strict tokenizer 拒绝重复键，歧义由 digest 字节守卫兜底）；`parseJsonLexeme('\uFEFF{}')` → reject（与 `JSON.parse` 一致）。

## 4. Findings（severity 降序）

### H-1 — WI6 `parseJsonLexeme` 使断言值变 `JsonNumber`，`http-status`/`array-length` 的 `Number(a.value)` 恒为 NaN → 两个 active case 在 recorder verify 通道必然误判 `failed`（P1，活缺陷）

- **Anchor**: `nop-compat/recorder/nop/compare.mjs` `evalAssertion` 的 `http-status` 分支（`return v === Number(a.value) ? 'passed' : 'failed'`）与 `array-length` 分支（`r.value.length === Number(a.value)`）× `core.mjs readJsonFile`（WI6 起全部语料经 `parseJsonLexeme` 读入，数字值即 `JsonNumber` 实例）× 两个 active case 的断言面（`graphql:Query#introspection-auth-gate` step 断言 1 `{type:"http-status","value":401}`；`dsl:xdef#extends-basic` step 断言 2 `{type:"array-length","value":1}`）
- **Evidence**: 本审计 node 直调实测（见 §3 探针）：语料读入后 `a.value instanceof JsonNumber === true`，`Number(JsonNumber)` 无 `valueOf` 原始化路径 → `NaN`，`401 === NaN` 恒 false → 断言恒 `failed`，`verifyCase` 聚合后 **verify exit 1**。即 WI6 之后 Nop 参考 verify 对两个 active case 从「全 pass」变为「必然 fail」，且失败方向是假阴性（不产生假 pass，但破坏 oracle 基线工作流）。`json-pointer-equals` 分支不经 `Number()` 而走 `jsonNormalized` 的 lexeme 比较，实测正确——缺陷精确限于 `Number(a.value)` 的两处。
- **Severity**: **P1**——交付面内的活缺陷（recorder verify 是 owner §6 的迁移前 Nop 参考基线工具，当前对全部 active case 给出错误裁决）；rating rationale：功能破坏但方向保守（fail-loudly 而非假 pass），且不触及 MoonBit runner 通道，未达 P0。
- **Why-new**: WI5 F-1 只审了 comparator 数值路径；WI6 修复选择「词面保留解析」后未追踪 `JsonNumber` 在**断言值**消费点的二次效应。`recorder.test.mjs:286-306` 的断言自测全部传 plain-object 断言值（`{type:'http-status', value:401}` 字面量），从未经 `readJsonFile`/`parseJsonLexeme` feed，19/19 绿是窄验证盲区；既有 findings/bug notes/WIs 均未登记。
- **Suggested carrier**: **WI8**（按本报告自动修复）——修法二选一：① `evalAssertion` 对 `a.value instanceof JsonNumber` 先取 `a.value.lexeme` 再比较（与 comparator 同源语义）；② `JsonNumber` 增加 `valueOf(){ return Number(this.lexeme) }`。任一修法必须补「语料读入形态断言值」的正反例测试（经 `parseJsonLexeme` 读 case.json 后 eval），否则同类盲区必复发。
- **Disposition: → WI8**

### H-2 — F-1 修复只覆盖 expected/语料侧：verify 实际通道的 driver 输出经 plain `JSON.parse`→`JSON.stringify` 往返，词面仍坍缩为 IEEE double（>2^53 差异假 pass；`1e400`→`null`、`-0`→`0` 静默变形）；`compare.mjs` 头注「Both recorder feed sites use it」与实现不符

- **Anchor**: `nop-compat/recorder/nop/driver-http.mjs`（`parsedBody = JSON.parse(rawBody)`）与 `driver-cli.mjs`（stdout 结果同样经 `JSON.parse` 面）× `core.mjs verifyCase`（`actualText = JSON.stringify(output, null, 2) + '\n'`）× `compare.mjs` 头注（「Both recorder feed sites use it: the corpus read (core.mjs readJsonFile) and compareByComparator's expected/actual text parse」）
- **Evidence**: 本审计实测：`compareByComparator('json-normalized', '9007199254740992\n', JSON.stringify(JSON.parse('9007199254740993'), null, 2)+'\n')` → `'pass'`——同一输入 runner 侧 `Ok(false)`。`compareByComparator` 对 actualText 的 `parseJsonLexeme` 只能保留文本词面，而 driver 输出在进 comparator 前已被 plain `JSON.parse` 坍缩成 double，`JSON.stringify` 再把 `1e400`→`Infinity` 写成 `null`、`-0` 写成 `0`。另外 driver-http 读请求信封也用 plain `JSON.parse`：请求 body 中的大精度字面量发给 Nop 前就被舍入（请求侧漂移）。当前两 case 数值面全为安全整数，零现症。
- **Severity**: **P2**——verify 是迁移前 Nop 基线工具，未来语料出现大整数/高精度定点/超界指数时，Nop 基线 verify 会静默放过 runner 会判 fail 的差异（与 WI5 F-1 同型的残留半边）；另「duplicate-in-verified-sync」声明的覆盖面陈述不准确。
- **Why-new**: WI5 F-1 与 WI6 修复都只针对「corpus 读入」；driver 输出这一第三 feed 点两轮均未审。`recorder.test.mjs` 的词面正反例（:334-338、:372）两侧都用 `parseJsonLexeme` 构造，未模拟 driver 实际输出形态。
- **Suggested carrier**: **WI8**——把 driver 输出通道改为词面保真（driver 返回原始文本、由 `verifyCase` 直接以文本进 `compareByComparator`，或在 driver 内用 `parseJsonLexeme` 解析；请求信封同步），并把 `compare.mjs` 头注的 feed-site 清单改到与实现一致；测试补「driver 输出形态」正反例。
- **Disposition: → WI8**

### H-3 — record-meta 无 suite digest / 输入文件 pin：staging→active 人工审核环节无法机械识别陈旧候选（record 污染防错缺口）

- **Anchor**: `nop-compat/recorder/nop/record.mjs`（meta 面仅 `nopCommit/driver/nopDir/baseUrl/command/endpoint/timestampSource/recordedAt`）× `core.mjs writeStaging`（候选文件 + record-meta 落 `<out>/<safe-id>/`，无套件上下文指纹）× owner §6（「经维护者语义审核后再进入 active expected」是纯人工环节）
- **Evidence**: staging/ 现存两 case 候选（record-meta 记 Nop commit `7154bbd…`），但 meta 既不含录制时的 `suiteDigest` 也不含各 `input/` 文件的 SHA-256。若之后 input/ 或 suite 演进（WI9+ 大规模加 case 时必然发生），旧候选与当前 case 目录不再对应，审核者只能靠肉眼比对 `record-summary.txt`/git 历史判断陈旧性；record 也从不清理或标记 staging 里的旧候选（同 id 重录直接覆盖，中途废弃的候选永久留存）。record/verify 单向性本身完整（本审计复核：record 唯一写点 writeStaging；verify 只读 + 出口 digest 交叉核对；runner 零写路径——WI5 结论维持）。
- **Severity**: **P2**——当前仅 2 case 且刚录制，风险未现症；但 WI9+ 语料扩张后「stale 候选被误拷入 active」是该人工环节的结构性缺口，且 owner §6 明确此环节是 expected 进 active 的唯一闸门。
- **Why-new**: WI5 审了「record 不触碰 active」与 staging 隔离，未审「候选自身的可追溯性/新鲜度凭证」；WI6 未涉及。
- **Suggested carrier**: **WI8**——record-meta 增补录制时的 `suiteDigest`（core.mjs 已有同算法函数）与每个 input 文件的 SHA-256 + 字节数；record 重录时在 record-summary 声明是否覆盖了既有候选；README 审核清单加「核对 meta.suiteDigest == 当前 suite digest」一步。
- **Disposition: → WI8**

### H-4 — cli 通道的 Nop oracle pin 只核 git HEAD，不核 cli jar 的构建来源：commit pin 与实际执行字节可能脱钩（input/expected 可复用性/溯源缺口）

- **Anchor**: `core.mjs nopCommit`（`git -C <nopDir> rev-parse HEAD`）× `driver-cli.mjs resolveCliJar`（取 `nop-kernel/nop-kernel-cli/target/` 下版本号最大的 `nop-kernel-cli-*.jar`，排除 sources/original，无任何构建来源校验）× record-meta 的 `nopCommit` 字段（被当作 oracle 身份凭证）
- **Evidence**: cli jar 是 target/ 下的构建产物：worktree 处于 dirty 状态、jar 由旧 commit 构建、或 target 下残留多版本 jar 时，`resolveCliJar` 按字典序取「最新」jar——录制的 expected 与 verify 的实际行为来自哪个源码状态，meta 无法证明。jar 亦无 SHA-256 记录。xdef case 依赖 jar 内置 classpath VFS（`/nop/schema/*.xdef`），jar 内容即语料语义的一半，但该依赖物完全不在 pin 体系内。graphql 通道靠已 boot server，同样无版本/构建指纹（仅 base-url）。
- **Severity**: **P2**——record/verify 的「固定 Nop 参考」承诺在 cli 通道只兑现了 git HEAD 一半；换机器复现（input/expected 可复用的验收口径）时 jar 构建差异无法被 detect。
- **Why-new**: WI5 审了「commit pin 三方一致 + jar 在位」，未审「jar↔commit 绑定」；WI2–WI6 未登记。
- **Suggested carrier**: **WI8**——record-meta 增补 cli jar 文件名 + SHA-256（driver 已 resolve 到具体 jar，代价极小）；verify 侧在 record-meta 与当前 resolve 结果不一致时报 not-run/error 而非静默用不同 jar；README 复现说明加「录制后不 rebuild cli jar，或重录」约束。
- **Disposition: → WI8**

### H-5 — `safeCaseDirName` 的 `:`/`#`→`_` 替换非单射：不同 case id 可碰撞到同一 staging/work-root 目录（静默互覆候选）

- **Anchor**: `core.mjs safeCaseDirName`（`id.replace(/:/g,'_').replace(/#/g,'_')`）× `record.mjs writeStaging` × `driver-cli.mjs`（同一函数逻辑构造 work root）
- **Evidence**: 本审计实测：`safeCaseDirName('dsl:x#y_z') === safeCaseDirName('dsl:x_y#z') === 'dsl_x_y_z'`。feature 段（regex `[^#]+`）允许 `_`，故此碰撞形态对任意「feature 含 `_` 且 scenario 交换下划线位置」的 case 对成立：后录者的候选/工作文件静默覆盖前录者（record 不感知，审核者看到的是被覆盖后的残迹）。当前两 case id（`dsl:xdef#extends-basic`、`graphql:Query#introspection-auth-gate`）无 `_` 交叉，零现症。
- **Severity**: **P3**——碰撞需要特定 id 形态且后果限于 staging/work-root 互覆（不触 active expected）；但失效模式是静默的。
- **Why-new**: 既有 findings/登记未覆盖；WI4 引入该函数时未审单射性。
- **Suggested carrier**: **WI8**（随手修：分隔符改用不会出现在 id 字符类中的组合，如 `:`→`__`、`#`→`__` 或百分号编码；或 `writeStaging` 对同目录不同 id 的新增做拒绝）。
- **Disposition: → WI8**

### H-6 — `record.mjs --out` 接受任意路径，不拒绝 suite 目录内部：误用即把候选写入 suite/（digest 随即失配，但写已发生）

- **Anchor**: `record.mjs parseArgs/main`（`--out` 仅要求非空，无路径约束）× `core.mjs writeStaging` × `core.mjs suiteDigest`（walk `suiteDir` 下全部文件）
- **Evidence**: `record --out nop-compat/suite` 会把 `<safe-id>/expected/*.json + record-meta.json` 落进 suite 目录树；`suite.json.suiteDigest` 立即失配、validate-suite 与 verify 的 digest 交叉核对都会响亮失败——有兜底，但兜底是「事后 digest 报错」而非「事前拒绝」，且 staging 混入 suite 树后 cleanup 需要人手工定位。
- **Severity**: **P3**——需要误用才触发，且有 digest 兜底（fail-loudly，不产生假 pass）。
- **Why-new**: WI5 审的是「record 不指向 active 的缺省路径」，未审「显式误指」面。
- **Suggested carrier**: **WI8**（随手修：`--out` 解析后若 resolved 路径位于 `--suite` 之下则 usage error）。
- **Disposition: → WI8**

### H-7 — 严格 JSON「重复键拒绝」只在 validator 层，recorder 解析器静默 last-wins：同一语料两工具判定不同（格式歧义，digest 字节守卫掩盖）

- **Anchor**: `nop-compat/tools/validate-suite.mjs` strict tokenizer（拒绝重复键，WI5 §⑥ 登记）× `nop-compat/recorder/nop/compare.mjs parseJsonLexeme`（`obj[key] = parseValue()` 静默 last-wins，本审计实测 `{"a":1,"a":2}` → 值 2）
- **Evidence**: 若有人绕过 validator 直接改 case.json/expected 并同步 suite.json digest（digest 只看字节，重复键照样可算出一致 digest），recorder 侧按 last-wins 语义消费，schema/JSON 语义层无第二道闸。当前流程 validate-suite 是必跑门禁，风险被流程掩盖而非被实现消除。
- **Severity**: **P3**——validator 门禁在位，实际可达性低；属「两实现对严格 JSON 接受面不一致」的登记性歧义。
- **Why-new**: WI5 F-1/WI6 只处理数字词面；重复键接受面两轮均未比对。
- **Suggested carrier**: **WI8**（可选，一行修复：`parseObject` 对已存在键 `fail('duplicate key')`，与 validator/`JSON.parse` 语义收敛）。
- **Disposition: → WI8**

### H-8 — recorder 自测 mock 驱动绕过真实通道的半数路径；`\u` 转义/代理项字符串边界两实现均零直测（mock-vs-real 漂移 + 跨语言字符串边界，记录性）

- **Anchor**: `nop-compat/recorder/nop/recorder.test.mjs` 头注（「mock drivers only: no JVM, no HTTP host, no Nop checkout」）与 `mockCliDriver`（直接返回结构对象，绕过 `resolveCliJar`、work-root 拷贝/cleanup、execFile exit-code 捕获——此三段仅 `parseValidateOutput` 有直测）× `compare.mjs parseString`（`\u` 转义经 `String.fromCharCode` 逐单元解码，含孤立代理项）与 runner 侧（`runner_tests.mbt` 无任何 `\u` 转义/代理项/supplementary 字符测试，grep 实证）
- **Evidence**: 真实 cli/http 通道的端到端行为只在 live record/verify 时首次行使；`parseString` 的 `\u` 处理与 `JSON.parse` 等价（逐单元保真，孤立代理项保留），MoonBit `@json.parse` 的对应行为无对拍测试——跨语言字符串边界是「两边都没测」而非「测过一致」。
- **Severity**: **P3**——无现症；属测试覆盖面/同步声明精度登记。
- **Why-new**: WI5 抽样确认自测非恒真，但未审计 mock 绕过面与字符串转义边界；两轮均未登记。
- **Suggested carrier**: 无需新 carrier（记录性；WI8 修 H-1/H-2 时补「语料读入形态」测试可顺带覆盖 `\u` 正反例；真实通道端到端归 WI9+ live record 流程）。
- **Disposition: none（记录性）**

**合计**: P0 0 · P1 1（H-1）· P2 3（H-2、H-3、H-4）· P3 4（H-5、H-6、H-7、H-8）。P0–P2 各恰一个 carrier，全部归 **WI8**（未勾选，依赖关系正确：WI8 即「按本报告自动修复」）；P3 四项亦全部给出 WI8 随手修方向或显式记录性豁免，无 `docs/issues/` 新立必要。

## 5. Verdict

**needs revision**（P1 H-1 未裁决，阻塞口径 = 交付面内活缺陷：WI6 之后 recorder verify 对全部 active case 必然误判 fail）。修复归 WI8（roadmap 既有依赖序：WI7 → WI8），无新增 WI/issue 必要。

复核性结论（超出 WI5 清单的实测）：`parseJsonLexeme` 在 comparator 数值路径的修复本身正确（含 `-0`→`0e0`、>9 位指数同拒、BOM 同拒、strict-JSON 拒绝面与 `JSON.parse` 一致的 10 项负例实测）；record/verify 单向性与 runner 零写路径复核维持 WI5 结论；digest 复确认三方一致（validate-suite `--digest` / suite.json / 本审计独立复跑）；code check 零泄漏维持。

## 6. Residual watch-list

- **字符串 Unicode 边界**（H-8）：`\u` 转义/代理项/补充平面字符在 MoonBit runner 与 JS recorder 两侧均无直测；首个含非 BMP 文本的语料 case 落地时应两侧同补正反例。
- **graphql 401 信封的 server 版本漂移**：expected 钉稳定字段（WI5 裁决维持），但 `nop-msg` 文本/错误码在任何 Nop 升级后需重录；verify 未能在本审计实跑（server 禁 boot），H-1 修复后的首轮 verify 应在 WI8 收口时以 live 通道复核。
- **mock-only 自测声明**（H-8）：真实 cli/http 通道端到端首跑在 live record；WI9+ 扩语料时 mock 与真实通道的 parse 规则同步要随 driver 契约演进复核。
- **unsupported 计数基线**：本报告 §3 冻结 wasm 543 / js 506 / wasm-gc 500+4 / native 546+2，供后续对照（承 WI12 G-4 口径）。
- **`recorder.test.mjs` 自测的 feed 形态盲区**：H-1 证明「plain-object 直传」与「语料读入形态」是两个不同 feed 面；后续任何 comparator/assertion 语义修改，两类 feed 都要有正反例（promotion 候选：若第三次出现同类盲区，升格为 check script 断言测试 feed 面清单）。

## 门禁复跑记录（本审计独立实跑，`NOP_PG_LIVE_TESTS` 未设，moon 0.1.20261207，被审基线 HEAD `07b0f86`）

| Gate key | Command | Exit | Result |
| --- | --- | --- | --- |
| moon-check | `moon check --deny-warn` | 0 | green |
| moon-check-all | `moon check --deny-warn --target all` | 0 | green |
| moon-fmt | `moon fmt --check` | 0 | clean |
| moon-test-all | `moon test --target all` | 0 | wasm 543 / js 506 / wasm-gc 500+4 / native 546+2（与 plan 基线逐位一致） |
| validate-suite | `validate-suite.mjs --digest` + 套件校验 + validate-suite.test + embed-suite.test | 0 | digest 复确认 `628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff`；16/16 + 7/7 |
| recorder-selftest | `node --test nop-compat/recorder/nop/recorder.test.mjs` | 0 | 19/19（H-1 证明其 feed 面覆盖有盲区，门禁绿不代表 verify 通道正确） |
| age-docs | check-doc-references + check-doc-timeliness + check-docs-garbled --blocking | 0 | 167 docs；0 garbled |
| plan-check | `plan-status.mjs --check <wi7 plan>` | 0 | receipt integrity PASS（执行中合法未达项照实列出） |

（本报告写入即冻结；findings 修复归 WI8，报告不回写 disposition。）
