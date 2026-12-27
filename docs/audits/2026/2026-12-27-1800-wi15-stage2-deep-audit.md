# 2026-12-27-1800-wi15-stage2-deep-audit — M3 语料/适配/报告深度审核（WI9–WI14，bc75885..a0cecc7）

- Auditor: wi15cs-auditor（冷启动独立；异于 wi5cs-auditor / wi7cs-auditor）
- Date: 2026-12-27
- Plan: `docs/plans/nop-compat-suite/2026-12-27-1800-wi15-stage2-open-audit-plan.md`（M4-WI15）
- Audited object: M3 交付（WI9–WI14，`git log bc75885..a0cecc7`：WI10/WI11/WI12/WI13/WI14 五个交付 commit）
- Basis: `docs/architecture/nop-compat-suite.md` §3–§7、`docs/architecture/nop-compatibility-scope.md` §3/§4.5、`docs/age-guides/audit-execution.md`、AGENTS.md
- 本报告为冻结记录；disposition 状态只活在各 finding 的 carrier，不回写本报告。

## Verdict

**pass-with-findings** — 零 P0、零 P1、零 P2；P3 ×7（5 条为已知观察项复核 + 2 条本次新观察），全部显式 carrier（WI16+ 或记录性豁免），不阻塞 accept（plan 门槛：无 P0/P1 即 accept）。

独立复跑门禁全绿（清单见 §Provenance）；live Nop verify 未重跑，以 `/tmp/nop-baseline-report.json`（pass=220/fail=0/not-run=0/error=0）+ recorder 自测 55/55 + ci-report 全链替代并据此声明。

## 逐维度审计结论（①–⑧）

### ① Surface coverage vs 声明支持矩阵

- `suite.json` 声明 9 surface 枚举（http/graphql/rpc/dsl/config/storage/format/protocol/cli）；实际 active cases 覆盖其中 7 面：http 9 / graphql 8 / rpc 5 / dsl 12（xdef 5 + xdsl 2 + xmeta 2 + xpl 3）/ config 4 / cli 177（convert 4 + db-migration 173）/ storage 5，合计 220，与 `validate-suite`（registry 220）及 `reports/latest.json` 四态计数一致。
- `runner/support-matrix.json`（`nop-compat-support-matrix/1`）moonbit backend 仅声明 7 面、全 `not-run(missing-capability)` + 缺失执行器 note，未越出九枚举、无虚高声明；`recorder-nop` backend `pass` note 逐字钉 Nop commit ec71fe496785 与 digest c0ae83fe778f…，与实测一致。
- `format`/`protocol` 两面 zero-case 且 matrix 不声明——诚实（未覆盖 ≠ 已通过），合规（§7「未立项不得宣称」）。
- **结论：覆盖完整性 vs 声明口径无缺口；预期质量抽查（http/graphql 错误信封 + nop-error-code 断言、config 组 boot、storage 6-step CRUD + bindings）与 §4/§5 契约一致。**

### ② 内置 ORM/模型清单全量性

- 独立重算：inventory `nop-compat-inventory/1` 共 11177 items、44 families；orm family **171 physical files / 82 unique relPaths / 89 重复副本**（多模块 target/src 重复）——「82」是唯一 relPath 数而非重复数，WI14 计划/日志三处文档口径（物理文件逐个立 case）与实测一致，义务成立。
- **「每模型一 case」义务已履行**：机械重算 slug 映射（relPath kebab 化 + `-copyN` 去重）得 171 个期望 case 目录，与 `cases/cli/db-migration/orm-*` 实际 172 个比对——**missing 0**，唯一 extra 为 `orm-diff-add-column`（WI12 有意 fixture，checks/README 在案，非裁剪）。
- 引用闭包口径：98/171 orm items 带 `referencedEdges`（first-hop `x:extends`/`dict`），`caliber.referenceEdges` 明文声明「first-hop，非传递闭包——完整闭包由生产 loader 在 record/verify 时的 booted VFS 上下文解析」。**first-hop + 文档化声明为可审计充分口径**（与 §4.5「加载语义全量」义务对齐，未越权宣称闭包复验）。
- 方言注册表：registry 21 项 = nop-dao `_vfs/nop/dao/dialect` 18 个 .dialect.xml 全集 + 3 个 nop-orm-eql 测试方言（test-interval-literal/test-nulls-features/test-window-features）；分类 default-base ×1 / special-store ×1 / capability-mixin ×5 / reverse-helper ×1 / **real-db ×13 全部 `requires`+`not-run(host-unavailable)`**，仅 h2 挂真实 JDBC case `cli:db-migration#h2-migrate-observable`。与 §3.1 WI14 落地口径逐字吻合。
- **结论：清单全量性达标；对「82」语义的表述在任务书层面有歧义（见 F-7 不成立为语料缺陷），语料侧文档自洽。**

### ③ 输入/期望可复用性

- 字节钉定独立验证：172 个 orm case 的 `input/*.orm.xml` 模型副本（221 个非 baseline 文件）SHA-256 **全部命中 inventory items 哈希集**（唯一例外 `orm-diff-add-column/new.orm.xml`——WI12 有意演进 fixture，非内置副本，README 在案）；171 个 `baseline.orm.xml`/`empty.orm.xml` 为生成的空基线，非清单对账对象，口径正确。
- 泄漏 grep（expected/ + case.json，220 case 全量）：ISO 时间戳 `YYYY-MM-DDTHH`、JWT 前缀 `eyJ`、宿主绝对路径 `/Volumes/|/home/|/Users/` **零命中**。31 个 FAIL 形态 case 的 `errorMessage`（含宿主绝对路径）由捕获期 `profile.excludePointers` 排除，落地正确。
- `excludePointers` 59 个 case 使用（含双侧语义、捕获期排除两种用途），理由在 per-case checks/README（WI12 审计已逐案核，本次抽查未见反例）。
- **结论：可复用性达标，无时间/JWT/宿主路径泄漏。**

### ④ Comparator/assertion 语义

- 词面保留：`json-normalized` 数字按精确有理数、数组序保留、字符串码点精确——本批 220 case 无 numeric-close 使用，无全局容差引入。
- `excludePointers` 双侧（compare.mjs vs compare.mbt）WI9 已逐形态对齐；全文档指针 "" 的 JS/MBT 分歧为未用路径（见 F-3）。
- **31 FAIL-shape oracle 独立复核**：`cases/cli/db-migration` expected 中 141 clean（exitCode 0 + errorCodes 空）+ **31 fail-shaped（exitCode 0 + errorCodes 非空 ×4 分形：no-schema ×10 / parse-missing-resource ×19 / invalid-column-domain ×2 / invoke-method-fail ×1）**，断言分形逐一吻合（`/exitCode==0` + `/errorCodes/0 exists`），无成功/失败错位。oracle 形态 = exitCode + errorCodes（外部可观察进程契约），`errorMessage` 排除符合 §5「错误消息文本仅在契约规定时比较」。
- **冻结失败为 oracle 的教义裁决**：成立。这些是确定性加载失败（delta 惰性基在隔离 work root 不可解析等），Nop 侧与未来 MoonBit 侧按同一外部形态判定一致即为兼容语义；比 not-run 更强的证据（真实执行）。前提是每次 Nop 重录后 31 形态须重审——已由「重录必须语义审核」规则覆盖。保留观察：quarkus 失败 `exitCode=0`（非零退出才报错）是宿主形态而非领域语义，若上游修正退出码，冻结 oracle 会失效——属 oracle 身份锚（jar pin）职责，不构成本批缺陷。
- **结论：语义达标。**新观察：同批内错误面教义存在一处不一致，见 F-6。

### ⑤ Record 溯源

- record-meta pins：`meta.cliJar`（path+sha256）+ Nop commit 由 verify 消费（H-4：cli jar pin 失配 → case 报 `error`（oracle 不可信），绝不静默继续）——源码级复核 `core.mjs`/`verify.mjs` 成立；WI14 执行记录确认 jar 重建后 pin 刷新且 WI12 expected 逐字节一致。
- suiteDigest 逐时刻 vs 终态：已知 WI12 P3，见 F-4。
- config 组 boot：4 case 各自独立 `profile.config.group`（env-introspection-off / sysprop-introspection-off / invalid-boolean / invalid-integer）+ `bootOutcome` ready ×3 / boot-fail ×1——组隔离与拒绝路径面覆盖成立。
- bindings：step 间 `bindings`（`{step, pointer}`）显式声明、in-memory（如 user-crud-ordered `query.id ← save /body/data/id`）；login token 运行时注入、零入语料（grep 复核干净）。
- **结论：三 pin + 组 boot + in-memory bindings 溯源链成立。**

### ⑥ not-run/reason 口径

- moonbit backend 220/220 `not-run(missing-capability)`，每面带缺失执行器 note；`ci-report.sh` 实跑 `pass=0 fail=0 not-run=220 error=0 aggregate=not-run`——无任何冒充通过。
- 13 real-db 方言 `requires`+`not-run(host-unavailable)`（registry + driver §d 双处），不落不可验证 case。
- **结论：诚实。**

### ⑦ 内部类/方法泄漏

- 220 个 case title 全量抽取：全部为外部场景描述（入口/契约/错误面），无 Java 类名/方法名作契约。
- expected/ + case.json grep `org.nop.[A-Z]` / `java.lang` / `Exception` / `StackTrace`：命中仅 ① orm input 内上游文件原文 prose（`ClassNotFoundException` 出现在上游 xdoc 文本中——原字节保留，正确）② `cli/convert/error-unsupported-target-format` 的 errorMessage 钉了 `java.lang.IllegalArgumentException: …`（外部 CLI 进程 stderr 契约、WI12 有意裁决 + checks/README 在案——见 F-6 一致性观察）。
- **结论：case 均行使外部面（HTTP/CLI/config/storage），无内部 API 期待。**

### ⑧ 已知 P3 处置建议

| 已知 P3 | 本次复核 | 处置建议 | Carrier |
| --- | --- | --- | --- |
| WI8 loadRecordMeta 静默 null | `core.mjs` catch-all 返回 null；自测 H-4 钉「absent → null」 | 收窄 catch：仅 ENOENT 视为 absent；损坏 JSON/IO 错误应显式 error，否则 H-4 jar-pin 门禁可被损坏 meta 静默绕过 | F-2 |
| WI9 全文档指针 "" JS/MBT 分歧 | 现语料未用全文档指针 | 两侧对齐（建议统一为 null）或在 comparator 契约明文禁止 "" 指针；落地前保持禁用即可 | F-3 |
| WI12 record-meta 逐时刻 digest | 属增量录制固有 | 冻结提交时在套件层重钉终态 digest（record-meta 保留 per-moment 原值作历史），或在 record-meta 明文注明「非终态」 | F-4 |
| WI14 nopDir 宿主绝对路径 + 日志计数措辞 | `inventories/nop-builtin-models.json.nopDir=/Volumes/data2/...`（generatedAt 静态快照，不参与 digest 对账） | inventory 下次再生（HEAD 漂移已触发 exit 3）时改 repo-relative 或环境注入；日志计数措辞随下次触碰该日志时修正 | F-1 / F-5 |

## Findings

### F-1 · P3 · inventory `nopDir` 为宿主绝对路径（已知 WI14 P3，复核确认）

- **Anchor**: `nop-compat/suite/inventories/nop-builtin-models.json` 字段 `nopDir`
- **Evidence**: `"nopDir": "/Volumes/data2/app/nop-entropy-wt/nop-entropy-master"`
- **Why this level**: 纯可移植性/卫生；`check-inventory.mjs` 用 git pin（`pinnedCommit`）而非 nopDir 对账，运行时无误用路径；套件语料宣称语言中立，含宿主绝对路径属 P3。
- **Why-new**: WI14 closure audit 已记此条；本审为独立复核 + 处置建议（下次再生时改 repo-relative），非新缺陷。
- **Carrier**: WI16+（inventory 再生 WI 顺带）
- Disposition: → WI16+

### F-2 · P3 · `loadRecordMeta` 把「meta 损坏」与「meta 缺失」都吞成 null（已知 WI8 P3，本次补充危害面）

- **Anchor**: `nop-compat/recorder/nop/core.mjs` `loadRecordMeta`（catch-all → `return null`）
- **Evidence**: `try { …readFile(record-meta.json)… } catch { return null }`；recorder 自测 H-4 只钉 absent → null
- **Why this level**: H-4 门禁（cli jar pin 失配 → error）在 record-meta JSON 损坏时会静默降级为「无 pin、不强制」，oracle 不可信却不报 error。当前 staging 为本机临时目录、风险触发面窄，故 P3 而非 P2。
- **Why-new**: WI8 仅记「静默 null」现象；本审补齐危害链（绕过 H-4）与处置口径（仅 ENOENT 视为 absent）。
- **Carrier**: WI16+
- Disposition: → WI16+

### F-3 · P3 · 全文档指针 "" 的 JS undefined vs MBT null 分歧（已知 WI9 P3，复核确认未用）

- **Anchor**: `nop-compat/recorder/nop/compare.mjs` vs runner compare（全文档指针语义）
- **Evidence**: WI9 closure audit 记录「全文档指针 "" JS undefined vs MBT null 的未用分歧为 P3 观察」；本审 grep 现语料无全文档指针使用。
- **Why this level**: 当前零语料命中，无实际误判路径；一旦未来 case 使用 "" 指针即两侧判定分叉，故需对齐或禁用声明。
- **Why-new**: 已有记录；本审为冷启动复核 + 处置建议（对齐为 null 或契约禁用）。
- **Carrier**: WI16+
- Disposition: → WI16+

### F-4 · P3 · record-meta 逐时刻 suiteDigest 与终态 digest 不同（已知 WI12 P3，复核确认）

- **Anchor**: record-meta（staging，gitignored）内 per-moment `suiteDigest` vs `suite.json.suiteDigest`（终态 c0ae83fe778f…）
- **Evidence**: 增量录制（WI9→WI14 五批）期间各时刻 digest（cad010e… / 4343e855… / 598e7ce1… 等）与终态不同属固有；verify 以终态 suite.json 为准。
- **Why this level**: 无判定歧义（verify 只信终态 + 重算），仅历史 meta 不可直接对账终态。
- **Why-new**: WI12 已记；本审冷启动复核成立。
- **Carrier**: 记录性豁免（WI16+ 可顺带在 record-meta 加「非终态」注记）
- Disposition: → 记录性豁免

### F-5 · P3 · WI14 日志自测计数措辞（已知 WI14 P3，复核确认）

- **Anchor**: `docs/plans/nop-compat-suite/2026-12-27-1700-wi14-inventory-baseline-plan.md` Execution（自测计数措辞）
- **Evidence**: WI14 closure audit 记「日志自测计数措辞——实为 2 个 node:test」。
- **Why this level**: 纯措辞，不影响证据真实性。
- **Why-new**: 已有记录，无重复载体价值。
- **Carrier**: 记录性豁免
- Disposition: → 记录性豁免

### F-6 · P3 ·（新）错误面断言教义同批不一致：`cli/convert/error-unsupported-target-format` 钉宿主异常 prose

- **Anchor**: `nop-compat/suite/cases/cli/convert/error-unsupported-target-format/case.json`（assertion `/errorMessage` = `"java.lang.IllegalArgumentException: unsupported transformation from xdef to json"`）+ `expected/convert-result.json` + `checks/README.md`
- **Evidence**: 该 case 把含 Java 异常类名的完整错误消息钉为 assertion + expected；同批 31 个 db-migration FAIL 形态则有意排除 `errorMessage`（§5「内部异常类名/栈不比较，错误消息文本仅在契约规定时比较」）。
- **Why this level**: WI12 审计已将其裁决为「错误形态钉精确签名」的有意错误面（CLI 进程 stderr 属外部进程契约），checks/README 在案，非违规；但宿主异常类名随 quarkus 升级即脆断，且与同批主流教义并存会造成后来者效仿歧义。不阻塞、不要求立即改。
- **Why-new**: WI12 记录的是逐案裁决；本审指出的是**批内教义一致性**风险（两种错误面钉法并存、无统一判据文档化），为独立新观察。建议在 `drivers/cli/convert.md` 契约中明文记录「errorMessage 仅 CLI 进程 stderr 契约且逐案声明」的判据。
- **Carrier**: WI16+
- Disposition: → WI16+

### F-7 · P3 ·（新）「82」语义歧义：任务层表述「82 duplicated relPaths」与语料实测「82 unique / 89 重复副本」

- **Anchor**: 本计划 Goals ②（「82 重复 relPath 处理」表述）vs `nop-compat/suite/inventories/nop-builtin-models.json`（171 physical / 82 unique relPath / 89 duplicates beyond first）vs WI14 计划/日志三处文档口径
- **Evidence**: 独立重算见 §②；语料与 WI14 文档口径自洽（物理文件口径，`-copyN` slug 全覆盖，missing=0）。
- **Why this level**: 纯表述歧义，语料侧无缺陷；义务判定不受影响。
- **Why-new**: 以往审计均按 WI14 正确口径表述；「82 duplicated」的说法仅出现在本计划 Goals 行。记录以免后续审计者沿用误读。
- **Carrier**: 记录性豁免（计划 Execution 节已按本报告口径澄清）
- Disposition: → 记录性豁免

## Provenance（who / when / how）

- **Who**: wi15cs-auditor，冷启动独立审计（本会话首次读取被审对象；异于 wi5cs-auditor、wi7cs-auditor、wi9–wi14 各 executor/reviewer/closure-auditor）。
- **When**: 2026-12-27（Asia/Shanghai 会话时间），审计 HEAD `a0cecc7`（工作树仅含本计划未跟踪文件，代码面零改动）。
- **How — 独立复跑**（全部本机实跑，非引用既有记录）：

| Gate | Command | Exit | Evidence |
| --- | --- | --- | --- |
| moon-check | `moon check --deny-warn` | 0 | CHECK1_OK |
| moon-check-all | `moon check --deny-warn --target all` | 0 | CHECK_ALL_OK |
| moon-fmt | `moon fmt --check` | 0 | FMT_OK |
| moon-test-all | `moon test --target all` | 0 | wasm 550/550 · js 513/513 · wasm-gc 507+4 unsupported · native 553+2 unsupported（与计划口径一致） |
| validate-suite corpus | `node nop-compat/tools/validate-suite.mjs nop-compat/suite` | 0 | suite.json + 220 cases（registry 220）+ digest ok |
| validate-suite --digest | 同上 `--digest` | 0 | `suiteDigest c0ae83fe778f7cec9c5d2004df836d81bf1134ed1927ac954a2ac745c42c81f5` |
| suite validator tests ×4 | `node --test validate-suite.test.mjs embed-suite.test.mjs check-inventory.test.mjs check-support-matrix.test.mjs` | 0 | all pass, 0 fail |
| recorder-selftest | `node --test nop-compat/recorder/nop/recorder.test.mjs` | 0 | tests 55 / pass 55 |
| ci-report | `bash nop-compat/tools/ci-report.sh` | 0 | v0.6.0 digest c0ae83fe…：pass=0 fail=0 not-run=220 error=0；committed summary 落 latest.json |
| ci-report --self-test | `bash nop-compat/tools/ci-report.sh --self-test` | 0 | dangling override rejected / registry drift detected |
| inventory-check | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json` | **3** | `HEAD a45a6a9c != pinnedCommit ec71fe49… — regenerate…never silently recompute`——Nop 外部仓并行漂移触发守卫，**属守卫正确行为**（先断言 pin、漂移即失败、绝不静默重算），据实记录；再生属 WI16+ 载体动作，非本审范围 |
| age-docs | `check-doc-references.mjs` + `check-doc-timeliness.mjs` + `check-docs-garbled.mjs --blocking` | 0 | 167 docs / 64 docs / 349 files，Likely garbled 0 |
| check-plan-receipt-format | `node tools/check-plan-receipt-format.mjs` | 0 | 98 plans，0 malformed |
| plan-status --check | `node tools/plan-status.mjs --check <本计划>` | 0 | receipt integrity PASS（not delivery-ready 属 Phase 2 未执行的正确中间态） |

- **独立重算（非门禁）**: orm 171/82/89 口径、`-copyN` slug 覆盖（missing 0）、输入模型字节哈希 vs inventory 哈希集（221/221）、141+31 FAIL/CLEAN 分形、errorCodes ×4 分形计数、dialectRegistry 21 vs nop-dao 18+3、泄漏 grep、220 title 抽取、loadRecordMeta/H-4 源码复核。
- **Live verify 替代声明**: 未重跑 live Nop verify（不 boot Nop 服务器）。以 `/tmp/nop-baseline-report.json`（`pass=220 fail=0 not-run=0 error=0`）+ recorder 自测 55/55 + ci-report 全链替代并据此声明；本审未重算 coordinator payload 归一化（沿 WI14 先例：正常职责外）。
- **Nop worktree 纪律**: `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 只读（仅 find/node 读操作）。

## Coverage Account（⑧ 维度逐一在案）

①支持面对照 ✅ · ②清单全量+slug 覆盖+闭包口径+方言对照 ✅ · ③字节钉定+排除口径+泄漏 ✅ · ④比较器/FAIL oracle 教义 ✅（F-6 一致性注记） · ⑤三 pin/组 boot/bindings ✅ · ⑥not-run 诚实 ✅ · ⑦无内部泄漏 ✅ · ⑧已知 P3 处置建议 ✅（F-1..F-5）
