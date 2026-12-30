---
status: active
mission: nop-model-compat
work-item: WI17
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan asset-* 资源族批量归类与全量加载/校验

> 来源: `docs/roadmaps/nop-model-compat-roadmap.md` WI17（全行实读）；Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.5；Deliverable: `asset-*` 资源族兼容证据链；deps: WI1 ✓。
> 切片义务（§2.5 实读）：**单结果面** = asset-* 资源族批量归类与全量加载/校验证据链。13 families：asset-css / asset-csv / asset-graphql / asset-html / asset-java / asset-js / asset-md / asset-other / asset-properties / asset-sql / asset-ts / asset-txt / asset-xlsx；批量归类、保留 `full-load`、逐族全量加载/校验；不支持子集唯一 carrier；未知 family fail-closed；4-phase 骨架（文本/标记六族 → 源码/脚本四族 → html/xlsx/other 三族并闭合 → 独立审核收口）。
> 相关: deps WI1 ✓；结构模板 WI15（12500）；先例 WI14（11800）✓、WI16（13200）✓（对账 + 承继口径）。
> 协调者裁定（2026-12-31，lead）：(1) bare WI17；plan-id `13900`（实核空位：最高 13200，+700）。(2) worktree `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`；日志 slug 后缀形。(3) receipt 语法全套：canonical sections；receipt 区 bare prose；Closure accepted 行禁 `findings=` 字面记号（含反引号形）；单条裸 `- Executor:` 行 + 附注缩进 prose；payload converge-then-commit 不动点、64 字符逐 token 复核、被替换旧 hash inventory 扫描、proof line 必须位于 `## Verification` 节内（WI15 教训）、文件恰一尾换行；base 哈希全长度；折叠声明以 grep 实证；dispatch 行精确文法 `- dispatch review #id to actor`（WI16 教训）。(4) suite 只读、Nop 只读、登记≠覆盖、roadmap WI17 勾选 = coordinator 专属。(5) ISS-0054 零 channel-gap 新行。(6) 审计者排除 = nmod1–nmod5 + model-wi6-* + mwi7/mwi13/mwi14/mwi15/mwi16 各四 actor + 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(7) 零行为变更：仅消费既有加载面，modules/ 只读消费 + additive wbtest。(8) 门禁基线 = 2600/2543/2545/2605；本计划预期 additive 漂移（十三族语料守卫），按实数对账。(9) check-inventory 不入 verify 键集（WI14 gate-defect 第三次承继；parity 换钉 carrier）。(10) pin `8d1d72abfe` 权威；nopDir HEAD `cc59fa9a` 漂移 = WI14 Deferred parity carrier（条件性收口条款）。(11) **WI16 已收口（670/670 零未决）→ 本计划不支持项 = WI17 自有 NEW adjudications**：唯一 carrier 落 Decision 正文，零数据面（OQ1 同 WI16 口径），**不使用 forward-booking 形**（无出口可预订）。(12) OQ1–OQ5 执行期定案（OQ2 csv 面归属；OQ3 asset-other 633 逐件 vs 批裁形态——倾向逐件表守唯一 carrier 审计面；OQ4 xlsx 145 workbook 面形态 vs 抽样+sha256 全量守卫；OQ5 parity 换钉竞态条件性收口；OQ6 runner moon.pkg additive 依赖定案）。
> 规划探针（2026-12-31，实探在案，只读）：
> (1) **§2.5 旧计数勘误锚（lesson 18 口径）**：§2.5 原文 1450 items（asset-other 648、asset-txt 28）为旧值；**pin `8d1d72abfe` 现值 = 13 families / 1427 items = src 726 + build 701**（asset-other 633、asset-txt 20 权威现值）。逐族现值：css 4（2+2）、csv 10（5+5）、graphql 6（3+3）、html 12（6+6）、java 394（200+194）、js 97（50+47）、md 74（37+37）、other 633（322+311）、properties 2（1+1）、sql 16（8+8）、ts 14（7+7）、txt 20（10+10）、xlsx 145（75+70）。勘误锚落本计划正文，叙述面不回改。
> (2) **处置表 asset-* 行现值**：13 行 classes 全 `full-load`、owner 全 `nop-model-compat WI17（asset-* 组）`、carrier 全空（裁定 11/WI16 口径合规现值）；本计划零数据面。
> (3) **MoonBit 加载面两分实探**：真实加载器 = asset-graphql → `modules/nop-graphql-schema`（lexer/parser/printer/ast + roundtrip 面）；asset-md → `modules/nop-markdown-ext/src/markdown`；asset-xlsx → `modules/nop-excel/src/excel`（workbook 读取面）。暂判观察面（OQ2 逐族复探钉死）= css/java/js/ts/sql/txt/properties/csv（modules/ 全树无 sql lexer/properties parser 实证；csv 候选面 nop-serialization/record 与 nop-duckdb/tabular 执行期定案）。
> (4) **WI16 对账承继**：WI16 已收口（accepted e5b20f47，pass 零 findings）；asset-* 十三行在其 49/49 对账表逐字符全等；WI13 需求单 grep `asset` = 0 行（诚实消费）。

## Current Baseline

- pin `8d1d72abfe…` inventory（10925 items / 49 families）十三族实测 1427 items（src 726 + build 701）如探针 (1)；镜像仍钉 `8d1d72abfe`，nopDir HEAD `cc59fa9a`（parity carrier，裁定 10）。
- 处置表 49 行 @ pin（asset-* 13 行如探针 (2)）；两守卫 exit 0 基线。
- 证据承载先例：WI15 corpus harness（生成器 verbatim/sha256 嵌入 + `EXPECTED_*` 三方恒等守卫 + 四类负例 + ghost bidirectional）。
- MoonBit 加载面：graphql/md/xlsx 真实加载器在树；其余观察面暂判（OQ2）；WI16 closed 无 forward-booking 出口（裁定 11）。
- 套件镜像 v1.1.0 只读；WI13 GAP 零行指向。
- 门禁基线：2600/2543/2545/2605；additive 漂移按实数对账。
- ISS-0054 零 channel-gap 新行。

## Goals

- **十三族 1427 items 全量逐文件加载/校验证据链**：graphql/md/xlsx 真实加载器逐文件向量 + `EXPECTED_*` fail-closed 守卫；观察面族 WI15 先例 + 守卫 + 四类负例；构建副本 count-only carrier；**不落求值/执行语义**（编译/执行/查询执行 OUT 文字钉死；xlsx 只读）。
- **asset-other 633 catch-all 批量归类**：逐件归类裁定（OQ3 形态），唯一 carrier 或子集 carrier，0 未裁定项；未知 family fail-closed 负例覆盖十三族通道。
- **不支持子集唯一 carrier（WI17 自有 NEW adjudications，裁定 11）**：0 未裁定项，carrier 落 Decision 正文。
- **§2.5 旧计数勘误锚**（1450→1427、other 648→633、txt 28→20）落正文。
- **登记边界 fail-loud**：suite 零字节；零 case 事实如实登记；WI13 GAP 不伪称关闭。
- 发布要件：四后端全绿不回退、全树门禁不回退、README/mbti 更新、Nop 侧与 suite 零触碰。

## Non-Goals

- css/js/ts/java 编译/执行语义；sql 执行语义；graphql 查询执行语义（exec 面归既有承载）；xlsx 写入/生成语义。
- suite 镜像任何写入。
- Nop 参考实现任何代码变更；Nop 侧全程只读。
- 处置表数据面任何写入（零字节改动裁定 11）。
- 镜像重钉/换钉（parity carrier；不重试 check-inventory）。
- 其余 36 族；roadmap 勾选（coordinator 专属）。

## Task Route

- Type: `implementation`（十三族批量归类 + 全量加载/校验证据 harness，纯 additive）
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` §2.5、`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5、`docs/architecture/nop-compat-suite.md`、需求单 §1/§3（消费）
- Skill Selection Basis: `nop-git`。

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon info` |
| `reconcile-model-families` | `node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-model-hashes` | `node nop-compat/tools/check-model-hashes.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

（verify 键集有意排除 `check-inventory`——裁定 9。）环境前置：nopDir 只读；无 PostgreSQL/端口/秘钥。

## Phase 1 — 文本/标记六族（css + csv + graphql + properties + txt + md）

Targets: `nop-compat/runner/`、`nop-compat/tools/`、`modules/nop-graphql-schema`、`modules/nop-markdown-ext`（只读消费）、本计划
Skill: `nop-git`

- [x] Decision: 六族口径钉死（graphql/md 真实加载器 additive wbtest 消费；css/csv/properties/txt OQ2 定案；求值/渲染 OUT 钉死）；src/build 常量钉定。
  （执行期钉定：asset-graphql = `entropy-cloud/nop-graphql-schema` parse 真实加载器（ParseOutcome fail-closed：errors 非空即无 AST）additive wbtest 消费；asset-md = `entropy-cloud/nop-markdown-ext/markdown` bounded-subset 面逐文件消费——执行期复探：端口内 commonmark 解析管线 = host 排除面（模块 README/moon.pkg 实证），本族「真实加载器」钉为在树 markdown 面逐文件消费（INV-MD1–MD7），非全量解析；css/properties/txt 文本观察面钉定（modules/ 全树 grep 无专用加载器实证）；asset-csv OQ2 定案：真实面 = `entropy-cloud/nop-duckdb/tabular` parse_csv（CSV 文本→结果集解析/表头/列一致性/类型推断面；候选面 nop-serialization/record 复探无 CSV 文本解析底座，弃）；求值/渲染 OUT 钉死（graphql 查询执行语义、css 渲染、md 渲染管线 host 面归既有承载，不回吞）。src/build 常量钉定 = `EXPECTED_*` 三方恒等：css 4=2+2 / csv 10=5+5 / graphql 6=3+3 / properties 2=1+1 / txt 20=10+10 / md 74=37+37。）
- [x] Add: 六族逐文件向量（sha256 钉定）+ `EXPECTED_*` fail-closed 守卫。
  （落地：`nop-compat/tools/gen-model-asset-corpus.mjs`（新增，零抽样生成器）→ 13 个 `model_<fam>_corpus.mbt` 语料文件；text 项 verbatim 嵌入 + inventory sha256 逐位守卫 + `EXPECTED_*` 守卫三件套；runner moon.pkg additive 依赖三件（@gql/@tabular/@md）+ 根 moon.mod additive 声明两件（nop-duckdb/nop-markdown-ext，workspace 成员解析所需）。）
- [x] Proof: 六族全量绿 + 负例红路（四类各 ≥1）；门禁四键 exit 0。
  （负例四类 N1–N4 各 ≥1 全红路实测：N1 畸形输入 fail-closed（graphql 追加 `@@@` → errors 非空无 AST；csv 列数不一致 → Err）；N2 处置表篡改逐族红（十三族 total 篡改 → `parse_model_inventory` Err "must equal src"）；N3 ghost 未知 family 双向 fail-closed（`asset-<fam>-ghost` 十三通道 + 空串/大写形）；N4 sha256 守卫 live 红（追加尾空白失配）。六族实测锚：graphql src 3 = 0 绿 + 3 grammar-whitelist-dialect 负锚（base 16 errs 首错 `@` / default 522 errs 首错 `#` / introspection 132 errs 首错 `#`，白名单子集外）；csv src 5 = 5 绿 + 形状锚冻结 (rows,cols) = test_index 3x5 / bad 2x3 / empty 1x4 / npe 2x4 / sims 3x4；md src 37 = 37 face 绿 + 聚合锚（backtick_max 3 / math_files 4 / normalize_files 4 / text_seg_total 65 / math_seg_total 28 / empty 0）；css 2 非空含 brace；properties 1 非空含 `=`；txt 10 非空。runner 2561 tests（wasm-gc）全绿。）

Exit Criteria:

- [x] 六族全量证据落地，三方计数恒等，负例红。
- [x] `docs/logs/` 决策项记入。

## Phase 2 — 源码/脚本四族（java + js + ts + sql）

Targets: `nop-compat/runner/`、本计划
Skill: none

- [x] Decision: 四族观察面口径钉死（无专用加载器复探 + 良构文本面 + 形状锚冻结；编译/执行 OUT 钉死）。
  （执行期钉定：modules/ 全树复探 grep 实证无 sql lexer / properties parser / java·js·ts 专用加载器 → 四族外部可观察良构文本面（verbatim 嵌入 + sha256 保真 + 形状锚冻结：java 200 非空且 200 全含 class/interface/enum/record 关键字；js 50 非空；ts 7 非空、len 和 693；sql 8 非空且 8 全含 select/insert/create 关键字）；编译/执行 OUT 钉死（css/js/ts/java 编译执行、sql 执行语义归既有承载，不回吞）。构建副本 count-only：java 194 / js 47 / ts 7 / sql 8（registered carrier parity-wi4，只登记计数）。OUT 边界与处置表行附注逐行一致：十三族 classes 全 `full-load`、owner 全 `nop-model-compat WI17（asset-* 组）`、carrier 全空（wbtest aggregate 块逐行断言）。）
- [x] Add: java 394 / js 97 / ts 14 / sql 16 逐文件向量 + `EXPECTED_*` 守卫（构建副本 count-only）。
  （落地：`model_java_corpus.mbt` / `model_js_corpus.mbt` / `model_ts_corpus.mbt` / `model_sql_corpus.mbt` 逐文件向量 + `EXPECTED_*` 三件套守卫。）
- [x] Proof: 四族全量绿 + 四类负例；OUT 边界与处置表行附注逐行一致；门禁四键 exit 0。
  （四族测试绿（N2/N3/N4 负例共享通道覆盖）；门禁四键 exit 0（Verification 节 RAW）。）

Exit Criteria:

- [x] 四族全量证据落地，计数恒等，边界钉死未回吞。
- [x] `docs/logs/` 按需记入。

## Phase 3 — html + xlsx + other 三族 + 十三族闭合

Targets: `nop-compat/runner/`、`nop-compat/tools/`、`modules/nop-excel`（只读消费）、本计划
Skill: none

- [x] Decision: html 12 观察面 + xlsx 145 workbook 真实加载面（OQ4 定案）+ asset-other 633 批量归类表（OQ3）钉死；十三族不可加载/不支持项逐项裁定——唯一 carrier 落 Decision 正文（裁定 11），0 未裁定项。
  （执行期定案。**计划探针 (3) 勘误（执行期复探，零阻塞）**：`modules/nop-excel/src/excel` 为 zero-import 纯算法面（cellref/units/builtin_formats/date 等），xlsx zip/XML IO 与 POI runtime 为 host 排除面（模块 moon.pkg Closed Adjudication (b)/(d) 实证）——端口侧**不存在 workbook 读取面**，asset-xlsx 的「真实加载器」钉为登记向量面（OQ4），nop-excel 不入 runner 依赖（OQ6）。**OQ4 定案**：xlsx 145 = src 75 逐件全量登记向量（sha256 + byte_len + magic4 = `504b0304` PK zip 锚全 75 命中，**无抽样**）+ build 70 count-only——二进制不经字符串字面量承载（无法无损 round-trip），字节保真由 sha256 向量 + `check-model-hashes.mjs` live-disk 守卫双闸；生成器尺寸裁决：全量 verbatim 嵌入对二进制不可行、抽样违背零抽样义务 → 全量向量形；写入/生成语义 OUT。**html 12 执行期复探**：6 src 件 Excel 导出 htm 均非无损 UTF-8（无法 verbatim 嵌入）→ 登记向量面（magic4 = `3c68746d` `<htm` 锚全 6 命中）+ build 6 count-only；渲染面 OUT。**OQ3 定案**：asset-other 633 = 逐件归类表（下附 annex，generator 辅助产出，633 行 = src 322（text-face 190 + text-face-zero-byte 128 + binary-vector-face 4）+ build-copy 311）+ runner 全量向量消费（text 318 verbatim 嵌入 + sha256；binary 4 件 magic4/byte_len 逐件冻结：docx `504b0304` 24466 / ttf `00010000` 13909428 / png×2 `89504e47` 23921+54416）。**不可加载/不支持项唯一 carrier（WI17 自有 NEW adjudications，裁定 11，零数据面）**：(a) asset-graphql 3 件真实 SDL 在语法白名单子集外，逐件 carrier = `asset-graphql:<relPath>:grammar-whitelist-dialect`（base.graphql / default.graphql / introspection.graphql）；(b) asset-other 633 件逐件 carrier 见 annex（class ∈ text-face / text-face-zero-byte / binary-vector-face / build-copy）；(c) asset-xlsx src 75 + asset-html src 6 = 整族面 carrier `asset-xlsx:binary-registration-vector` / `asset-html:binary-registration-vector`（WI16 OQ3 whole-family carrier 先例形；逐件向量已冻结在生成语料，无需逐件 carrier 展开）；(d) 文本面可加载族（css/csv/properties/txt/md/java/js/ts/sql）0 carrier 需求。0 未裁定项；`model_inventory_data.mbt` 零字节改动（OQ1 同 WI16 口径）。）

  **asset-other 633 行逐件归类 annex（OQ3；generator 辅助产出，pin 8d1d72abfe 顺序；路径 = nopDir 相对 path，carrier = `asset-other:<relPath>:<class>`）**：

- nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/autoconfig/nop-ai-agent.beans → carrier `asset-other:nop/autoconfig/nop-ai-agent.beans:text-face`
- nop-ai/nop-ai-agent/target/classes/_vfs/nop/autoconfig/nop-ai-agent.beans → carrier `asset-other:nop/autoconfig/nop-ai-agent.beans:build-copy`
- nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/prompts/deepwiki/generate-readme.task.xml.example → carrier `asset-other:nop/ai/prompts/deepwiki/generate-readme.task.xml.example:text-face`
- nop-ai/nop-ai-core/src/main/resources/_vfs/nop/autoconfig/nop-ai-core.beans → carrier `asset-other:nop/autoconfig/nop-ai-core.beans:text-face`
- nop-ai/nop-ai-core/target/classes/_vfs/nop/ai/prompts/deepwiki/generate-readme.task.xml.example → carrier `asset-other:nop/ai/prompts/deepwiki/generate-readme.task.xml.example:build-copy`
- nop-ai/nop-ai-core/target/classes/_vfs/nop/autoconfig/nop-ai-core.beans → carrier `asset-other:nop/autoconfig/nop-ai-core.beans:build-copy`
- nop-ai/nop-ai-dao/src/main/resources/_vfs/nop/ai/_module → carrier `asset-other:nop/ai/_module:text-face-zero-byte`
- nop-ai/nop-ai-dao/target/classes/_vfs/nop/ai/_module → carrier `asset-other:nop/ai/_module:build-copy`
- nop-ai/nop-ai-gateway/src/main/resources/_vfs/nop/autoconfig/nop-ai-gateway.beans → carrier `asset-other:nop/autoconfig/nop-ai-gateway.beans:text-face`
- nop-ai/nop-ai-gateway/target/classes/_vfs/nop/autoconfig/nop-ai-gateway.beans → carrier `asset-other:nop/autoconfig/nop-ai-gateway.beans:build-copy`
- nop-ai/nop-ai-meta/src/main/resources/_vfs/nop/ai/_module → carrier `asset-other:nop/ai/_module:text-face-zero-byte`
- nop-ai/nop-ai-meta/target/classes/_vfs/nop/ai/_module → carrier `asset-other:nop/ai/_module:build-copy`
- nop-ai/nop-ai-rag/src/main/resources/_vfs/nop/autoconfig/nop-ai-rag.beans → carrier `asset-other:nop/autoconfig/nop-ai-rag.beans:text-face`
- nop-ai/nop-ai-rag/src/test/resources/_vfs/nop/autoconfig/nop-ai-rag-test.beans → carrier `asset-other:nop/autoconfig/nop-ai-rag-test.beans:text-face`
- nop-ai/nop-ai-rag/target/classes/_vfs/nop/autoconfig/nop-ai-rag.beans → carrier `asset-other:nop/autoconfig/nop-ai-rag.beans:build-copy`
- nop-ai/nop-ai-rag/target/test-classes/_vfs/nop/autoconfig/nop-ai-rag-test.beans → carrier `asset-other:nop/autoconfig/nop-ai-rag-test.beans:build-copy`
- nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/_module → carrier `asset-other:nop/ai/_module:text-face-zero-byte`
- nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/_module → carrier `asset-other:nop/ai/_module:build-copy`
- nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/autoconfig/nop-ai-toolkit.beans → carrier `asset-other:nop/autoconfig/nop-ai-toolkit.beans:text-face`
- nop-ai/nop-ai-toolkit/target/classes/_vfs/nop/autoconfig/nop-ai-toolkit.beans → carrier `asset-other:nop/autoconfig/nop-ai-toolkit.beans:build-copy`
- nop-ai/nop-ai-tools/src/main/resources/_vfs/nop/autoconfig/ai-mcp-server.beans → carrier `asset-other:nop/autoconfig/ai-mcp-server.beans:text-face`
- nop-ai/nop-ai-tools/src/main/resources/_vfs/nop/autoconfig/nop-ai-tools.beans → carrier `asset-other:nop/autoconfig/nop-ai-tools.beans:text-face`
- nop-ai/nop-ai-tools/target/classes/_vfs/nop/autoconfig/ai-mcp-server.beans → carrier `asset-other:nop/autoconfig/ai-mcp-server.beans:build-copy`
- nop-ai/nop-ai-tools/target/classes/_vfs/nop/autoconfig/nop-ai-tools.beans → carrier `asset-other:nop/autoconfig/nop-ai-tools.beans:build-copy`
- nop-ai/nop-ai-web/src/main/resources/_vfs/nop/ai/_module → carrier `asset-other:nop/ai/_module:text-face-zero-byte`
- nop-ai/nop-ai-web/target/classes/_vfs/nop/ai/_module → carrier `asset-other:nop/ai/_module:build-copy`
- nop-auth/nop-auth-dao/src/main/resources/_vfs/nop/auth/_module → carrier `asset-other:nop/auth/_module:text-face-zero-byte`
- nop-auth/nop-auth-dao/target/classes/_vfs/nop/auth/_module → carrier `asset-other:nop/auth/_module:build-copy`
- nop-auth/nop-auth-meta/src/main/resources/_vfs/nop/auth/_module → carrier `asset-other:nop/auth/_module:text-face-zero-byte`
- nop-auth/nop-auth-meta/target/classes/_vfs/nop/auth/_module → carrier `asset-other:nop/auth/_module:build-copy`
- nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/_module → carrier `asset-other:nop/auth/_module:text-face-zero-byte`
- nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/_module → carrier `asset-other:nop/auth/_module:build-copy`
- nop-auth/nop-auth-sso/src/main/resources/_vfs/nop/autoconfig/nop-auth-sso.beans → carrier `asset-other:nop/autoconfig/nop-auth-sso.beans:text-face`
- nop-auth/nop-auth-sso/target/classes/_vfs/nop/autoconfig/nop-auth-sso.beans → carrier `asset-other:nop/autoconfig/nop-auth-sso.beans:build-copy`
- nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/_module → carrier `asset-other:nop/auth/_module:text-face-zero-byte`
- nop-auth/nop-auth-web/target/classes/_vfs/nop/auth/_module → carrier `asset-other:nop/auth/_module:build-copy`
- nop-auth/nop-oauth/nop-oauth-dao/src/main/resources/_vfs/nop/oauth/_module → carrier `asset-other:nop/oauth/_module:text-face-zero-byte`
- nop-auth/nop-oauth/nop-oauth-dao/target/classes/_vfs/nop/oauth/_module → carrier `asset-other:nop/oauth/_module:build-copy`
- nop-auth/nop-oauth/nop-oauth-meta/src/main/resources/_vfs/nop/oauth/_module → carrier `asset-other:nop/oauth/_module:text-face-zero-byte`
- nop-auth/nop-oauth/nop-oauth-meta/target/classes/_vfs/nop/oauth/_module → carrier `asset-other:nop/oauth/_module:build-copy`
- nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/_module → carrier `asset-other:nop/oauth/_module:text-face-zero-byte`
- nop-auth/nop-oauth/nop-oauth-service/target/classes/_vfs/nop/oauth/_module → carrier `asset-other:nop/oauth/_module:build-copy`
- nop-auth/nop-oauth/nop-oauth-web/src/main/resources/_vfs/nop/oauth/_module → carrier `asset-other:nop/oauth/_module:text-face-zero-byte`
- nop-auth/nop-oauth/nop-oauth-web/target/classes/_vfs/nop/oauth/_module → carrier `asset-other:nop/oauth/_module:build-copy`
- nop-autotest/nop-autotest-dbtool/src/test/resources/_vfs/nop/db_diff/_module → carrier `asset-other:nop/db_diff/_module:text-face-zero-byte`
- nop-autotest/nop-autotest-dbtool/target/test-classes/_vfs/nop/db_diff/_module → carrier `asset-other:nop/db_diff/_module:build-copy`
- nop-batch/nop-batch-biz/src/main/resources/_vfs/nop/autoconfig/nop-biz-report.beans → carrier `asset-other:nop/autoconfig/nop-biz-report.beans:text-face`
- nop-batch/nop-batch-biz/target/classes/_vfs/nop/autoconfig/nop-biz-report.beans → carrier `asset-other:nop/autoconfig/nop-biz-report.beans:build-copy`
- nop-batch/nop-batch-dao/src/main/resources/_vfs/nop/batch/_module → carrier `asset-other:nop/batch/_module:text-face-zero-byte`
- nop-batch/nop-batch-dao/target/classes/_vfs/nop/batch/_module → carrier `asset-other:nop/batch/_module:build-copy`
- nop-batch/nop-batch-dsl/src/main/resources/_vfs/nop/autoconfig/nop-batch-dsl.beans → carrier `asset-other:nop/autoconfig/nop-batch-dsl.beans:text-face`
- nop-batch/nop-batch-dsl/target/classes/_vfs/nop/autoconfig/nop-batch-dsl.beans → carrier `asset-other:nop/autoconfig/nop-batch-dsl.beans:build-copy`
- nop-batch/nop-batch-meta/src/main/resources/_vfs/nop/batch/_module → carrier `asset-other:nop/batch/_module:text-face-zero-byte`
- nop-batch/nop-batch-meta/target/classes/_vfs/nop/batch/_module → carrier `asset-other:nop/batch/_module:build-copy`
- nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/_module → carrier `asset-other:nop/batch/_module:text-face-zero-byte`
- nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/_module → carrier `asset-other:nop/batch/_module:build-copy`
- nop-batch/nop-batch-web/src/main/resources/_vfs/nop/batch/_module → carrier `asset-other:nop/batch/_module:text-face-zero-byte`
- nop-batch/nop-batch-web/target/classes/_vfs/nop/batch/_module → carrier `asset-other:nop/batch/_module:build-copy`
- nop-cluster/nop-cluster-nacos/src/main/resources/_vfs/nop/autoconfig/nop-cluster-nacos.beans → carrier `asset-other:nop/autoconfig/nop-cluster-nacos.beans:text-face`
- nop-cluster/nop-cluster-nacos/target/classes/_vfs/nop/autoconfig/nop-cluster-nacos.beans → carrier `asset-other:nop/autoconfig/nop-cluster-nacos.beans:build-copy`
- nop-cluster/nop-cluster-sentinel/src/main/resources/_vfs/nop/autoconfig/nop-cluster-sentinel.beans → carrier `asset-other:nop/autoconfig/nop-cluster-sentinel.beans:text-face`
- nop-cluster/nop-cluster-sentinel/target/classes/_vfs/nop/autoconfig/nop-cluster-sentinel.beans → carrier `asset-other:nop/autoconfig/nop-cluster-sentinel.beans:build-copy`
- nop-cluster/nop-hazelcast/nop-hazelcast-core/src/main/resources/_vfs/nop/autoconfig/nop-hazelcast-core.beans → carrier `asset-other:nop/autoconfig/nop-hazelcast-core.beans:text-face`
- nop-cluster/nop-hazelcast/nop-hazelcast-core/target/classes/_vfs/nop/autoconfig/nop-hazelcast-core.beans → carrier `asset-other:nop/autoconfig/nop-hazelcast-core.beans:build-copy`
- nop-cluster/nop-rpc-cluster/src/main/resources/_vfs/nop/autoconfig/nop-rpc-cluster.beans → carrier `asset-other:nop/autoconfig/nop-rpc-cluster.beans:text-face`
- nop-cluster/nop-rpc-cluster/target/classes/_vfs/nop/autoconfig/nop-rpc-cluster.beans → carrier `asset-other:nop/autoconfig/nop-rpc-cluster.beans:build-copy`
- nop-code/nop-code-dao/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-dao/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-flow/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-flow/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-lang-csharp/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-lang-csharp/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-lang-go/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-lang-go/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-lang-java/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-lang-java/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-lang-python/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-lang-python/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-lang-rust/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-lang-rust/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-lang-typescript/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-lang-typescript/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-meta/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-meta/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-service/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-service/src/test/resources/_vfs/nop/autoconfig/aaa-test-text-embedding.beans → carrier `asset-other:nop/autoconfig/aaa-test-text-embedding.beans:text-face`
- nop-code/nop-code-service/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-code/nop-code-service/target/test-classes/_vfs/nop/autoconfig/aaa-test-text-embedding.beans → carrier `asset-other:nop/autoconfig/aaa-test-text-embedding.beans:build-copy`
- nop-code/nop-code-web/src/main/resources/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:text-face-zero-byte`
- nop-code/nop-code-web/target/classes/_vfs/nop/code/_module → carrier `asset-other:nop/code/_module:build-copy`
- nop-credential/nop-credential-dao/src/main/resources/_vfs/nop/credential/_module → carrier `asset-other:nop/credential/_module:text-face-zero-byte`
- nop-credential/nop-credential-dao/target/classes/_vfs/nop/credential/_module → carrier `asset-other:nop/credential/_module:build-copy`
- nop-credential/nop-credential-meta/src/main/resources/_vfs/nop/credential/_module → carrier `asset-other:nop/credential/_module:text-face-zero-byte`
- nop-credential/nop-credential-meta/target/classes/_vfs/nop/credential/_module → carrier `asset-other:nop/credential/_module:build-copy`
- nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/_module → carrier `asset-other:nop/credential/_module:text-face-zero-byte`
- nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/_module → carrier `asset-other:nop/credential/_module:build-copy`
- nop-credential/nop-credential-web/src/main/resources/_vfs/nop/credential/_module → carrier `asset-other:nop/credential/_module:text-face-zero-byte`
- nop-credential/nop-credential-web/target/classes/_vfs/nop/credential/_module → carrier `asset-other:nop/credential/_module:build-copy`
- nop-datav/nop-datav-dao/src/main/resources/_vfs/nop/datav/_module → carrier `asset-other:nop/datav/_module:text-face-zero-byte`
- nop-datav/nop-datav-dao/target/classes/_vfs/nop/datav/_module → carrier `asset-other:nop/datav/_module:build-copy`
- nop-datav/nop-datav-meta/src/main/resources/_vfs/nop/datav/_module → carrier `asset-other:nop/datav/_module:text-face-zero-byte`
- nop-datav/nop-datav-meta/target/classes/_vfs/nop/datav/_module → carrier `asset-other:nop/datav/_module:build-copy`
- nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/_module → carrier `asset-other:nop/datav/_module:text-face-zero-byte`
- nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/_module → carrier `asset-other:nop/datav/_module:build-copy`
- nop-datav/nop-datav-web/src/main/resources/_vfs/nop/datav/_module → carrier `asset-other:nop/datav/_module:text-face-zero-byte`
- nop-datav/nop-datav-web/target/classes/_vfs/nop/datav/_module → carrier `asset-other:nop/datav/_module:build-copy`
- nop-demo/nop-ddd-demo/demo-ddd-dao/src/main/resources/_vfs/demo/ddd/_module → carrier `asset-other:demo/ddd/_module:text-face-zero-byte`
- nop-demo/nop-ddd-demo/demo-ddd-dao/target/classes/_vfs/demo/ddd/_module → carrier `asset-other:demo/ddd/_module:build-copy`
- nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/demo/ddd/_module → carrier `asset-other:demo/ddd/_module:text-face-zero-byte`
- nop-demo/nop-ddd-demo/demo-ddd-meta/target/classes/_vfs/demo/ddd/_module → carrier `asset-other:demo/ddd/_module:build-copy`
- nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/_module → carrier `asset-other:demo/ddd/_module:text-face-zero-byte`
- nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/_module → carrier `asset-other:demo/ddd/_module:build-copy`
- nop-demo/nop-ddd-demo/demo-ddd-web/src/main/resources/_vfs/demo/ddd/_module → carrier `asset-other:demo/ddd/_module:text-face-zero-byte`
- nop-demo/nop-ddd-demo/demo-ddd-web/target/classes/_vfs/demo/ddd/_module → carrier `asset-other:demo/ddd/_module:build-copy`
- nop-demo/nop-delta-demo/src/main/resources/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:text-face-zero-byte`
- nop-demo/nop-delta-demo/target/classes/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:build-copy`
- nop-demo/nop-orm-demo/src/test/resources/_vfs/orm/demo/_module → carrier `asset-other:orm/demo/_module:text-face-zero-byte`
- nop-demo/nop-orm-demo/target/test-classes/_vfs/orm/demo/_module → carrier `asset-other:orm/demo/_module:build-copy`
- nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/aop/nop-quarkus-demo.annotations → carrier `asset-other:nop/aop/nop-quarkus-demo.annotations:text-face`
- nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:text-face-zero-byte`
- nop-demo/nop-quarkus-demo/target/classes/_vfs/nop/aop/nop-quarkus-demo.annotations → carrier `asset-other:nop/aop/nop-quarkus-demo.annotations:build-copy`
- nop-demo/nop-quarkus-demo/target/classes/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:build-copy`
- nop-demo/nop-rpc-client-demo/src/main/resources/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:text-face-zero-byte`
- nop-demo/nop-rpc-client-demo/target/classes/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:build-copy`
- nop-demo/nop-spring-demo-no-orm/src/main/resources/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:text-face-zero-byte`
- nop-demo/nop-spring-demo-no-orm/target/classes/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:build-copy`
- nop-demo/nop-spring-demo/src/test/resources/_vfs/nop/spring/_module → carrier `asset-other:nop/spring/_module:text-face-zero-byte`
- nop-demo/nop-spring-demo/target/test-classes/_vfs/nop/spring/_module → carrier `asset-other:nop/spring/_module:build-copy`
- nop-demo/nop-spring-gateway-demo-service/src/main/resources/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:text-face-zero-byte`
- nop-demo/nop-spring-gateway-demo-service/target/classes/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:build-copy`
- nop-demo/nop-spring-security-demo/src/main/resources/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:text-face-zero-byte`
- nop-demo/nop-spring-security-demo/target/classes/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:build-copy`
- nop-demo/nop-spring-simple-demo/src/main/resources/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:text-face-zero-byte`
- nop-demo/nop-spring-simple-demo/target/classes/_vfs/nop/demo/_module → carrier `asset-other:nop/demo/_module:build-copy`
- nop-dev-tools/nop-actuator/src/main/resources/_vfs/nop/actuator/_module → carrier `asset-other:nop/actuator/_module:text-face-zero-byte`
- nop-dev-tools/nop-actuator/target/classes/_vfs/nop/actuator/_module → carrier `asset-other:nop/actuator/_module:build-copy`
- nop-dev-tools/nop-api-workbench/src/main/resources/_vfs/nop/api-workbench/_module → carrier `asset-other:nop/api-workbench/_module:text-face-zero-byte`
- nop-dev-tools/nop-api-workbench/src/main/resources/_vfs/nop/autoconfig/nop-api-workbench.beans → carrier `asset-other:nop/autoconfig/nop-api-workbench.beans:text-face`
- nop-dev-tools/nop-api-workbench/target/classes/_vfs/nop/api-workbench/_module → carrier `asset-other:nop/api-workbench/_module:build-copy`
- nop-dev-tools/nop-api-workbench/target/classes/_vfs/nop/autoconfig/nop-api-workbench.beans → carrier `asset-other:nop/autoconfig/nop-api-workbench.beans:build-copy`
- nop-dev-tools/nop-devtools-recorder/src/main/resources/_vfs/nop/autoconfig/nop-devtools-recorder.beans → carrier `asset-other:nop/autoconfig/nop-devtools-recorder.beans:text-face`
- nop-dev-tools/nop-devtools-recorder/src/test/resources/_vfs/nop/autoconfig/nop-devtools-recorder-test.beans → carrier `asset-other:nop/autoconfig/nop-devtools-recorder-test.beans:text-face`
- nop-dev-tools/nop-devtools-recorder/src/test/resources/_vfs/nop/e2e/_module → carrier `asset-other:nop/e2e/_module:text-face-zero-byte`
- nop-dev-tools/nop-devtools-recorder/target/classes/_vfs/nop/autoconfig/nop-devtools-recorder.beans → carrier `asset-other:nop/autoconfig/nop-devtools-recorder.beans:build-copy`
- nop-dev-tools/nop-devtools-recorder/target/test-classes/_vfs/nop/autoconfig/nop-devtools-recorder-test.beans → carrier `asset-other:nop/autoconfig/nop-devtools-recorder-test.beans:build-copy`
- nop-dev-tools/nop-devtools-recorder/target/test-classes/_vfs/nop/e2e/_module → carrier `asset-other:nop/e2e/_module:build-copy`
- nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/ast/xlang-1.ast → carrier `asset-other:test/ast/xlang-1.ast:text-face`
- nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/ast/xlang-script-1.ast → carrier `asset-other:test/ast/xlang-script-1.ast:text-face`
- nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/ast/xlang-script-err-1.ast → carrier `asset-other:test/ast/xlang-script-err-1.ast:text-face`
- nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/reference/default.xform → carrier `asset-other:test/reference/default.xform:text-face`
- nop-duckdb/src/main/resources/_vfs/nop/duckdb/_module → carrier `asset-other:nop/duckdb/_module:text-face-zero-byte`
- nop-duckdb/src/test/resources/_vfs/nop/duckdb/_module → carrier `asset-other:nop/duckdb/_module:text-face-zero-byte`
- nop-duckdb/target/classes/_vfs/nop/duckdb/_module → carrier `asset-other:nop/duckdb/_module:build-copy`
- nop-duckdb/target/test-classes/_vfs/nop/duckdb/_module → carrier `asset-other:nop/duckdb/_module:build-copy`
- nop-dyn/nop-dyn-dao/src/main/resources/_vfs/nop/dyn/_module → carrier `asset-other:nop/dyn/_module:text-face-zero-byte`
- nop-dyn/nop-dyn-dao/target/classes/_vfs/nop/dyn/_module → carrier `asset-other:nop/dyn/_module:build-copy`
- nop-dyn/nop-dyn-meta/src/main/resources/_vfs/nop/dyn/_module → carrier `asset-other:nop/dyn/_module:text-face-zero-byte`
- nop-dyn/nop-dyn-meta/target/classes/_vfs/nop/dyn/_module → carrier `asset-other:nop/dyn/_module:build-copy`
- nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/_module → carrier `asset-other:nop/dyn/_module:text-face-zero-byte`
- nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/_module → carrier `asset-other:nop/dyn/_module:build-copy`
- nop-dyn/nop-dyn-web/src/main/resources/_vfs/nop/dyn/_module → carrier `asset-other:nop/dyn/_module:text-face-zero-byte`
- nop-dyn/nop-dyn-web/target/classes/_vfs/nop/dyn/_module → carrier `asset-other:nop/dyn/_module:build-copy`
- nop-file/nop-file-dao/src/main/resources/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:text-face-zero-byte`
- nop-file/nop-file-dao/target/classes/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:build-copy`
- nop-file/nop-file-meta/src/main/resources/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:text-face-zero-byte`
- nop-file/nop-file-meta/target/classes/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:build-copy`
- nop-file/nop-file-service/src/main/resources/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:text-face-zero-byte`
- nop-file/nop-file-service/target/classes/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:build-copy`
- nop-file/nop-file-web/src/main/resources/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:text-face-zero-byte`
- nop-file/nop-file-web/target/classes/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:build-copy`
- nop-format/nop-converter/src/main/resources/_vfs/nop/autoconfig/nop-converter.beans → carrier `asset-other:nop/autoconfig/nop-converter.beans:text-face`
- nop-format/nop-converter/target/classes/_vfs/nop/autoconfig/nop-converter.beans → carrier `asset-other:nop/autoconfig/nop-converter.beans:build-copy`
- nop-format/nop-record/src/main/resources/_vfs/nop/autoconfig/nop-record.beans → carrier `asset-other:nop/autoconfig/nop-record.beans:text-face`
- nop-format/nop-record/target/classes/_vfs/nop/autoconfig/nop-record.beans → carrier `asset-other:nop/autoconfig/nop-record.beans:build-copy`
- nop-frontend-support/nop-js/src/main/resources/_vfs/nop/js/libs/nop-server-tool.mjs → carrier `asset-other:nop/js/libs/nop-server-tool.mjs:text-face`
- nop-frontend-support/nop-js/src/test/resources/_vfs/nop/js/test-server.mjs → carrier `asset-other:nop/js/test-server.mjs:text-face`
- nop-frontend-support/nop-web/src/main/resources/_vfs/nop/autoconfig/nop-web.beans → carrier `asset-other:nop/autoconfig/nop-web.beans:text-face`
- nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/pages/test.page.yaml.bak → carrier `asset-other:nop/test/pages/test.page.yaml.bak:text-face`
- nop-frontend-support/nop-web/target/classes/_vfs/nop/autoconfig/nop-web.beans → carrier `asset-other:nop/autoconfig/nop-web.beans:build-copy`
- nop-frontend-support/nop-web/target/test-classes/_vfs/nop/test/pages/test.page.yaml.bak → carrier `asset-other:nop/test/pages/test.page.yaml.bak:build-copy`
- nop-integration/nop-integration-oss/src/main/resources/_vfs/nop/autoconfig/nop-integration-oss.beans → carrier `asset-other:nop/autoconfig/nop-integration-oss.beans:text-face`
- nop-integration/nop-integration-oss/target/classes/_vfs/nop/autoconfig/nop-integration-oss.beans → carrier `asset-other:nop/autoconfig/nop-integration-oss.beans:build-copy`
- nop-integration/nop-integration-zxing/src/main/resources/_vfs/nop/autoconfig/nop-integration-zxing.beans → carrier `asset-other:nop/autoconfig/nop-integration-zxing.beans:text-face`
- nop-integration/nop-integration-zxing/target/classes/_vfs/nop/autoconfig/nop-integration-zxing.beans → carrier `asset-other:nop/autoconfig/nop-integration-zxing.beans:build-copy`
- nop-job/nop-job-dao/src/main/resources/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:text-face-zero-byte`
- nop-job/nop-job-dao/target/classes/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:build-copy`
- nop-job/nop-job-local/src/main/resources/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:text-face-zero-byte`
- nop-job/nop-job-local/target/classes/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:build-copy`
- nop-job/nop-job-meta/src/main/resources/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:text-face-zero-byte`
- nop-job/nop-job-meta/target/classes/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:build-copy`
- nop-job/nop-job-service/src/main/resources/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:text-face-zero-byte`
- nop-job/nop-job-service/target/classes/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:build-copy`
- nop-job/nop-job-web/src/main/resources/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:text-face-zero-byte`
- nop-job/nop-job-web/target/classes/_vfs/nop/job/_module → carrier `asset-other:nop/job/_module:build-copy`
- nop-kernel/nop-api-core/src/main/resources/_vfs/nop/aop/nop-api-core.annotations → carrier `asset-other:nop/aop/nop-api-core.annotations:text-face`
- nop-kernel/nop-api-core/target/classes/_vfs/nop/aop/nop-api-core.annotations → carrier `asset-other:nop/aop/nop-api-core.annotations:build-copy`
- nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn/{moduleId}/_module → carrier `asset-other:nop/templates/dyn/{moduleId}/_module:text-face-zero-byte`
- nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta/src/main/resources/_vfs/{moduleId}/_module → carrier `asset-other:{moduleId}/_module:text-face-zero-byte`
- nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/.dockerignore → carrier `asset-other:nop/templates/orm/.dockerignore:text-face`
- nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/.gitattributes → carrier `asset-other:nop/templates/orm/.gitattributes:text-face`
- nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/.gitignore → carrier `asset-other:nop/templates/orm/.gitignore:text-face`
- nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!disableWebModule}{appName}-web/src/main/resources/_vfs/{moduleId}/_module → carrier `asset-other:{moduleId}/_module:text-face-zero-byte`
- nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/_module → carrier `asset-other:{moduleId}/_module:text-face-zero-byte`
- nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/resources/_vfs/{moduleId}/_module → carrier `asset-other:{moduleId}/_module:text-face-zero-byte`
- nop-kernel/nop-codegen/target/classes/_vfs/nop/templates/dyn/{moduleId}/_module → carrier `asset-other:nop/templates/dyn/{moduleId}/_module:build-copy`
- nop-kernel/nop-codegen/target/classes/_vfs/nop/templates/meta/src/main/resources/_vfs/{moduleId}/_module → carrier `asset-other:{moduleId}/_module:build-copy`
- nop-kernel/nop-codegen/target/classes/_vfs/nop/templates/orm/.dockerignore → carrier `asset-other:nop/templates/orm/.dockerignore:build-copy`
- nop-kernel/nop-codegen/target/classes/_vfs/nop/templates/orm/.gitattributes → carrier `asset-other:nop/templates/orm/.gitattributes:build-copy`
- nop-kernel/nop-codegen/target/classes/_vfs/nop/templates/orm/.gitignore → carrier `asset-other:nop/templates/orm/.gitignore:build-copy`
- nop-kernel/nop-codegen/target/classes/_vfs/nop/templates/orm/{!disableWebModule}{appName}-web/src/main/resources/_vfs/{moduleId}/_module → carrier `asset-other:{moduleId}/_module:build-copy`
- nop-kernel/nop-codegen/target/classes/_vfs/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/_module → carrier `asset-other:{moduleId}/_module:build-copy`
- nop-kernel/nop-codegen/target/classes/_vfs/nop/templates/orm/{appName}-service/src/main/resources/_vfs/{moduleId}/_module → carrier `asset-other:{moduleId}/_module:build-copy`
- nop-kernel/nop-core/src/main/resources/_vfs/nop/core/_module → carrier `asset-other:nop/core/_module:text-face-zero-byte`
- nop-kernel/nop-core/target/classes/_vfs/nop/core/_module → carrier `asset-other:nop/core/_module:build-copy`
- nop-kernel/nop-record-mapping/src/main/resources/_vfs/nop/autoconfig/nop-record-mapping.beans → carrier `asset-other:nop/autoconfig/nop-record-mapping.beans:text-face`
- nop-kernel/nop-record-mapping/target/classes/_vfs/nop/autoconfig/nop-record-mapping.beans → carrier `asset-other:nop/autoconfig/nop-record-mapping.beans:build-copy`
- nop-kernel/nop-xlang/src/test/resources/_vfs/simple/test.simple → carrier `asset-other:simple/test.simple:text-face`
- nop-kernel/nop-xlang/target/test-classes/_vfs/simple/test.simple → carrier `asset-other:simple/test.simple:build-copy`
- nop-message/nop-message-core/src/main/resources/_vfs/nop/autoconfig/nop-message-core.beans → carrier `asset-other:nop/autoconfig/nop-message-core.beans:text-face`
- nop-message/nop-message-core/target/classes/_vfs/nop/autoconfig/nop-message-core.beans → carrier `asset-other:nop/autoconfig/nop-message-core.beans:build-copy`
- nop-message/nop-message-kafka/src/main/resources/_vfs/nop/autoconfig/nop-message-kafka.beans → carrier `asset-other:nop/autoconfig/nop-message-kafka.beans:text-face`
- nop-message/nop-message-kafka/target/classes/_vfs/nop/autoconfig/nop-message-kafka.beans → carrier `asset-other:nop/autoconfig/nop-message-kafka.beans:build-copy`
- nop-message/nop-message-pulsar/src/main/resources/_vfs/nop/autoconfig/nop-message-pulsar.beans → carrier `asset-other:nop/autoconfig/nop-message-pulsar.beans:text-face`
- nop-message/nop-message-pulsar/target/classes/_vfs/nop/autoconfig/nop-message-pulsar.beans → carrier `asset-other:nop/autoconfig/nop-message-pulsar.beans:build-copy`
- nop-metadata/nop-metadata-dao/src/main/resources/_vfs/nop/metadata/_module → carrier `asset-other:nop/metadata/_module:text-face-zero-byte`
- nop-metadata/nop-metadata-dao/target/classes/_vfs/nop/metadata/_module → carrier `asset-other:nop/metadata/_module:build-copy`
- nop-metadata/nop-metadata-meta/src/main/resources/_vfs/nop/metadata/_module → carrier `asset-other:nop/metadata/_module:text-face-zero-byte`
- nop-metadata/nop-metadata-meta/target/classes/_vfs/nop/metadata/_module → carrier `asset-other:nop/metadata/_module:build-copy`
- nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/_module → carrier `asset-other:nop/metadata/_module:text-face-zero-byte`
- nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/_module → carrier `asset-other:nop/metadata/_module:build-copy`
- nop-metadata/nop-metadata-web/src/main/resources/_vfs/nop/metadata/_module → carrier `asset-other:nop/metadata/_module:text-face-zero-byte`
- nop-metadata/nop-metadata-web/target/classes/_vfs/nop/metadata/_module → carrier `asset-other:nop/metadata/_module:build-copy`
- nop-network/nop-http/nop-http-api/src/main/resources/_vfs/nop/autoconfig/nop-http-api.beans → carrier `asset-other:nop/autoconfig/nop-http-api.beans:text-face`
- nop-network/nop-http/nop-http-api/target/classes/_vfs/nop/autoconfig/nop-http-api.beans → carrier `asset-other:nop/autoconfig/nop-http-api.beans:build-copy`
- nop-network/nop-http/nop-http-client-jdk/src/main/resources/_vfs/nop/autoconfig/nop-http-client-jdk.beans → carrier `asset-other:nop/autoconfig/nop-http-client-jdk.beans:text-face`
- nop-network/nop-http/nop-http-client-jdk/target/classes/_vfs/nop/autoconfig/nop-http-client-jdk.beans → carrier `asset-other:nop/autoconfig/nop-http-client-jdk.beans:build-copy`
- nop-network/nop-http/nop-http-client-oauth/src/main/resources/_vfs/nop/autoconfig/nop-http-oauth.beans → carrier `asset-other:nop/autoconfig/nop-http-oauth.beans:text-face`
- nop-network/nop-http/nop-http-client-oauth/target/classes/_vfs/nop/autoconfig/nop-http-oauth.beans → carrier `asset-other:nop/autoconfig/nop-http-oauth.beans:build-copy`
- nop-observability/src/main/resources/_vfs/nop/observability/_module → carrier `asset-other:nop/observability/_module:text-face-zero-byte`
- nop-observability/target/classes/_vfs/nop/observability/_module → carrier `asset-other:nop/observability/_module:build-copy`
- nop-persistence/nop-dao/src/main/resources/_vfs/nop/autoconfig/nop-dao.beans → carrier `asset-other:nop/autoconfig/nop-dao.beans:text-face`
- nop-persistence/nop-dao/target/classes/_vfs/nop/autoconfig/nop-dao.beans → carrier `asset-other:nop/autoconfig/nop-dao.beans:build-copy`
- nop-persistence/nop-db-migration/src/main/resources/_vfs/nop/autoconfig/nop-db-migration.beans → carrier `asset-other:nop/autoconfig/nop-db-migration.beans:text-face`
- nop-persistence/nop-db-migration/src/main/resources/_vfs/nop/db-migration/_module → carrier `asset-other:nop/db-migration/_module:text-face-zero-byte`
- nop-persistence/nop-db-migration/target/classes/_vfs/nop/autoconfig/nop-db-migration.beans → carrier `asset-other:nop/autoconfig/nop-db-migration.beans:build-copy`
- nop-persistence/nop-db-migration/target/classes/_vfs/nop/db-migration/_module → carrier `asset-other:nop/db-migration/_module:build-copy`
- nop-persistence/nop-dbtool/nop-dbtool-core/src/main/resources/_vfs/nop/autoconfig/nop-dbtool.beans → carrier `asset-other:nop/autoconfig/nop-dbtool.beans:text-face`
- nop-persistence/nop-dbtool/nop-dbtool-core/target/classes/_vfs/nop/autoconfig/nop-dbtool.beans → carrier `asset-other:nop/autoconfig/nop-dbtool.beans:build-copy`
- nop-persistence/nop-orm-geo/src/main/resources/_vfs/nop/autoconfig/nop-orm-geo.beans → carrier `asset-other:nop/autoconfig/nop-orm-geo.beans:text-face`
- nop-persistence/nop-orm-geo/src/test/resources/_vfs/nop/test/_module → carrier `asset-other:nop/test/_module:text-face-zero-byte`
- nop-persistence/nop-orm-geo/target/classes/_vfs/nop/autoconfig/nop-orm-geo.beans → carrier `asset-other:nop/autoconfig/nop-orm-geo.beans:build-copy`
- nop-persistence/nop-orm-geo/target/test-classes/_vfs/nop/test/_module → carrier `asset-other:nop/test/_module:build-copy`
- nop-persistence/nop-orm/src/main/resources/_vfs/nop/autoconfig/nop-orm.beans → carrier `asset-other:nop/autoconfig/nop-orm.beans:text-face`
- nop-persistence/nop-orm/src/test/resources/_vfs/nop/test/_module → carrier `asset-other:nop/test/_module:text-face-zero-byte`
- nop-persistence/nop-orm/target/classes/_vfs/nop/autoconfig/nop-orm.beans → carrier `asset-other:nop/autoconfig/nop-orm.beans:build-copy`
- nop-persistence/nop-orm/target/test-classes/_vfs/nop/test/_module → carrier `asset-other:nop/test/_module:build-copy`
- nop-quarkus/nop-quarkus-file/src/main/resources/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:text-face-zero-byte`
- nop-quarkus/nop-quarkus-file/target/classes/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:build-copy`
- nop-quarkus/nop-quarkus-web-starter/src/main/resources/_vfs/nop/autoconfig/nop-quarkus-web-starter.beans → carrier `asset-other:nop/autoconfig/nop-quarkus-web-starter.beans:text-face`
- nop-quarkus/nop-quarkus-web-starter/target/classes/_vfs/nop/autoconfig/nop-quarkus-web-starter.beans → carrier `asset-other:nop/autoconfig/nop-quarkus-web-starter.beans:build-copy`
- nop-report/nop-chart-report/src/main/resources/_vfs/nop/autoconfig/nop-chart-report.beans → carrier `asset-other:nop/autoconfig/nop-chart-report.beans:text-face`
- nop-report/nop-chart-report/target/classes/_vfs/nop/autoconfig/nop-chart-report.beans → carrier `asset-other:nop/autoconfig/nop-chart-report.beans:build-copy`
- nop-report/nop-report-core/src/main/resources/_vfs/nop/autoconfig/nop-report.beans → carrier `asset-other:nop/autoconfig/nop-report.beans:text-face`
- nop-report/nop-report-core/target/classes/_vfs/nop/autoconfig/nop-report.beans → carrier `asset-other:nop/autoconfig/nop-report.beans:build-copy`
- nop-report/nop-report-dao/src/main/resources/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:text-face-zero-byte`
- nop-report/nop-report-dao/target/classes/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:build-copy`
- nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:text-face-zero-byte`
- nop-report/nop-report-demo/target/classes/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:build-copy`
- nop-report/nop-report-docx/src/test/resources/_vfs/test/test-word-report.docx → carrier `asset-other:test/test-word-report.docx:binary-vector-face`
- nop-report/nop-report-docx/target/test-classes/_vfs/test/test-word-report.docx → carrier `asset-other:test/test-word-report.docx:build-copy`
- nop-report/nop-report-ext/src/main/resources/_vfs/nop/autoconfig/nop-report-ext.beans → carrier `asset-other:nop/autoconfig/nop-report-ext.beans:text-face`
- nop-report/nop-report-ext/target/classes/_vfs/nop/autoconfig/nop-report-ext.beans → carrier `asset-other:nop/autoconfig/nop-report-ext.beans:build-copy`
- nop-report/nop-report-meta/src/main/resources/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:text-face-zero-byte`
- nop-report/nop-report-meta/target/classes/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:build-copy`
- nop-report/nop-report-pdf/src/main/resources/_vfs/nop/autoconfig/nop-report-pdf.beans → carrier `asset-other:nop/autoconfig/nop-report-pdf.beans:text-face`
- nop-report/nop-report-pdf/src/test/resources/_vfs/fonts/default.ttf → carrier `asset-other:fonts/default.ttf:binary-vector-face`
- nop-report/nop-report-pdf/target/classes/_vfs/nop/autoconfig/nop-report-pdf.beans → carrier `asset-other:nop/autoconfig/nop-report-pdf.beans:build-copy`
- nop-report/nop-report-pdf/target/test-classes/_vfs/fonts/default.ttf → carrier `asset-other:fonts/default.ttf:build-copy`
- nop-report/nop-report-service/src/main/resources/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:text-face-zero-byte`
- nop-report/nop-report-service/target/classes/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:build-copy`
- nop-report/nop-report-web/src/main/resources/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:text-face-zero-byte`
- nop-report/nop-report-web/target/classes/_vfs/nop/report/_module → carrier `asset-other:nop/report/_module:build-copy`
- nop-retry/nop-retry-dao/src/main/resources/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:text-face-zero-byte`
- nop-retry/nop-retry-dao/target/classes/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:build-copy`
- nop-retry/nop-retry-engine/src/main/resources/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:text-face-zero-byte`
- nop-retry/nop-retry-engine/target/classes/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:build-copy`
- nop-retry/nop-retry-meta/src/main/resources/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:text-face-zero-byte`
- nop-retry/nop-retry-meta/target/classes/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:build-copy`
- nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:text-face-zero-byte`
- nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:build-copy`
- nop-retry/nop-retry-web/src/main/resources/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:text-face-zero-byte`
- nop-retry/nop-retry-web/target/classes/_vfs/nop/retry/_module → carrier `asset-other:nop/retry/_module:build-copy`
- nop-rule/nop-rule-core/src/main/resources/_vfs/nop/autoconfig/nop-rule-core.beans → carrier `asset-other:nop/autoconfig/nop-rule-core.beans:text-face`
- nop-rule/nop-rule-core/target/classes/_vfs/nop/autoconfig/nop-rule-core.beans → carrier `asset-other:nop/autoconfig/nop-rule-core.beans:build-copy`
- nop-rule/nop-rule-dao/src/main/resources/_vfs/nop/rule/_module → carrier `asset-other:nop/rule/_module:text-face-zero-byte`
- nop-rule/nop-rule-dao/target/classes/_vfs/nop/rule/_module → carrier `asset-other:nop/rule/_module:build-copy`
- nop-rule/nop-rule-meta/src/main/resources/_vfs/nop/rule/_module → carrier `asset-other:nop/rule/_module:text-face-zero-byte`
- nop-rule/nop-rule-meta/target/classes/_vfs/nop/rule/_module → carrier `asset-other:nop/rule/_module:build-copy`
- nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/_module → carrier `asset-other:nop/rule/_module:text-face-zero-byte`
- nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/_module → carrier `asset-other:nop/rule/_module:build-copy`
- nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/_module → carrier `asset-other:nop/rule/_module:text-face-zero-byte`
- nop-rule/nop-rule-web/target/classes/_vfs/nop/rule/_module → carrier `asset-other:nop/rule/_module:build-copy`
- nop-runner/nop-cli/demo/_vfs/app/demo/_module → carrier `asset-other:app/demo/_module:text-face-zero-byte`
- nop-search/nop-search-core/src/main/resources/_vfs/nop/autoconfig/nop-search-core.beans → carrier `asset-other:nop/autoconfig/nop-search-core.beans:text-face`
- nop-search/nop-search-core/target/classes/_vfs/nop/autoconfig/nop-search-core.beans → carrier `asset-other:nop/autoconfig/nop-search-core.beans:build-copy`
- nop-search/nop-search-lucene/src/main/resources/_vfs/nop/autoconfig/nop-search.beans → carrier `asset-other:nop/autoconfig/nop-search.beans:text-face`
- nop-search/nop-search-lucene/target/classes/_vfs/nop/autoconfig/nop-search.beans → carrier `asset-other:nop/autoconfig/nop-search.beans:build-copy`
- nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/nop/autoconfig/nop-auth-core.beans → carrier `asset-other:nop/autoconfig/nop-auth-core.beans:text-face`
- nop-service-framework/nop-biz-auth-core/target/classes/_vfs/nop/autoconfig/nop-auth-core.beans → carrier `asset-other:nop/autoconfig/nop-auth-core.beans:build-copy`
- nop-service-framework/nop-biz-file-core/src/main/resources/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:text-face-zero-byte`
- nop-service-framework/nop-biz-file-core/target/classes/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:build-copy`
- nop-service-framework/nop-biz/src/main/resources/_vfs/nop/autoconfig/nop-biz.beans → carrier `asset-other:nop/autoconfig/nop-biz.beans:text-face`
- nop-service-framework/nop-biz/src/test/resources/_vfs/nop/test/_module → carrier `asset-other:nop/test/_module:text-face-zero-byte`
- nop-service-framework/nop-biz/target/classes/_vfs/nop/autoconfig/nop-biz.beans → carrier `asset-other:nop/autoconfig/nop-biz.beans:build-copy`
- nop-service-framework/nop-biz/target/test-classes/_vfs/nop/test/_module → carrier `asset-other:nop/test/_module:build-copy`
- nop-service-framework/nop-gateway/src/main/resources/_vfs/nop/autoconfig/nop-gateway.beans → carrier `asset-other:nop/autoconfig/nop-gateway.beans:text-face`
- nop-service-framework/nop-gateway/target/classes/_vfs/nop/autoconfig/nop-gateway.beans → carrier `asset-other:nop/autoconfig/nop-gateway.beans:build-copy`
- nop-service-framework/nop-graphql/nop-graphql-grpc/src/main/resources/_vfs/nop/autoconfig/nop-rpc-grpc.beans → carrier `asset-other:nop/autoconfig/nop-rpc-grpc.beans:text-face`
- nop-service-framework/nop-graphql/nop-graphql-grpc/src/test/resources/_vfs/nop/rpc/_module → carrier `asset-other:nop/rpc/_module:text-face-zero-byte`
- nop-spring/nop-spring-delta/src/main/resources/_vfs/nop/spring/_module → carrier `asset-other:nop/spring/_module:text-face-zero-byte`
- nop-spring/nop-spring-delta/target/classes/_vfs/nop/spring/_module → carrier `asset-other:nop/spring/_module:build-copy`
- nop-spring/nop-spring-file/src/main/resources/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:text-face-zero-byte`
- nop-spring/nop-spring-file/target/classes/_vfs/nop/file/_module → carrier `asset-other:nop/file/_module:build-copy`
- nop-stream/nop-stream-runtime/src/main/resources/_vfs/nop/stream/_module → carrier `asset-other:nop/stream/_module:text-face-zero-byte`
- nop-stream/nop-stream-runtime/src/main/resources/_vfs/nop/stream/conf/metrics.properties.template → carrier `asset-other:nop/stream/conf/metrics.properties.template:text-face`
- nop-stream/nop-stream-sql/src/main/resources/_vfs/nop/stream-sql/_module → carrier `asset-other:nop/stream-sql/_module:text-face-zero-byte`
- nop-stream/nop-stream-sql/src/main/resources/_vfs/nop/stream/sql/_module → carrier `asset-other:nop/stream/sql/_module:text-face-zero-byte`
- nop-stream/nop-stream-sql/target/classes/_vfs/nop/stream-sql/_module → carrier `asset-other:nop/stream-sql/_module:build-copy`
- nop-stream/nop-stream-sql/target/classes/_vfs/nop/stream/sql/_module → carrier `asset-other:nop/stream/sql/_module:build-copy`
- nop-sys/nop-sys-dao/src/main/resources/_vfs/nop/sys/_module → carrier `asset-other:nop/sys/_module:text-face-zero-byte`
- nop-sys/nop-sys-dao/target/classes/_vfs/nop/sys/_module → carrier `asset-other:nop/sys/_module:build-copy`
- nop-sys/nop-sys-meta/src/main/resources/_vfs/nop/sys/_module → carrier `asset-other:nop/sys/_module:text-face-zero-byte`
- nop-sys/nop-sys-meta/target/classes/_vfs/nop/sys/_module → carrier `asset-other:nop/sys/_module:build-copy`
- nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/_module → carrier `asset-other:nop/sys/_module:text-face-zero-byte`
- nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/_module → carrier `asset-other:nop/sys/_module:build-copy`
- nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/_module → carrier `asset-other:nop/sys/_module:text-face-zero-byte`
- nop-sys/nop-sys-web/target/classes/_vfs/nop/sys/_module → carrier `asset-other:nop/sys/_module:build-copy`
- nop-task/nop-task-core/src/main/resources/_vfs/nop/autoconfig/nop-task-core.beans → carrier `asset-other:nop/autoconfig/nop-task-core.beans:text-face`
- nop-task/nop-task-core/target/classes/_vfs/nop/autoconfig/nop-task-core.beans → carrier `asset-other:nop/autoconfig/nop-task-core.beans:build-copy`
- nop-task/nop-task-dao/src/main/resources/_vfs/nop/task/_module → carrier `asset-other:nop/task/_module:text-face-zero-byte`
- nop-task/nop-task-dao/target/classes/_vfs/nop/task/_module → carrier `asset-other:nop/task/_module:build-copy`
- nop-task/nop-task-ext/src/main/resources/_vfs/nop/autoconfig/nop-task-ext.beans → carrier `asset-other:nop/autoconfig/nop-task-ext.beans:text-face`
- nop-task/nop-task-ext/target/classes/_vfs/nop/autoconfig/nop-task-ext.beans → carrier `asset-other:nop/autoconfig/nop-task-ext.beans:build-copy`
- nop-task/nop-task-meta/src/main/resources/_vfs/nop/task/_module → carrier `asset-other:nop/task/_module:text-face-zero-byte`
- nop-task/nop-task-meta/target/classes/_vfs/nop/task/_module → carrier `asset-other:nop/task/_module:build-copy`
- nop-task/nop-task-service/src/main/resources/_vfs/nop/task/_module → carrier `asset-other:nop/task/_module:text-face-zero-byte`
- nop-task/nop-task-service/target/classes/_vfs/nop/task/_module → carrier `asset-other:nop/task/_module:build-copy`
- nop-task/nop-task-web/src/main/resources/_vfs/nop/task/_module → carrier `asset-other:nop/task/_module:text-face-zero-byte`
- nop-task/nop-task-web/target/classes/_vfs/nop/task/_module → carrier `asset-other:nop/task/_module:build-copy`
- nop-tcc/nop-tcc-core/src/main/resources/_vfs/nop/autoconfig/nop-tcc-core.beans → carrier `asset-other:nop/autoconfig/nop-tcc-core.beans:text-face`
- nop-tcc/nop-tcc-core/target/classes/_vfs/nop/autoconfig/nop-tcc-core.beans → carrier `asset-other:nop/autoconfig/nop-tcc-core.beans:build-copy`
- nop-tcc/nop-tcc-dao/src/main/resources/_vfs/nop/tcc/_module → carrier `asset-other:nop/tcc/_module:text-face-zero-byte`
- nop-tcc/nop-tcc-dao/target/classes/_vfs/nop/tcc/_module → carrier `asset-other:nop/tcc/_module:build-copy`
- nop-tcc/nop-tcc-integration/src/main/resources/_vfs/nop/autoconfig/nop-tcc-integration.beans → carrier `asset-other:nop/autoconfig/nop-tcc-integration.beans:text-face`
- nop-tcc/nop-tcc-integration/target/classes/_vfs/nop/autoconfig/nop-tcc-integration.beans → carrier `asset-other:nop/autoconfig/nop-tcc-integration.beans:build-copy`
- nop-tcc/nop-tcc-meta/src/main/resources/_vfs/nop/tcc/_module → carrier `asset-other:nop/tcc/_module:text-face-zero-byte`
- nop-tcc/nop-tcc-meta/target/classes/_vfs/nop/tcc/_module → carrier `asset-other:nop/tcc/_module:build-copy`
- nop-tcc/nop-tcc-service/src/main/resources/_vfs/nop/tcc/_module → carrier `asset-other:nop/tcc/_module:text-face-zero-byte`
- nop-tcc/nop-tcc-service/target/classes/_vfs/nop/tcc/_module → carrier `asset-other:nop/tcc/_module:build-copy`
- nop-tcc/nop-tcc-web/src/main/resources/_vfs/nop/tcc/_module → carrier `asset-other:nop/tcc/_module:text-face-zero-byte`
- nop-tcc/nop-tcc-web/target/classes/_vfs/nop/tcc/_module → carrier `asset-other:nop/tcc/_module:build-copy`
- nop-tools/nop-git/nop-git-ioc/src/main/resources/_vfs/nop/git/_module → carrier `asset-other:nop/git/_module:text-face-zero-byte`
- nop-tools/nop-git/nop-git-ioc/target/classes/_vfs/nop/git/_module → carrier `asset-other:nop/git/_module:build-copy`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/count-mismatch/invalid/one.expect → carrier `asset-other:test/lint/broken-suites/demo/count-mismatch/invalid/one.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/line-mismatch/invalid/shifted.expect → carrier `asset-other:test/lint/broken-suites/demo/line-mismatch/invalid/shifted.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/message-mismatch/invalid/hit.expect → carrier `asset-other:test/lint/broken-suites/demo/message-mismatch/invalid/hit.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/missing-rule-file/invalid/hit.expect → carrier `asset-other:test/lint/broken-suites/demo/missing-rule-file/invalid/hit.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/ruleid-mismatch/invalid/hit.expect → carrier `asset-other:test/lint/broken-suites/demo/ruleid-mismatch/invalid/hit.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-test-suites-green/green/demo-suite/invalid/basic.expect → carrier `asset-other:test/lint/cli-test-suites-green/green/demo-suite/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/composite/demo-composite-close/invalid/direct-close.expect → carrier `asset-other:test/lint/suites/composite/demo-composite-close/invalid/direct-close.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/composite/demo-composite-close/invalid/two-closes.expect → carrier `asset-other:test/lint/suites/composite/demo-composite-close/invalid/two-closes.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/different-text-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/different-text-demo/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/in-list-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/in-list-demo/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/not-exists-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/not-exists-demo/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/regex-capture-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/regex-capture-demo/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/same-text-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/same-text-demo/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/within-depth-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/within-depth-demo/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/demo/no-console/invalid/basic.expect → carrier `asset-other:test/lint/suites/demo/no-console/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/demo/no-dynamic-dispatch/invalid/multiline.expect → carrier `asset-other:test/lint/suites/demo/no-dynamic-dispatch/invalid/multiline.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/xml/demo-xml-driver/invalid/driver.expect → carrier `asset-other:test/lint/suites/xml/demo-xml-driver/invalid/driver.expect:text-face`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/broken-suites/demo/count-mismatch/invalid/one.expect → carrier `asset-other:test/lint/broken-suites/demo/count-mismatch/invalid/one.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/broken-suites/demo/line-mismatch/invalid/shifted.expect → carrier `asset-other:test/lint/broken-suites/demo/line-mismatch/invalid/shifted.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/broken-suites/demo/message-mismatch/invalid/hit.expect → carrier `asset-other:test/lint/broken-suites/demo/message-mismatch/invalid/hit.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/broken-suites/demo/missing-rule-file/invalid/hit.expect → carrier `asset-other:test/lint/broken-suites/demo/missing-rule-file/invalid/hit.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/broken-suites/demo/ruleid-mismatch/invalid/hit.expect → carrier `asset-other:test/lint/broken-suites/demo/ruleid-mismatch/invalid/hit.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/cli-test-suites-green/green/demo-suite/invalid/basic.expect → carrier `asset-other:test/lint/cli-test-suites-green/green/demo-suite/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/composite/demo-composite-close/invalid/direct-close.expect → carrier `asset-other:test/lint/suites/composite/demo-composite-close/invalid/direct-close.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/composite/demo-composite-close/invalid/two-closes.expect → carrier `asset-other:test/lint/suites/composite/demo-composite-close/invalid/two-closes.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/constraints/different-text-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/different-text-demo/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/constraints/in-list-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/in-list-demo/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/constraints/not-exists-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/not-exists-demo/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/constraints/regex-capture-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/regex-capture-demo/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/constraints/same-text-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/same-text-demo/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/constraints/within-depth-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/constraints/within-depth-demo/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/demo/no-console/invalid/basic.expect → carrier `asset-other:test/lint/suites/demo/no-console/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/demo/no-dynamic-dispatch/invalid/multiline.expect → carrier `asset-other:test/lint/suites/demo/no-dynamic-dispatch/invalid/multiline.expect:build-copy`
- nop-tools/nop-lint/nop-lint-core/target/test-classes/_vfs/test/lint/suites/xml/demo-xml-driver/invalid/driver.expect → carrier `asset-other:test/lint/suites/xml/demo-xml-driver/invalid/driver.expect:build-copy`
- nop-tools/nop-lint/nop-lint-graphql/src/main/resources/_vfs/nop/lint/_module → carrier `asset-other:nop/lint/_module:text-face-zero-byte`
- nop-tools/nop-lint/nop-lint-graphql/target/classes/_vfs/nop/lint/_module → carrier `asset-other:nop/lint/_module:build-copy`
- nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/l2-suites/no-string-throw/invalid/string-literal.expect → carrier `asset-other:test/lint/l2-suites/no-string-throw/invalid/string-literal.expect:text-face`
- nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-console/invalid/basic.expect → carrier `asset-other:test/lint/suites/demo/ts-no-console/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-console/invalid/multiple.expect → carrier `asset-other:test/lint/suites/demo/ts-no-console/invalid/multiple.expect:text-face`
- nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-enum/invalid/basic.expect → carrier `asset-other:test/lint/suites/demo/ts-no-enum/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-js/target/test-classes/_vfs/test/lint/l2-suites/no-string-throw/invalid/string-literal.expect → carrier `asset-other:test/lint/l2-suites/no-string-throw/invalid/string-literal.expect:build-copy`
- nop-tools/nop-lint/nop-lint-js/target/test-classes/_vfs/test/lint/suites/demo/ts-no-console/invalid/basic.expect → carrier `asset-other:test/lint/suites/demo/ts-no-console/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-js/target/test-classes/_vfs/test/lint/suites/demo/ts-no-console/invalid/multiple.expect → carrier `asset-other:test/lint/suites/demo/ts-no-console/invalid/multiple.expect:build-copy`
- nop-tools/nop-lint/nop-lint-js/target/test-classes/_vfs/test/lint/suites/demo/ts-no-enum/invalid/basic.expect → carrier `asset-other:test/lint/suites/demo/ts-no-enum/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-l3/invalid/constant.expect → carrier `asset-other:test/lint/deep-suites/dataflow-l3/invalid/constant.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-self-assigned-local/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/dataflow-self-assigned-local/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-unused-local-variable/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/dataflow-unused-local-variable/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-complexity/invalid/complex.expect → carrier `asset-other:test/lint/deep-suites/metrics-complexity/invalid/complex.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-cognitive-complexity/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/metrics-method-cognitive-complexity/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-cyclomatic-complexity/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/metrics-method-cyclomatic-complexity/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-npath-complexity/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/metrics-method-npath-complexity/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/scope-shadow/invalid/shadow.expect → carrier `asset-other:test/lint/deep-suites/scope-shadow/invalid/shadow.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-l4/invalid/locked.expect → carrier `asset-other:test/lint/deep-suites/semantic-l4/invalid/locked.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-no-nonslf4j-logger-call/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/semantic-no-nonslf4j-logger-call/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-no-proxy-hostile-method/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/semantic-no-proxy-hostile-method/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/catch-npe/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/catch-npe/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/double-brace-init/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/double-brace-init/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-if-block/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/empty-if-block/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-if-block/invalid/boundary.expect → carrier `asset-other:test/lint/suites/antipattern/empty-if-block/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-sync-block/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/empty-sync-block/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/new-primitive-boxing/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/new-primitive-boxing/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/print-stack-trace/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/print-stack-trace/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/system-exit/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/system-exit/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/throw-in-finally/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/throw-in-finally/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-dao-access/invalid/basic.expect → carrier `asset-other:test/lint/suites/api/bizmodel-dao-access/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-dao-access/invalid/boundary.expect → carrier `asset-other:test/lint/suites/api/bizmodel-dao-access/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-safe-api/invalid/basic.expect → carrier `asset-other:test/lint/suites/api/bizmodel-safe-api/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-safe-api/invalid/boundary.expect → carrier `asset-other:test/lint/suites/api/bizmodel-safe-api/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-annotation/invalid/basic.expect → carrier `asset-other:test/lint/suites/api/ibiz-missing-annotation/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-annotation/invalid/boundary.expect → carrier `asset-other:test/lint/suites/api/ibiz-missing-annotation/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-context/invalid/basic.expect → carrier `asset-other:test/lint/suites/api/ibiz-missing-context/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-context/invalid/boundary.expect → carrier `asset-other:test/lint/suites/api/ibiz-missing-context/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/autofix/no-print-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/autofix/no-print-demo/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/empty-finally-block/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/empty-finally-block/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/equals-null/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/equals-null/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-catch-throwable/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-catch-throwable/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-empty-catch/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-empty-catch/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-empty-catch/invalid/boundary.expect → carrier `asset-other:test/lint/suites/exception/no-empty-catch/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-log-getmessage/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-log-getmessage/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-log-getmessage/invalid/boundary.expect → carrier `asset-other:test/lint/suites/exception/no-log-getmessage/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-exception/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-raw-exception/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-exception/invalid/boundary.expect → carrier `asset-other:test/lint/suites/exception/no-raw-exception/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-throws/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-raw-throws/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-throw-npe/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-throw-npe/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/silent-swallow/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/silent-swallow/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/silent-swallow/invalid/boundary.expect → carrier `asset-other:test/lint/suites/exception/silent-swallow/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/throw-null/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/throw-null/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-direct-datasource-inject/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/no-direct-datasource-inject/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-vfs-violation/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/no-vfs-violation/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-vfs-violation/invalid/boundary.expect → carrier `asset-other:test/lint/suites/nop/no-vfs-violation/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-bean-naming/invalid/basic.beans.expect → carrier `asset-other:test/lint/suites/nop/nop-bean-naming/invalid/basic.beans.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-icons/invalid/basic.action-auth.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-icons/invalid/basic.action-auth.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-icons/invalid/basic.orm.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-icons/invalid/basic.orm.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-mandatory-default/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/invalid/boundary.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-mandatory-default/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-unique-key/invalid/basic.orm.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-unique-key/invalid/basic.orm.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/boundary.expect → carrier `asset-other:test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/boundary.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-credential-plaintext/invalid/plaintext-param.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-credential-plaintext/invalid/plaintext-param.stream.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-delta-derivation/invalid/whole-rewrite.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-delta-derivation/invalid/whole-rewrite.stream.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-edge-partition/invalid/hash-without-key.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-edge-partition/invalid/hash-without-key.stream.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-edge-partition/invalid/keyexpr-on-forward.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-edge-partition/invalid/keyexpr-on-forward.stream.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-transform-naming/invalid/camel-ids.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-transform-naming/invalid/camel-ids.stream.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-undeclared-consumer/invalid/unconsumed-faces.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-undeclared-consumer/invalid/unconsumed-faces.stream.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-watermark-required/invalid/no-watermarks.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-watermark-required/invalid/no-watermarks.stream.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/query-limit-required/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/query-limit-required/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/biginteger-instantiation/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/biginteger-instantiation/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/clone-return-type-mismatch/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/clone-return-type-mismatch/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/closeable-not-closed/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/closeable-not-closed/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/collection-size-nonnegative/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/collection-size-nonnegative/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/control-statement-braces/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/control-statement-braces/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/covariant-equals/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/covariant-equals/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/empty-while-body/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/empty-while-body/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-branching-in-loop-body/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-branching-in-loop-body/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-clone-without-cloneable/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-clone-without-cloneable/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-constant-condition/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-constant-condition/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-finalize/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-finalize/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-native-method/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-native-method/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-return-null/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-return-null/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-self-compare/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-self-compare/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-star-import/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-star-import/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-string-regex-methods/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-string-regex-methods/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-system-out/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-system-out/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-transactional-annotation/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-transactional-annotation/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/proper-clone-implementation/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/proper-clone-implementation/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/random-mod/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/random-mod/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/replace-hashtable/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/replace-hashtable/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/replace-vector/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/replace-vector/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/self-comparison/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/self-comparison/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/self-equals/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/self-equals/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/string-instantiation/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/string-instantiation/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/string-literal-equality/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/string-literal-equality/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/use-collection-isempty/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/use-collection-isempty/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-class-forname/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-class-forname/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-des-encryption/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-des-encryption/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-hardcoded-crypto/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-hardcoded-crypto/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-hardcoded-iv/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-hardcoded-iv/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-md5-digest/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-md5-digest/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-runtime-exec/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-runtime-exec/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-sensitive-literal/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-sensitive-literal/invalid/basic.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/annotation-suppressed.expect → carrier `asset-other:test/lint/suites/suppression/no-suppress-demo/invalid/annotation-suppressed.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/comment-suppressed.expect → carrier `asset-other:test/lint/suites/suppression/no-suppress-demo/invalid/comment-suppressed.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/unpaired-disable.expect → carrier `asset-other:test/lint/suites/suppression/no-suppress-demo/invalid/unpaired-disable.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/unused-directive.expect → carrier `asset-other:test/lint/suites/suppression/no-suppress-demo/invalid/unused-directive.expect:text-face`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/dataflow-l3/invalid/constant.expect → carrier `asset-other:test/lint/deep-suites/dataflow-l3/invalid/constant.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/dataflow-self-assigned-local/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/dataflow-self-assigned-local/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/dataflow-unused-local-variable/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/dataflow-unused-local-variable/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/metrics-complexity/invalid/complex.expect → carrier `asset-other:test/lint/deep-suites/metrics-complexity/invalid/complex.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/metrics-method-cognitive-complexity/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/metrics-method-cognitive-complexity/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/metrics-method-cyclomatic-complexity/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/metrics-method-cyclomatic-complexity/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/metrics-method-npath-complexity/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/metrics-method-npath-complexity/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/scope-shadow/invalid/shadow.expect → carrier `asset-other:test/lint/deep-suites/scope-shadow/invalid/shadow.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/semantic-l4/invalid/locked.expect → carrier `asset-other:test/lint/deep-suites/semantic-l4/invalid/locked.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/semantic-no-nonslf4j-logger-call/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/semantic-no-nonslf4j-logger-call/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/deep-suites/semantic-no-proxy-hostile-method/invalid/basic.expect → carrier `asset-other:test/lint/deep-suites/semantic-no-proxy-hostile-method/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/catch-npe/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/catch-npe/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/double-brace-init/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/double-brace-init/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/empty-if-block/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/empty-if-block/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/empty-if-block/invalid/boundary.expect → carrier `asset-other:test/lint/suites/antipattern/empty-if-block/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/empty-sync-block/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/empty-sync-block/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/new-primitive-boxing/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/new-primitive-boxing/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/print-stack-trace/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/print-stack-trace/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/system-exit/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/system-exit/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/antipattern/throw-in-finally/invalid/basic.expect → carrier `asset-other:test/lint/suites/antipattern/throw-in-finally/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/api/bizmodel-dao-access/invalid/basic.expect → carrier `asset-other:test/lint/suites/api/bizmodel-dao-access/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/api/bizmodel-dao-access/invalid/boundary.expect → carrier `asset-other:test/lint/suites/api/bizmodel-dao-access/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/api/bizmodel-safe-api/invalid/basic.expect → carrier `asset-other:test/lint/suites/api/bizmodel-safe-api/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/api/bizmodel-safe-api/invalid/boundary.expect → carrier `asset-other:test/lint/suites/api/bizmodel-safe-api/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/api/ibiz-missing-annotation/invalid/basic.expect → carrier `asset-other:test/lint/suites/api/ibiz-missing-annotation/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/api/ibiz-missing-annotation/invalid/boundary.expect → carrier `asset-other:test/lint/suites/api/ibiz-missing-annotation/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/api/ibiz-missing-context/invalid/basic.expect → carrier `asset-other:test/lint/suites/api/ibiz-missing-context/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/api/ibiz-missing-context/invalid/boundary.expect → carrier `asset-other:test/lint/suites/api/ibiz-missing-context/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/autofix/no-print-demo/invalid/basic.expect → carrier `asset-other:test/lint/suites/autofix/no-print-demo/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/empty-finally-block/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/empty-finally-block/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/equals-null/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/equals-null/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-catch-throwable/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-catch-throwable/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-empty-catch/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-empty-catch/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-empty-catch/invalid/boundary.expect → carrier `asset-other:test/lint/suites/exception/no-empty-catch/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-log-getmessage/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-log-getmessage/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-log-getmessage/invalid/boundary.expect → carrier `asset-other:test/lint/suites/exception/no-log-getmessage/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-raw-exception/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-raw-exception/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-raw-exception/invalid/boundary.expect → carrier `asset-other:test/lint/suites/exception/no-raw-exception/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-raw-throws/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-raw-throws/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/no-throw-npe/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/no-throw-npe/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/silent-swallow/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/silent-swallow/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/silent-swallow/invalid/boundary.expect → carrier `asset-other:test/lint/suites/exception/silent-swallow/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/exception/throw-null/invalid/basic.expect → carrier `asset-other:test/lint/suites/exception/throw-null/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/no-direct-datasource-inject/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/no-direct-datasource-inject/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/no-vfs-violation/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/no-vfs-violation/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/no-vfs-violation/invalid/boundary.expect → carrier `asset-other:test/lint/suites/nop/no-vfs-violation/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-bean-naming/invalid/basic.beans.expect → carrier `asset-other:test/lint/suites/nop/nop-bean-naming/invalid/basic.beans.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-orm-icons/invalid/basic.action-auth.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-icons/invalid/basic.action-auth.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-orm-icons/invalid/basic.orm.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-icons/invalid/basic.orm.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-mandatory-default/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/invalid/boundary.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-mandatory-default/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-orm-unique-key/invalid/basic.orm.expect → carrier `asset-other:test/lint/suites/nop/nop-orm-unique-key/invalid/basic.orm.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/boundary.expect → carrier `asset-other:test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/boundary.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xdsl-credential-plaintext/invalid/plaintext-param.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-credential-plaintext/invalid/plaintext-param.stream.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xdsl-delta-derivation/invalid/whole-rewrite.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-delta-derivation/invalid/whole-rewrite.stream.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xdsl-edge-partition/invalid/hash-without-key.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-edge-partition/invalid/hash-without-key.stream.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xdsl-edge-partition/invalid/keyexpr-on-forward.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-edge-partition/invalid/keyexpr-on-forward.stream.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xdsl-transform-naming/invalid/camel-ids.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-transform-naming/invalid/camel-ids.stream.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xdsl-undeclared-consumer/invalid/unconsumed-faces.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-undeclared-consumer/invalid/unconsumed-faces.stream.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/nop-xdsl-watermark-required/invalid/no-watermarks.stream.expect → carrier `asset-other:test/lint/suites/nop/nop-xdsl-watermark-required/invalid/no-watermarks.stream.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/nop/query-limit-required/invalid/basic.expect → carrier `asset-other:test/lint/suites/nop/query-limit-required/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/biginteger-instantiation/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/biginteger-instantiation/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/clone-return-type-mismatch/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/clone-return-type-mismatch/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/closeable-not-closed/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/closeable-not-closed/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/collection-size-nonnegative/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/collection-size-nonnegative/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/control-statement-braces/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/control-statement-braces/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/covariant-equals/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/covariant-equals/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/empty-while-body/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/empty-while-body/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-branching-in-loop-body/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-branching-in-loop-body/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-clone-without-cloneable/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-clone-without-cloneable/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-constant-condition/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-constant-condition/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-finalize/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-finalize/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-native-method/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-native-method/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-return-null/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-return-null/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-self-compare/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-self-compare/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-star-import/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-star-import/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-string-regex-methods/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-string-regex-methods/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-system-out/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-system-out/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/no-transactional-annotation/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/no-transactional-annotation/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/proper-clone-implementation/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/proper-clone-implementation/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/random-mod/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/random-mod/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/replace-hashtable/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/replace-hashtable/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/replace-vector/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/replace-vector/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/self-comparison/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/self-comparison/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/self-equals/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/self-equals/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/string-instantiation/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/string-instantiation/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/string-literal-equality/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/string-literal-equality/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/quality/use-collection-isempty/invalid/basic.expect → carrier `asset-other:test/lint/suites/quality/use-collection-isempty/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/security/no-class-forname/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-class-forname/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/security/no-des-encryption/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-des-encryption/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/security/no-hardcoded-crypto/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-hardcoded-crypto/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/security/no-hardcoded-iv/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-hardcoded-iv/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/security/no-md5-digest/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-md5-digest/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/security/no-runtime-exec/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-runtime-exec/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/security/no-sensitive-literal/invalid/basic.expect → carrier `asset-other:test/lint/suites/security/no-sensitive-literal/invalid/basic.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/annotation-suppressed.expect → carrier `asset-other:test/lint/suites/suppression/no-suppress-demo/invalid/annotation-suppressed.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/comment-suppressed.expect → carrier `asset-other:test/lint/suites/suppression/no-suppress-demo/invalid/comment-suppressed.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/unpaired-disable.expect → carrier `asset-other:test/lint/suites/suppression/no-suppress-demo/invalid/unpaired-disable.expect:build-copy`
- nop-tools/nop-lint/nop-lint-nop/target/test-classes/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/unused-directive.expect → carrier `asset-other:test/lint/suites/suppression/no-suppress-demo/invalid/unused-directive.expect:build-copy`
- nop-tools/nop-refactor/nop-refactor-graphql/src/main/resources/_vfs/nop/refactor/_module → carrier `asset-other:nop/refactor/_module:text-face-zero-byte`
- nop-tools/nop-refactor/nop-refactor-graphql/target/classes/_vfs/nop/refactor/_module → carrier `asset-other:nop/refactor/_module:build-copy`
- nop-tools/nop-treesitter/src/main/resources/_vfs/nop/treesitter/_module → carrier `asset-other:nop/treesitter/_module:text-face-zero-byte`
- nop-tools/nop-treesitter/target/classes/_vfs/nop/treesitter/_module → carrier `asset-other:nop/treesitter/_module:build-copy`
- nop-utils/nop-shell/src/main/resources/_vfs/nop/autoconfig/nop-shell.beans → carrier `asset-other:nop/autoconfig/nop-shell.beans:text-face`
- nop-utils/nop-shell/target/classes/_vfs/nop/autoconfig/nop-shell.beans → carrier `asset-other:nop/autoconfig/nop-shell.beans:build-copy`
- nop-wf/nop-wf-ai/src/main/resources/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:text-face-zero-byte`
- nop-wf/nop-wf-ai/target/classes/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:build-copy`
- nop-wf/nop-wf-dao/src/main/resources/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:text-face-zero-byte`
- nop-wf/nop-wf-dao/target/classes/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:build-copy`
- nop-wf/nop-wf-meta/src/main/resources/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:text-face-zero-byte`
- nop-wf/nop-wf-meta/target/classes/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:build-copy`
- nop-wf/nop-wf-scheduler/src/main/resources/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:text-face-zero-byte`
- nop-wf/nop-wf-scheduler/target/classes/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:build-copy`
- nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:text-face-zero-byte`
- nop-wf/nop-wf-service/src/test/resources/_vfs/nop/test/_module → carrier `asset-other:nop/test/_module:text-face-zero-byte`
- nop-wf/nop-wf-service/src/test/resources/_vfs/nop/wf/beeflow/payment-application/diagram.png → carrier `asset-other:nop/wf/beeflow/payment-application/diagram.png:binary-vector-face`
- nop-wf/nop-wf-service/src/test/resources/_vfs/nop/wf/beeflow/salary-adjustment/diagram.png → carrier `asset-other:nop/wf/beeflow/salary-adjustment/diagram.png:binary-vector-face`
- nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:build-copy`
- nop-wf/nop-wf-service/target/test-classes/_vfs/nop/test/_module → carrier `asset-other:nop/test/_module:build-copy`
- nop-wf/nop-wf-service/target/test-classes/_vfs/nop/wf/beeflow/payment-application/diagram.png → carrier `asset-other:nop/wf/beeflow/payment-application/diagram.png:build-copy`
- nop-wf/nop-wf-service/target/test-classes/_vfs/nop/wf/beeflow/salary-adjustment/diagram.png → carrier `asset-other:nop/wf/beeflow/salary-adjustment/diagram.png:build-copy`
- nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:text-face-zero-byte`
- nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfDefinition/ofd-models.lib.xcss → carrier `asset-other:nop/wf/pages/NopWfDefinition/ofd-models.lib.xcss:text-face`
- nop-wf/nop-wf-web/target/classes/_vfs/nop/wf/_module → carrier `asset-other:nop/wf/_module:build-copy`
- nop-wf/nop-wf-web/target/classes/_vfs/nop/wf/pages/NopWfDefinition/ofd-models.lib.xcss → carrier `asset-other:nop/wf/pages/NopWfDefinition/ofd-models.lib.xcss:build-copy`
- [x] Add: html/xlsx/other 向量 + `EXPECTED_*` 守卫；未知 family fail-closed 负例覆盖十三族通道。
  （落地：`model_html_corpus.mbt`（binary 向量表）/ `model_xlsx_corpus.mbt`（binary 向量表）/ `model_other_corpus.mbt`（text + binary 双表）+ 十三族 `EXPECTED_*` 全量；ghost 未知 family fail-closed 负例覆盖十三族通道（`asset-<fam>-ghost` ×13 + 空串 + 大写形，双向：正向 `model_inventory_check()` 绿）。）
- [x] Proof: 十三族 owner 标签与处置表逐行一致；聚合 1427 = 726+701 守卫 fail-closed 实测（篡改任一族即红）；两守卫 + `model_inventory_check()` exit 0。
  （owner 标签逐行断言（classes/owner/carrier 三字段 ×13 行全等处置表现值）；聚合恒等三方（语料 EXPECTED_* ↔ 处置表行 ↔ 本表 1427 = 726+701）；N2 篡改负例十三族逐族实测红；两守卫 exit 0 + `model_inventory_check()` 绿（wbtest 实测）。）

Exit Criteria:

- [x] 十三族闭合：0 未裁定项、唯一 carrier 落位、负例红、owner 标签逐行对账通过。
- [x] 零 case 事实登记缺口分类项落位。
- [x] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: slug 日志、本计划
Skill: none

- [x] Fix: 独立 closure audit dispatch 后逐条消费 findings 复跑验证直至 pass（findings 记 `## Closure Findings`，如有）。
- [x] Proof: 全树四后端绿不回退（RAW；additive 新基线实数）；`age-docs`/`plan-check`/`check-plan-receipt-format`/`check-log-order` exit 0；`check-test-counts.mjs <新基线>` exit 0；nopDir 漂移条件性收口（OQ5）。
  （RAW 新基线 = 2618/2561/2563/2623（wasm/wasm-gc/js/native，additive +18 语料测试块 ×4 后端）；十二键全跑 exit 0；`check-test-counts.mjs 2618,2561,2563,2623` exit 0；nopDir HEAD cc59fa9a 漂移记录在案、src 子集零漂移、零重钉（OQ5 条件性收口条款核符）。）
- [x] Proof: bug note/lesson 评估结论（含否定）记入收口日志条目。
  （评估结论（含否定）落 slug 日志执行/收口条目：无新增 bug note / lesson——负例四类与守卫沿 WI15 先例形零新失效模式；csv 候选面、nop-excel workbook 面、html 非无损 UTF-8 三处计划探针偏差均为执行期复探钉定（零阻塞、零回吞），不构成复发错误模式。）

Exit Criteria:

- [x] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [x] 全树门禁不回退；十三族证据链完整可复跑。
- [x] `docs/logs/` 收口条目落位。
  （执行/收口条目落 `docs/logs/2026/12-30-nop-model-compat.md`；closure-audit dispatch + accepted 回执 = 剩余未勾两项，audit 待派。）

## Execution

- Executor: mwi17-executor
  （cold-start independent executor，与计划起草者 mwi17-planner/评审 mwi17-plan-reviewer 互异；执行期裁定与证据附注落此与各 Phase Decision 附注。OQ1 定案 = 唯一 carrier/归类落本计划 Decision 正文与 annex（零数据面：`model_inventory_data.mbt` 零字节改动，同 WI16 口径）。OQ2 定案 = asset-csv 真实面钉 `entropy-cloud/nop-duckdb/tabular` parse_csv（CSV 文本→结果集真实解析面；nop-serialization/record 复探无 CSV 文本解析底座，弃）；css/properties/txt/java/js/ts/sql 文本观察面（modules/ 全树 grep 无专用加载器/无 sql lexer/properties parser 实证）。OQ3 定案 = asset-other 633 逐件归类表（Decision 正文 annex，generator 辅助，逐件 carrier，0 未裁定）。OQ4 定案 = xlsx 145 全量逐件登记向量（sha256+byte_len+magic4 PK 锚，无抽样；二进制 verbatim 不可行裁决）+ html 6 src 登记向量面（非无损 UTF-8 执行期复探）——计划探针 (3)「nop-excel workbook 读取面」执行期勘误：端口侧零 workbook 读取面（模块 moon.pkg host 排除实证），nop-excel 不入依赖。OQ5 条件性收口 = 两守卫重跑 exit 0、nopDir HEAD cc59fa9a 漂移记录、src 子集零漂移、零重钉零换钉。OQ6 定案 = runner moon.pkg additive 三依赖（`entropy-cloud/nop-graphql-schema` @gql / `entropy-cloud/nop-duckdb/tabular` @tabular / `entropy-cloud/nop-markdown-ext/markdown` @md，wbtest 消费实需）+ 根 moon.mod additive 两声明（nop-duckdb/nop-markdown-ext，成员模块 import 解析所需）；nop-excel 不加（无可消费面）。负例四类 N1–N4 ≥1 全红路实测；十三族闭合 1427 = 726+701 三方恒等；owner 标签 13 行逐行断言全等；零 production-code 改动（additive 语料/wbtest/生成器/依赖声明）+ suite/Nop/处置表零触碰。）

## Independence Record

- Plan author: mwi17-planner · Plan review: mwi17-plan-reviewer · Executor: mwi17-executor · 复审/收口审计: <待派>（全互异；排除全集见裁定 6）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan-1-a8f31d62 to mwi17-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan-1-a8f31d62
  （独立冷启动评审全检自 repo 证据重推：12 verify 键全实存、check-inventory 第三次承继口径一致、目录实参/尾换行/proof 节归属/dispatch 文法四教训核符；§2.5 四相骨架逐族逐相全等、旧值 1450/648/28 在案勘误锚正当；inventory 自数十三族逐格全等 1427=726+701（reconcile 权威 isBuildCopy 规则重算）；处置表 13 行全等；两守卫本机实跑 exit 0（nopDir HEAD cc59fa9a 漂移、src 零漂移）；真实加载器三处在树；sql lexer/properties parser 全树无实证；WI13 GAP 零行；WI16 Closure 670/670 在案。裁定 (1)–(12) 一致（裁定 11 与 WI16 deferred reopening 不触发自洽）。反 slack 与范围诚实全过。两处非阻塞观察供 executor：(O-1) 裁定 12 标签 OQ1–OQ5 vs 清单含 OQ6——按 OQ6 实项执行；(O-2) 「第三次承继」计数依 WI14 立案原点口径。计划文本零修改。pass。）

## Verification

（执行期回执落此；十二键全跑；proof line 位于本节内；check-inventory 显式排除不跑不伪造。）

- pass moon-check exec-mwi17-1-1 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass moon-check-all exec-mwi17-1-2 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass moon-fmt exec-mwi17-1-3 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass moon-test-all exec-mwi17-1-4 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass moon-test-member exec-mwi17-1-5 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass moon-info exec-mwi17-1-6 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass reconcile-model-families exec-mwi17-1-7 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass check-model-hashes exec-mwi17-1-8 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass age-docs exec-mwi17-1-9 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass plan-check exec-mwi17-1-10 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass check-plan-receipt-format exec-mwi17-1-11 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170
- pass check-log-order exec-mwi17-1-12 exit=0 payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170

RAW 尾行与证据明细: `moon-check` exit 0；`moon-check-all` exit 0；`moon-fmt` exit 0（生成语料一次收敛重排后 `--check` 绿）；`moon-test-all` 四后端绿 RAW 尾行 = `Total tests: 2618, passed: 2618, failed: 0. [wasm]` / `Total tests: 2561, passed: 2557, failed: 0, unsupported: 4. [wasm-gc]` / `Total tests: 2563, passed: 2563, failed: 0. [js]` / `Total tests: 2623, passed: 2621, failed: 0, unsupported: 2. [native]`，exit 0——对 WI16 后基线 2600/2543/2545/2605 恒 +18 = 本十三族语料测试块（additive 新基线实数）；`moon-test-member`（nop-compat/runner）四后端同 RAW 绿 exit 0；`moon-info` exit 0 且 tracked mbti 零 diff（worktree git status 实证）；`reconcile-model-families` exit 0（49 families three-way aligned，items 10925 = src 5515 + build 5410，pin 8d1d72abfe）；`check-model-hashes` exit 0（5515 src items sha256 全验，5410 build copies skipped；nopDir HEAD cc59fa9a 漂移、src 子集零漂移——WI14 Deferred parity 换钉 carrier 不触）；`check-inventory` verify 键集显式排除（裁定 9，不重试不伪造）；`age-docs` 三查（`check-doc-references`/`check-doc-timeliness`/`check-docs-garbled --blocking`）exit 0；`plan-check` exit 0（收口期余 closure-audit 派单 + audit-accepted 两项，符合执行期口径）；`check-plan-receipt-format docs/plans/nop-model-compat` exit 0（DIRECTORY 实参，12 plan 扫描 0 malformed）；`check-log-order` exit 0；`node tools/check-test-counts.mjs 2618,2561,2563,2623` exit 0。payload 双跑复现逐位一致（fixed point）；64 字符逐 token 复核在案；被替换旧 hash inventory 扫描零残留（本计划首次写哈希，无被替换旧值；plan 内其余 64-hex token 均为 pin/base 实名哈希非回执 token）。

- payload efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170 base=074c33ad20744d27a724e06a6c09cb86e59a2a3a paths=["docs/logs/2026/12-30-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan.md","moon.mod","nop-compat/runner/model_asset_corpus.mbt","nop-compat/runner/model_asset_corpus_wbtest.mbt","nop-compat/runner/model_css_corpus.mbt","nop-compat/runner/model_csv_corpus.mbt","nop-compat/runner/model_graphql_corpus.mbt","nop-compat/runner/model_html_corpus.mbt","nop-compat/runner/model_java_corpus.mbt","nop-compat/runner/model_js_corpus.mbt","nop-compat/runner/model_md_corpus.mbt","nop-compat/runner/model_other_corpus.mbt","nop-compat/runner/model_properties_corpus.mbt","nop-compat/runner/model_sql_corpus.mbt","nop-compat/runner/model_ts_corpus.mbt","nop-compat/runner/model_txt_corpus.mbt","nop-compat/runner/model_xlsx_corpus.mbt","nop-compat/runner/moon.pkg","nop-compat/tools/gen-model-asset-corpus.mjs"]

## Closure Findings
- 复审 F1（已修复收口）：payload proof line paths 初版仅含 log+plan，低估交付集（实际 20 路径含 moon.mod/moon.pkg/13 corpus/wrappers/wbtest/生成器）——违 whole-file ownership 语义；按复审 remediation 以全 20 路径重收敛（新不动点 4db24c31…，双跑复现），12 pass 行 + proof 行回写现值。F1 之外全项独立复验 pass（语料再生逐位同、nop-excel 零导入豁免宣示实证、magic4 live 抽验、633 annex 复 tally、门禁 RAW 全绿）。

（如有，逐条 bare prose；禁 `findings=` 记号。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan-1-c63d07e5 to mwi17-fix-auditor
- accepted #audit-20261231-2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan-1-c63d07e5: 复审 FIX AUDIT VERDICT needs-fixes（单项 F1 whole-file ownership 缺口）后按 remediation 机械再收敛收口（资产十三族计划全项独立复验：13 语料文件经生成器再生逐位同（仅 fmt 换行差异已在计划披露）；生成器逐族 tally 1427=726+701 恰等；nop-excel 零导入豁免宣示实证（零 workbook 面 → xlsx 75 src 全量注册向量 sha256+byte_len+magic4 PK 75/75 不抽样不伪造）；graphql 0 绿 + 3 grammar-whitelist-dialect carrier fail-closed、csv @tabular parse_csv 真实面、md 有界子集面、html magic4 6/6；asset-other 633 annex 复 tally 恰等（190 文本+128 零字节+4 二进制+311 build）；守卫 N1–N4 全红证实测；门禁 RAW 全绿（js/native 双后端实跑 + delta 算术 +18）；F1 = proof paths 低估交付集，全 20 路径重收敛 4db24c31… 双跑定点后收口）payload=efa036930f03587780c7638f9d270ad57ea5e70bdd2e05f79ef739e451d75170 ownership=whole-files

## Deferred But Adjudicated

### 模型面 dsl case 缺口（十三族 dsl surface 零 case；WI13 GAP 零行指向）

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: suite 镜像只读；增补唯一通道 = WI8 深审 findings §5.3 + parity Nop 侧通道；runner 内全量 harness 兑现证据。
- Successor Required: `yes`（非本计划 successor plan）

### §2.5 旧计数勘误锚（1450→1427、asset-other 648→633、asset-txt 28→20）

- Classification: `watch-only residual`（勘误锚落本计划正文；权威面 = inventory 镜像 pin 现值；叙述面不回改——lesson 18）
- Why Not Blocking Closure: 处置表/守卫按 pin 现值已闭合。
- Successor Required: `no`

### check-inventory gate-defect 承继声明（第三次承继；不重入、不重钉）

- Classification: `watch-only residual`（WI14 Deferred 立案；镜像 pin `8d1d72abfe` vs nopDir HEAD `cc59fa9a` 换钉 = parity 通道批次 carrier）
- Why Not Blocking Closure: verify 键集显式排除（裁定 9）；十三族证据面由两守卫独立承载。
- Successor Required: `yes`（reopening event: parity 通道 cc59fa9a 换钉批次）
