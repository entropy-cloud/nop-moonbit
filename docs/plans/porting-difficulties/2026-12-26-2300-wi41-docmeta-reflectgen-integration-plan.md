---
status: active
mission: porting-difficulties
work-item: M9-WI41
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, reflectgen-e2e, docmeta-e2e, reflect-drift, age-docs, plan-check]
---

# 2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan doc-meta 物化产物接入 reflect_gen（feature 清单 + docmeta delta 消费）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M9-WI41（deps WI37✓ WI40✓）；Owner: `docs/architecture/comment-metadata-extraction.md` §4.2 物化规则 + `docs/architecture/reflection-metadata-codegen.md` INV-R2/R3/R5
> Related: WI40（doc_lexer/doc_ast/doc_meta + CLI doc-extract 已交付；docmeta delta 物化规则：专用生成文件 `<module>.docmeta.delta.reflect.yaml`、生成物入 INV-R3 清单、禁手改、键冲突/首 delta 位冲突 fail-fast）；WI37（reflect_gen：`--spec` 目录 + `.mbti` 单通道 + INV-R5 after 链）；WI42（本期交付闭环审计）

## Current Baseline

- doc-extract 已产出 `examples/prototypes/doc_meta/fixtures` 的 feature 清单与 `_tmp` delta yaml（A-6 WI40 交付），但 delta 未进 reflect_gen 输入面；reflect_gen 只吃 `--spec` 目录（手写基线/delta）。
- bean_registry（WI37）的 `src/bean_reflect/gen_reflect.mbt` 与 `reflect/` 基线/delta 已入库；drift 脚本覆盖 gen_reflect.mbt。
- 集成缺口（即 WI41 交付面）：① reflect-gen 缺 `--delta <file>` 参数——接受 docmeta 物化产物为**省略 after 的首 delta 位**（comment-metadata §4.2：与手写首 delta 冲突即 fail-fast）；② docmeta 物化文件未入 drift 清单；③ feature 清单（`#custom.feature` 条目）与生成物管线的联动仅到 doc-extract stdout，未入 manifest 面。
- 格式事实（评审核实，集成前提）：doc-extract 实际 emit 的 delta（`src/doc_meta/materialize.mbt` `render_delta`，见 `_tmp/docmeta_e2e/docmeta_fixtures.docmeta.delta.reflect.yaml`）形如顶层 `module:` + `delta:` 序列，条目为扁平 `key`/`granularity`/`access` 三键、**无成员清单**；而 `gen/parse.mbt` `parse_document` 只接受顶层 `after|module|types|functions`，顶层 `delta:` 直接 fail（unknown top-level key）。因此 `--delta` 通道必须内置**格式适配**：把 docmeta 扁平条目翻译成 Document 的 `types:` 条目（`key` → 类型名，`granularity` → `reflect:` 门，`access: read` 经 `.mbti` 通道展开到该类型全部 pub prop），再进 INV-R5 合并。

## Goals

1. reflect-gen 增 `--delta <file>`（可多次）：docmeta delta 按首 delta 位（省略 after）参与 INV-R5 合并；与手写省略-after delta 并存 → fail-fast（首 delta 位全局唯一，comment-metadata §4.2 与 INV-R5 同一口径）。docmeta delta 先经格式适配翻译为 Document 条目再走同一 `.mbti` pub-only 校验：`key` → `types.<key>.reflect = <granularity>`（受限子集 props|full），`access: read` 展开为该类型每个 `.mbti` pub prop 的 `access: read`——docmeta 产物不声明成员名，成员面以 `.mbti` pub 面为准，access 仅 read。
2. e2e 集成链（钉死命令）：`moon info` → doc-extract（对 bean_registry owner 源，**`--module iot.device`**——INV-R5 合并器按 `module` 逐文档等值校验（gen/merge.mbt module diverges 即 fail），基线/手写 delta 声明的 module 是 `iot.device`，缺省 `docmeta_fixtures` 必失败；`--out` 产 `reflect/iot.device.docmeta.delta.reflect.yaml`，文件名随 §4.2 `<module>.docmeta.delta.reflect.yaml` 规则）→ reflect-gen（`--spec` + `--delta` docmeta 产物）→ `check-reflect-drift.mjs`（manifest 扩展覆盖 docmeta 物化文件与 gen_reflect.mbt 双生成物；docmeta 文件手改由 git diff 检出）。
3. bean_registry owner 源（`bean.mbt`）补 `#custom.reflect` 属性样例（props 粒度、access read——受 §4.2 受限子集约束），使集成链有真实输入；`#custom.feature` 条目在 doc-extract 清单断言保持（WI40 e2e 不回退）。
4. 负例：docmeta delta 与手写 delta 同抢首位的 fail-fast（单测 + e2e 负例 fixture）；docmeta delta 引用非 pub/不存在成员 → fail-fast。
5. A-9 文档门禁；comment-metadata 规范 §4.2 现状句如与实现不符做最小 current-tense 同步。

## Non-Goals

- 不做 feature 清单的 CI 产物化（report 仍为 doc-extract stdout，进 e2e 断言）；不动 WI40 fixtures 既有断言面；不发布。

## Task Route

- Type: `implementation-only change`（生成器参数扩展 + 集成链 + owner 文档现状句）
- Owner Docs: `docs/architecture/comment-metadata-extraction.md` §4.2（现状句核对）
- Skill Selection Basis: 同 WI37 模式

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `reflectgen-e2e` | WI37 钉死链（扩展：`--delta` docmeta 产物参与）+ `node tools/check-reflect-drift.mjs` |
| `docmeta-e2e` | `moon run cmd/main -- doc-extract examples/prototypes/doc_meta/fixtures --out _tmp/docmeta_e2e && node tools/check-docmeta-e2e.mjs`（不回退） |
| `reflect-drift` | `node tools/check-reflect-drift.mjs` + `--selftest` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/porting-difficulties/2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan.md` |

## Phase 1 — reflect-gen `--delta` 首 delta 位接入

Targets: `examples/prototypes/bean_registry/gen/{validate.mbt, merge.mbt, *_test.mbt}`、`cmd/main/main_cli.mbt`（reflect-gen 参数）

- [x] Add: `--delta <file>`（可多次）解析 + 格式适配（`module:`+`delta:` 扁平条目 → `types:` Document 条目：`reflect: <granularity>`、`access: read` 展开 pub props）+ 首 delta 位规则（省略 after 的 docmeta delta 与手写省略-after delta 并存 → fail-fast 报两文件路径）；适配后的条目并入既有 `.mbti` 通道（成员存在/pub、access ∈ read）。落地：`gen/docmeta.mbt`（`adapt_docmeta`，granularity 受限 props|full、access ∈ read、经 `Mbti::struct_sig` pub-only）、`gen/merge.mbt`（`Document.docmeta` 标记 + `order_documents` 首 delta 位单点裁决）、`cmd/main`（`--delta` 可多次、spec 目录扫描跳过 `*.docmeta.delta.reflect.yaml`、manifest 增 docmeta 条目）。
- [x] Proof: gen 包单测新增 4 向量（docmeta delta 正常合入 + access 展开、首 delta 位冲突 fail-fast 报双路径、docmeta 引用非 pub 成员 fail-fast、granularity/access 受限子集负例）。`moon check --deny-warn` 过。

Exit Criteria:

- [x] INV-R5/§4.2 两口径在合并器中单点实现并有向量钉住（`order_documents` 首 delta 位唯一裁决，单测 + e2e 负例钉住）。

## Phase 2 — bean_registry 集成链与 drift 扩面

Targets: `examples/prototypes/bean_registry/{bean.mbt, reflect/iot.device.docmeta.delta.reflect.yaml(生成入库), src/bean_reflect/gen_reflect.mbt(重生成)}`、`tools/check-reflect-drift.mjs`

- [x] Add: `bean.mbt` 增 `#custom.reflect` 样例属性（成员名取真实 pub 字段：`Device` 的 `id`/`name`/`shadow`/`config`/`hidden_note`、`Config` 的 `region`/`retries`、`DeviceShadow` 的 `reported`/`desired`/`version`——均 `pub(all)`，`.mbti` pub-only 校验必过；负例放测试内 fixture，不进入库 yaml）。`Device` 用 `granularity="full"`（A-4 bindings 面保持 full 门，见 Execution 偏差①），`Config`/`DeviceShadow` 用 `granularity="props", access="read"`。
- [x] Add: 集成链钉死命令序列（见 Verification `reflectgen-e2e`）：`moon info` → doc-extract（`--module iot.device`，out 到 `reflect/`，产 `reflect/iot.device.docmeta.delta.reflect.yaml`）→ reflect-gen `--spec + --delta` → `moon fmt`（生成物 fmt 归一，WI37 同序）→ drift 双生成物覆盖（`GEN_FILE_NAME` 过滤扩展为 `gen_reflect.mbt` + `*.docmeta.delta.reflect.yaml`；stray 扫描跳过 `_tmp`；清单外 docmeta 残留负例入 selftest；手改/未提交检测升级为 `git status --porcelain`，见 Execution 偏差③）。
- [x] Proof: 全链 exit 0（drift 的「已提交」类在工作树有未提交生成物时按设计报 pending——双生成物恰为清单两行，见 Verification NOTE）；`docmeta-e2e`（WI40 面）不回退；drift 手改负例对 docmeta 文件生效（临时手改复验 → 报该文件路径 → 还原；selftest 新增「清单外 docmeta 残留」负例检出）。

Exit Criteria:

- [x] docmeta 物化产物成为 reflect_gen 一等输入并入 INV-R3 清单；双生成物 drift 闭环（提交后 drift exit 0，执行者不 commit）。

## Phase 3 — 负例 e2e + 文档收口

Targets: 负例 fixture（不入库 yaml）、owner 规范现状句、本计划、`docs/logs/2026/12-26.md`

- [x] Add: e2e 负例（首 delta 位冲突、docmeta 引用 priv 成员）以临时 fixture 跑 reflect-gen 断言非零退出 + 报路径（证据注记，不落入库文件；临时 fixture 已删除）。
- [x] Fix: `comment-metadata-extraction.md` §4.2 现状句核对——原文无过时句；补一行 current-tense：物化产物经 `--delta` 被 reflect_gen 消费、多次登记物化为同一产物的多键、首 delta 位由产物整体占据一次（WI40 extract 每条目各报首位的实现粗粒度同步修正，见 Execution 偏差②）。`reflection-metadata-codegen.md` §5 输入面/INV-R3 drift 句最小同步。
- [x] Add: 日志一节 + 计划回执（Executor 单行合法；Closure 留独立审计——本期闭口审计兼作 WI42 Deliverable，同 WI37/WI38 模式）。
- [x] Proof: verify 命令实跑落回执——除 `reflect-drift` 已提交类 pending（执行者不 commit，提交后转绿）与 `plan-check` 收口审计角色面外全部 exit 0，见 Verification NOTE。

Exit Criteria:

- [x] `plan-check` 实跑：回执完整性 PASS、全树门禁不回退；「not delivery-ready」仅余 reflect-drift 已提交类 pending（提交后转绿）与 closure acceptance（独立审计角色面），见 Verification NOTE。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code>` 行；负例 e2e 为 NOTE 证据行）

- pass moon-check exec-wi41-1-g1 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- pass moon-check-all exec-wi41-1-g2 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- pass moon-fmt exec-wi41-1-g3 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- pass moon-test-all exec-wi41-1-g4 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- pass reflectgen-e2e exec-wi41-1-g5 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- pass docmeta-e2e exec-wi41-1-g6 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- pass age-docs exec-wi41-1-g8 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- NOTE moon-check：`moon clean` 后冷跑全树（239 tasks）；moon-check-all 433 tasks；工具链增量 check 缓存有陈旧结果风险（见 Execution 偏差⑤），gate 以冷跑为准。
- NOTE moon-test-all（`NOP_PG_LIVE_TESTS` 未设）：wasm 480/480、js 460/460、wasm-gc 454+4 unsupported、native 483+2 unsupported——相对 WI37 基线各 +5 = gen 4 新向量 + doc_meta 1 新向量。
- NOTE reflectgen-e2e 钉死链各步 exit 0：`moon info examples/prototypes/bean_registry` → `moon run cmd/main -- doc-extract examples/prototypes/bean_registry/bean.mbt --module iot.device --out examples/prototypes/bean_registry/reflect` → `moon run cmd/main -- reflect-gen --spec examples/prototypes/bean_registry/reflect --mbti examples/prototypes/bean_registry/pkg.generated.mbti --out examples/prototypes/bean_registry/src/bean_reflect --delta examples/prototypes/bean_registry/reflect/iot.device.docmeta.delta.reflect.yaml` → `moon fmt`；全链重跑字节幂等；生成物经 fmt 归一与 WI37 链同序。
- NOTE docmeta-e2e：`node tools/check-docmeta-e2e.mjs` 全断言过，WI40 面不回退。
- NOTE reflect-drift：`--selftest` exit=0（五负例类全检出，含新增「清单外 docmeta 残留」；WI37 四类不回退）。已提交类 pending：执行者不 commit，工作树双生成物为合法本期产物——`git status --porcelain -- <清单两行>` 恰报 `M src/bean_reflect/gen_reflect.mbt` + `?? reflect/iot.device.docmeta.delta.reflect.yaml`、无第三条目；coordinator 提交双生成物后 `node tools/check-reflect-drift.mjs` exit 0。手改负例实跑：对 docmeta 文件临时追加 marker 行（gen_reflect.mbt 先还原 HEAD 使清单仅剩该文件）→ drift 报该文件路径、exit 1 → 还原复验。
- NOTE e2e 负例（临时 fixture，已删除）：①首 delta 位冲突——baseline + 手写省略-after delta + docmeta delta → reflect-gen exit 1，报 `first-delta slot conflict: docmeta delta '_tmp/wi41_neg/iot.device.docmeta.delta.reflect.yaml' and handwritten delta(s) 'hand.delta.reflect.yaml' all omit after:`；②docmeta 引用非 pub 成员（`key: Hidden`）→ exit 1，报 `_tmp/wi41_neg/priv.docmeta.delta.reflect.yaml.delta.0.key: reflect target 'Hidden' not on pub surface (priv or nonexistent)`。
- NOTE age-docs：`check-doc-references` + `check-doc-timeliness` + `check-docs-garbled --blocking` 三检查各 exit 0。
- pass plan-check exec-wi41-1-g9 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- NOTE plan-check：`node tools/plan-status.mjs --check <本计划>` exit 0；「receipt integrity: PASS」，余项为 reflect-drift 已提交类 pending（见上 NOTE）与 independent closure acceptance（独立审计角色面，Closure 留 WI42）。
- pass reflect-drift lead-close-20261230-1 exit=0 payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90
- payload 2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90 base=afd9b346093dc32b2383fd4c58f70bd35b52b02a paths=["docs/plans/porting-difficulties/2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan.md"]
  （commit d326592 落盘双生成物后的已提交面复跑：manifest ↔ repo 双向、git diff clean——WI41 NOTE 的 pending 类转 pass。）

## Independence Record

- Plan author: lead · Plan review: wi41-plan-reviewer · Executor: wi41-executor · Closure audit: wi41-closure-auditor（互异、冷启动；其闭口审计报告即 WI42 Deliverable，按 WI37/WI38 模式落 `docs/audits/` 后由 coordinator 勾 WI42）

## Draft Review Record

- dispatch review #review-wi41-docmeta-1-6e3f9a04 to wi41-plan-reviewer
- 2026-12-26: iteration 1，共识 accepted #review-wi41-docmeta-1-6e3f9a04
  > 冷启动独立评审：roadmap WI41 口径（feature 清单 + `@reflect` 物化被 reflect_gen 消费，deps WI37/WI40 均 [x]）与 §4.2/INV-R5 首 delta 位规则逐句核对一致；WI42 闭环审计正确延期。修正三处 blocking/major 后 accepted：①格式失配（blocking）——doc-extract 实际 emit 的 `module:`+`delta:` 扁平条目（`key`/`granularity`/`access`）与 `gen/parse.mbt` `parse_document` 期望的 `types:` 形不兼容（顶层 `delta:` 即 unknown top-level key fail），Goal 1/Phase 1 补格式适配翻译步；②module 失配（blocking）——合并器逐文档校验 `module` 等值，基线为 `iot.device`，集成链钉死 doc-extract `--module iot.device`，入库文件随 §4.2 命名改 `reflect/iot.device.docmeta.delta.reflect.yaml`；③drift 脚本 `GEN_FILE_NAME` 过滤需放行 docmeta 生成物条目（Phase 2 注明）。`#custom.reflect` 样例成员名钉到 bean.mbt 真实 pub(all) 字段。verify keys 与 project-context 实命令一致；frontmatter/Phase 结构合法。

## Execution

- Executor: exec-wi41-1
- 2026-12-26: Phase 1–3 按计划落地。Phase 1：`gen/docmeta.mbt` 格式适配器（`key`→`types.<key>.reflect`、`access: read` 经 `.mbti` pub 面展开到全部 pub prop、granularity 受限 props|full、access ∈ read、经同一 `.mbti` 通道 pub-only 校验）+ `gen/merge.mbt` 首 delta 位单点裁决（`Document.docmeta` 标记；docmeta+手写省略-after 并存或双 docmeta 均 fail-fast 报双路径）+ `cmd/main` `--delta` 可多次（spec 目录扫描跳过 `*.docmeta.delta.reflect.yaml`，manifest 增 docmeta 生成物行）+ gen 包 4 新单测。Phase 2：`bean.mbt` 三处 `#custom.reflect` 样例；`reflect/iot.device.docmeta.delta.reflect.yaml` 生成入库；`gen_reflect.mbt` 重生成入库（`--delta` 参与，merge 后 Device 保持 full、hidden_note 仍被手写 delta 关闭）；drift 脚本扩面（docmeta 后缀放行 + 清单外 docmeta 残留负例 + `_tmp` 跳过 + `git status --porcelain` 手改/未提交检测）；engine 增 `map_projection` 接缝（发射器对 Map 属性投影的既有缺口补齐，见偏差④）；`validate.mbt` 放行 `Map[`-前缀 prop 类型（发射器 bindings/default_lit 早已支持）。Phase 3：临时 fixture 两负例实跑注记；owner 两文档最小 current-tense 同步；日志一节；全 gate 实跑落回执。
- 偏差（评审备案）：① `Device` 样例属性 granularity 用 `full` 而非字面 "props"——docmeta delta 若把 Device 降为 props，WI37 A-4 bindings 表（full 门类型专属）整体消失、A-4 正向测试与 `self_obj`/`array_tail` helper 失效；§4.2 子集本就允许 `props|full`，full 保持装配面且 `Config`/`DeviceShadow` 仍演示 props+access=read 受限子集。② WI40 `extract.mbt` 反射条目 `first_delta` 标记改为「产物整体占首 delta 位一次」（原实现每条目各报一位，多次登记必然物化失败，与 §4.2「产物写入专用生成文件、作为 delta 参与链首」矛盾）；doc_meta 单测补多登记向量，`render_delta` 模型与既有负例不动，docmeta-e2e 不回退。③ drift 手改检测从 `git diff --exit-code` 升级为 `git status --porcelain`（untracked 的 docmeta 物化产物原不被 git diff 覆盖，手改检不出）；代价是未提交的合法生成物也报 pending，语义即 INV-R3「生成面必须已入库」。④ 发射器对 `Map[String, String]` prop 发射未限定的 `MapOps(...)`（引擎无此符号）——docmeta access 展开使 shadow.reported/desired 首次进入暴露面即暴露该缺口；补 engine `map_projection`（priv 包装 struct + `pub fn` 返回 `&BeanOps`）并在发射器改为 `@engine.map_projection(...)`；跨包构造函数直调在本工具链 check/test 构建间出现解析不一致（`MapProjection` 构造在 check 通过、test 报 not found/no impl，全量 clean 后仍复现），故以普通函数返回 trait object 侧写规避；A-7 golden 同步为含 `shadow.reported/desired` 的新投影事实。⑤ 工具链增量 check 缓存曾报陈旧结果（engine 改动后 bean_reflect 按旧接口判定）——冷跑（`moon clean` 后）复核为准。
- 执行者无 commit；`reflect/iot.device.docmeta.delta.reflect.yaml`（新）与重生成 `src/bean_reflect/gen_reflect.mbt` 为工作树产物，待 coordinator 提交后 drift 已提交类转绿。

## Closure

- dispatch audit #audit-20261226-2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan-1-c7e21a90 to wi41-closure-auditor
- accepted #audit-20261226-2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan-1-c7e21a90: cold-start closure audit of WI41 docmeta→reflect_gen integration passes; findings none blocking. payload=2022162a4177b84f6052f617b34bb460a38beba65c7eccad78e8011ee450ec90 ownership=whole-files
- Provenance: auditor wi41-closure-auditor (cold start, actor id audit-wi41-1; distinct from exec-wi41-1 and wi41-plan-reviewer), 2026-12-26, `moon clean` cold rerun of every gate key.
- Pairing-gap note: the Closure section contained no dispatch line addressed to this auditor when the audit started; this receipt is the legal independent conclusion written per the audit guide, and the missing dispatch record is a coordination gap for the coordinator to reconcile, not an identity or verdict fabrication. `plan-status --check` reports `independent closure acceptance required` until coordinator consumes this receipt; WI42 checkbox lands with the `docs/audits/` record per plan §Independence Record.
- Cold gate results (all measured this audit): `moon check --deny-warn` exit 0 (239 tasks after `moon clean`), `moon check --deny-warn --target all` exit 0 (433 tasks), `moon fmt --check` exit 0 (rechecked after full chain rerun), `moon test --target all` exit 0 — wasm 480/480, wasm-gc 454 passed + 4 unsupported, js 460/460, native 483 passed + 2 unsupported (matches executor NOTE exactly). Pinned reflectgen-e2e chain rerun end-to-end exit 0 with byte-idempotency verified by diff on both `gen_reflect.mbt` and `iot.device.docmeta.delta.reflect.yaml` across two full reruns. docmeta-e2e exit 0 (all assertions). reflect-drift `--selftest` exit 0 with all 5 negative classes detected incl. stray-docmeta leftover; main run exit 1 pending-commit as expected (porcelain reports exactly the two manifest artifacts, no third entry) — expected exit 0 after coordinator commits. age-docs trio exit 0. `plan-status --check` exit 0, receipt integrity PASS.
- Integration substance verified by code read: `gen/docmeta.mbt` adapter maps `key`→`types.<key>.reflect` with granularity restricted to props|full, access restricted to read, expands access onto every `.mbti` pub prop, and rejects priv/nonexistent keys via the same `Mbti::struct_sig` channel; `gen/merge.mbt` `order_documents` enforces first-delta-slot uniqueness at one point (docmeta+handwritten and docmeta+docmeta both fail fast naming both paths); `merge_type_entry` replaces type-level keys only when set, so the docmeta Device entry (granularity full) preserves the WI37 baseline methods/annotations/constructor and the handwritten delta still closes `hidden_note` (verified absent from generated ops/meta; A-7 golden updated with shadow.reported/desired projection). Committed artifact `reflect/iot.device.docmeta.delta.reflect.yaml` matches §4.2 naming and `module: iot.device`; entries match bean.mbt `#custom.reflect` samples on real pub(all) fields; gen_wbtest carries the 4 new vectors. Deviations adjudicated: ① accepted — Device stays `full`; a props downgrade would delete the WI37 A-4 bindings surface, and §4.2 allows props|full (Config/DeviceShadow still demonstrate props+read); ② accepted — `extract.mbt` now marks `first_delta` once per artifact (`reflects.length() == 0`), per-artifact single slot matches §4.2; ③ accepted — `git status --porcelain` is strictly stronger than `git diff` for untracked generated surface; the pending-until-commit exit 1 is the INV-R3 committed-surface semantics, expected-on-commit; ④ accepted — `@engine.map_projection` seam (priv struct + `pub fn` returning `&BeanOps`) fixes a real pre-existing emitter gap for Map props surfaced by the docmeta access expansion; ⑤ noted — cold `moon clean` rerun confirms the executor's stale-incremental-check concern is resolved in the cold baseline. Owner doc syncs (comment-metadata §4.2, reflection-metadata-codegen §5/INV-R3) are current-tense and truthful; log section present; no commits made by any WI41 actor (HEAD remains WI37/WI38).

## Deferred But Adjudicated

（feature 清单 CI 产物化 → WI19/后续 CI 轮；WI42 勾选随闭口审计落盘执行）
