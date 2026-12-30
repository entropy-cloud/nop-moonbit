# Dev Log 2026-12-30（nop-dsl-compat worktree）

### 2026-12-30 — WI6 Phase 1：XLang 语义契约裁决（Nop 侧只读探针 + 四态裁决表落 owner doc）

- 冷启动执行者（dsl-wi6-executor，独立子代理）在 worktree HEAD `43b1d22`（branch `nop-dsl-compat`）执行。owner doc `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md` 新增 §10「XLang 兼容执行契约裁决（dsl:xlang，WI6）」：四态裁决表（支持/显式拒绝/channel-gap/Deferred）逐构造落行，每行锚 Nop 实名文件或实测命令；与 §2（基础语法）/§3（转义决策表）/§6（MoonBit 映射表）交叉引用不重述。
- Nop 侧只读探针（oracle checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` @ `cc59fa9ab0`，全程只读）：
  - 错误码族实名锚 `XLangErrors.java`：`nop.err.xlang.xpl.not-allow-unknown-tag`（:473）、`nop.err.xlang.xpl.unknown-tag-attr`（:334，ARG_ALLOWED_NAMES）、`nop.err.xlang.exec.scope-var-is-undefined`（:698）。
  - raise 点：`XplParseHelper.java` newAttrError(ERR_XPL_UNKNOWN_TAG_ATTR) 两处 raise 点（unknown-tag-attr，allowedNames 参数）、`XLangSemantics.java` `getScopeValue`（scope 变量未定义即抛，父链回溯语义锚 `IEvalScope.java` 父链回溯注释行）。
  - `c:*` 词汇实名锚：`InternalTagCompilers.java` static 块 registerTagCompiler 注册表（实数 29 条 = 24 条 `c:*` 含 c:break + 5 条无条件 `macro:*`；初版探针记录漏计 c:break 与 macro:*，Phase-4 复审 P2-1 后按 oracle 源逐条重数修正——见下方修正条目）；`XplConstants.java`（TAG_C_UNIT/TAG_C_SCRIPT、`ATTR_XPL_IS`、`LANG_NAME`/`ARGS_NAME`/`RETURN_TYPE_NAME` 常量）；`xpl.xdef` 头注释（xpl:is 动态标签、xpl:allowUnknownTag 语义）。
  - 词法/语法锚：`XLangLexer.g4` `TemplateStringLiteral` 产生式（double-backtick 转义）、`XLangParser.g4` 表达式产生式；配置面 `XLangConfigs.java`（antlr 嵌套上限等）。
  - oracle jar 实测（`nop-kernel-cli-2.0.0-SNAPSHOT.jar`，probe 目录 `/tmp/wi6-probe`）：
    - `validate bad-root.xrun`（冻结 case 输入）→ exit 1、stderr `[FAIL] bad-root.xrun`、全流 `nop.err.xlang.xpl.not-allow-unknown-tag`。
    - `validate bad-attr.xrun` → exit 1、`[FAIL]`、`nop.err.xlang.xpl.unknown-tag-attr`、日志「允许的属性为[lang, args, returnType]」。
    - 合法形 `<c:script xmlns:c xmlns:x lang="xpl">`（good.xrun 合成）→ exit 0、`[OK] good.xrun`、`Validation completed: All 1 file(s) passed.`。
    - `validate` 无参 registry dump 实证 fileType `xrun` → `io.nop.xlang.xpl.loader.NoneXplModelLoader`（xpl.register-model.xml）。
  - quarkus `nop-cli-2.0.0-BETA.1.jar` 存档确认于 oracle checkout（求值通道 gap 沿 driver §b 冻结实测记录，未复跑全量通道探针——driver 契约已冻结该结论）。
- 裁决落点： MoonBit「支持」基线 = `modules/nop-xlang/src/expr.mbt` AST 变体集 + `nop-core/value` 收敛语义；偏差清单 D-1~D-5（JS double→VInt/VDec、undefined/null 合一、单层 Env 无 scope 链、无 JS Number() 强转、内置表收窄 IF/SUM/LEN）。`unverified` 项如实标注：位运算/正则/`new`/函数定义文本级拒绝覆盖度、Java 侧逐类型转换边界、`xpl:is` 与模板字面量（Deferred）。
- Owner-doc update required：已由 §10 新增满足；裁决未引入新风险项（channel-gap 与 ISS-0054 均为既有登记），无需新开 issue。

### 2026-12-30 — WI6 Phase 2：`.xrun` reject face 落 runner adapter + 显式拒绝面 + 矩阵翻转

- reject face 落位 `nop-compat/runner/driver_xlang.mbt`（`dsl:xlang` `xlang.validate` adapter，14 声明契约合法注册路径）：`nop-serialization/xml` 良构扫描 + 冻结词汇裁决——未知根标签 → `nop.err.xlang.xpl.not-allow-unknown-tag`、`c:script` 未知属性 → `nop.err.xlang.xpl.unknown-tag-attr`（allowedNames=[lang, args, returnType]），信封 `{exitCode, files:[{file,status}], summary}` 与两份冻结 expected 逐字对齐（比较复用 `json_normalized_excluding`，零重实现）；合法 `<c:script lang="xpl">` 形接受（exitCode 0）；`xlang.evaluate` 结构性不支持（gate=ISS-0054）。落位理由（不 wire nop-xpl parse）见计划 Execution 记录 2。
- 契约向量：`driver_xlang_tests.mbt` 8 例（bad-root/bad-attr 冻结形镜像 + 双码 per-case 不混用 + 合法形正例 + malformed XML fail-loud 不发明码 `[U]` + evaluate 拒绝 + 注册路径 + 嵌入矩阵翻转解析）；`modules/nop-xlang/src/reject_tests.mbt` 6 例显式拒绝向量（未收编二元/一元运算符、内置表外调用、非数值操作数、未定义变量、null 非 optional 成员 → fail-loud 零静默，树遍历与 VM 双引擎对拍）。
- 矩阵翻转（机器派生）：首日裁决 per-case caseOverrides（`flip_override` NotRun→Pass 机制原生支持，纠正计划「必须整体翻转 dsl surface」的预判，见 Execution 记录 1）——临时 flip harness 解析 support-matrix.json → 两次 flip_override → `serialize_support_matrix` 回写（harness 已删）；dsl surface 条目维持 not-run(missing-capability)（note 更新 WI6 口径）；`registry_generated.mbt` 经 `embed-suite.mjs --matrix` + moonfmt 再生；`check-support-matrix.mjs` exit 0（232 case 覆盖完整）。`report-cli` summary pass=2/not-run=230，2 条冻结 case = pass 无 reason。
- README/INV 更新：`nop-compat/runner/README.md` 模块表增 driver_xlang 两行 + 边界行修正（仓内 nop-* 依赖如实列出）；`modules/nop-xlang/README.mbt.md` 7 文件布局 + reject_tests 登记 + 保真/降级与宿主排除项声明。
- 验证（实跑）：runner `moon test --target native` 169/169；nop-xlang src 包 16/16；`moon check --deny-warn` exit 0；`moon fmt --check` exit 0；`ci-report.sh` exit 0（pass=2 fail=0 not-run=230 error=0）；`nop-compat/suite/` git status 零改动。

### 2026-12-30 — WI6 Phase 3：`dsl:xlang` 证据固化 + 全树门禁收口

- 全门禁实跑 exit 0：`moon check --deny-warn`（48 tasks）、`moon check --deny-warn --target all`（1459 tasks）、`moon fmt --check`、`moon test --target all` 全树四后端（wasm 2440/2440、wasm-gc 2383/2379+4 unsupported、js 2385/2385、native 2445/2443+2 unsupported；新基线 `check-test-counts.mjs 2440,2383,2385,2445` exit 0，+14 = runner 8 契约向量 + nop-xlang 6 拒绝向量）、`moon-test-xlang`/`moon-test-xpl` 成员级四后端全绿、`moon info` mbti 零 diff、`digest-consistency` exit 0、`report-cli` suiteVersion=1.1.0/digest `65e812b8…` 一致、`ci-report.sh` exit 0（latest.json 再生入库）、`age-docs` 三守卫 + `check-log-order.mjs` exit 0、`plan-check` exit 0。
- channel-gap 声明落盘：owner doc §10.3「无 active 求值 case 期间不宣称求值兼容」+ gate=ISS-0054；`[V]/[S]/[U]` 证据等级逐条标注于 owner doc §10 裁决表、driver_xlang.mbt 头注、契约向量注释。
- Verification ledger：round-1 时点为 payload `6e9fcc13…`（已被后续轮次取代，见下方条目）；**最终 ledger = plan `## Verification` 的 `- payload` 行现值（commit-plan snapshot 定点复现；hash 以该行实时值为准，本日志不内联 hash 以免自引用漂移）+ 11 条 pass 行（verify 清单全键，payload= token 均为 feaca467…）+ NOTE 区**。Phase 4 复审勾选框与 `## Closure` 未触碰（coordinator + 独立复审者/closure auditor 所有）。

### 2026-12-30 — WI6 Phase-4 复审 P2-1 修正：`.xrun` 装载通道词汇表补全（c:break + macro:*）

- 复审发现 `xrun_root_tags()` 初版仅 23 条（漏 `c:break`，且未含 `macro:*`），与代码/日志「[S] 全注册表」声明不符：合法 `<c:break>` 根 .xrun 在 Nop 会装载接受而在 MoonBit 侧误判 not-allow-unknown-tag。按 oracle 源 `InternalTagCompilers.java` static 块逐条重数：**29 条 = 24 条 `c:*`（含 c:break）+ 5 条无条件 `macro:*`（var/gen/script/for/if）**，无条件注册（非 optional）。
- 修正：`xrun_root_tags()` 扩为 29 条全表；新增契约向量 `xlang validate legal c:break and macro root forms are accepted`（`<c:break>` 根与 `<macro:var>` 根均装载接受、exitCode 0）。runner 测试 169 → 170。
- 代码/文档声明同步修正：driver_xlang.mbt 头注（29 条全表实数）、runner README 模块行、owner doc §10 `c:*` 行（24+5 实数）、本日志 Phase-1 条目词汇声明（修正标记留痕）。
- 门禁重跑（P2-1 落地后全刷新）：`moon check --deny-warn` exit 0；`moon fmt --check` exit 0；`moon test --target all` exit 0（wasm 2441/2441、wasm-gc 2384/2380+4 unsupported、js 2386/2386、native 2446/2444+2 unsupported）；`check-test-counts.mjs 2441,2384,2386,2446` exit 0；plan-check exit 0；三文档守卫 + log-order exit 0。payload 重算定点复现（双 snapshot 一致，时点 hash 略——中间时点记录，后经 closure audit P1-1/P2-1 计数措辞修正与 stale-hash 清理再重钉）：最终定点复现值以 plan ## Verification 的 `- payload` 行现值为准（hash 以该行实时值为准，本日志不内联完整 hash 以免自引用漂移）。**
