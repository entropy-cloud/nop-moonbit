---
status: active
mission: nop-model-compat
work-item: WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, ci-report, age-docs, plan-check]
---

# 2026-12-29-8200-wi2-model-orm-closure-plan 162 个内置 *.orm.xml 及引用资源闭包全量加载/校验/默认值语义对账

> Source: `docs/roadmaps/nop-model-compat-roadmap.md` WI2；Owner: `docs/architecture/nop-compatibility-scope.md` §4.5（内置模型全量强制输入）+ `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps WI1 ✓（清单/哈希守卫/49 family harness 已交付）+ parity WI1 ✓；Deliverable：ORM 模型闭包加载/校验/默认值语义对账证据。**闭包口径按 inventory `caliber` 声明——清单只含静态一跳引用边（`x:extends`+`dict`），传递闭包由加载器在 booted VFS 上下文按生产语义 record/verify 时解析；`_vfs/_delta` 覆盖与 `_vfs` 测试夹具按「内置」边界纳入；现有 173 个 `cli:db-migration` case 只承载 gen-migration 投影，`dsl:orm` 全量语义由本 WI 承载（裁决见 Closed Adjudication ⑤——本 WI 交付模型侧全量加载/校验，套件侧 dsl:orm case 缺口登记 WI13、record/扩容 carrier=parity-wi4，两者命名不冲突并行成立）。**

## Current Baseline

- moon.work 62 members；model WI1 ✓（model_inventory_data.mbt 处置表：orm 162=82 src+80 build 副本；哈希守卫 5511 src 子集）；runner adapter ✓；dsl WI3 xdef 校验契约 ✓；WI4 delta 合并语义 ✓（x:extends/base 解析在位）；orm WI1 模型语义（enc 八规则/domain sync）✓；ORM 面已有 nop-orm-model（WI2 db-schema DDL 消费的 diff_models 面）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：162 个 `*.orm.xml`（src 侧 82 可检出 + build 副本 80；裁决见 Closed Adjudication ②）；引用闭包边 xdef/xmeta/dict/常量/继承/Delta；默认值语义（ORM 模型 `*` 默认属性族）。
- 宿主资源：nopDir=../nop-entropy-wt/nop-entropy-master（READ-ONLY，11008 全量在盘）。

## Closed Adjudication（评审实测钉定）

探针基线（评审者 2026-12-29 实测）：nopDir=../nop-entropy-wt/nop-entropy-master READ-ONLY，HEAD=`4d7034d0`；inventory pin `5b0e96ca…` orm family=162 项（82 非 build + 80 build）实测核符；一跳边实测：98/162 项携带 `referencedEdges`，边型计 `dict`×278 + `extends`×64；`_delta` orm 项 12 条（含 src/test delta 覆盖）在盘。

1. **162 项实相与配对口径**：162 = 82 非 build（src/main + src/test `_vfs` 夹具 + `nop-runner/nop-cli/demo/_vfs`）+ 80 build 副本（target/classes + target/test-classes）。relPath 不唯一（76 relPaths，如 `nop/test/orm/app.orm.xml` 被 5 个 module 各持异文异 sha）——**配对必须按 inventory 逐 path 项，不得按 relPath 聚合**。
2. **build-80 背书机制 = 逐项同 sha 配对背书（endorsement-by-pairing）**：对每个 build 项取其 src 侧对应路径（`/target/classes/`↔`/src/main/resources/`、`/target/test-classes/`↔`/src/test/resources/`），以**执行时在盘实测 sha256**（不信任 pin 文本）判等：配对且同 sha → 该项计为 validated（不重算语义结果）；无对应 src 项或 sha 不等 → fail-closed。实测现况 80/80 配对同 sha。此机制与 parity WI3 不重算裁决不冲突：该裁决禁的是 5497 构建副本语义校验重算（由 parity-wi4 重钉承载），哈希配对是新的守卫证据而非 parity 重算；162/162 由此闭合，无静默漏项。
3. **闭包口径**（照录 roadmap WI2 行，实测锚定）：inventory 清单只载静态一跳边（`x:extends`+`dict`，见探针计数）；传递闭包（xdef/xmeta/常量/Delta 继承）由加载器在 booted VFS 上下文按生产语义解析并 record/verify；`_vfs/_delta` 覆盖与 `_vfs` 测试夹具（src/test、target/test-classes）按 inventory `caliber.builtinBoundary` 全部纳入，不排除测试夹具。
4. **默认值语义对账形状**：逐实体/逐属性从 xdef 校验通过的 ORM 模型抽取默认值语义面（列默认值与 `*` 默认属性族），与 orm WI1 已交付模型语义面（enc 八规则/domain/映射）同形 record/verify；不执行数据库、不做实体运行时读写语义（orm 各 WI 边界）。
5. **dsl:orm 缺口行边界裁决**：本 WI 交付**模型侧**全量加载/校验/默认值对账证据（本仓 harness + 守卫）；173 个 `cli:db-migration` case 继续只承载 gen-migration 投影；套件侧 `dsl:orm` case 缺口按 roadmap 登记 WI13，record/扩容唯一 carrier=parity-wi4（nop-parity-acceptance WI4/WI6 Nop 侧通道）。两载体命名不冲突（模型侧=本 WI，套件侧=parity-wi4）并行成立；本 WI 不得宣称套件侧 dsl:orm 已覆盖。
6. **fail-closed 计数**：守卫断言 orm 闭包计数恰为 162（EXPECTED_ORM_COUNT=162），82 项全量加载/校验、80 项逐项配对背书、162/162 零静默漏项；未知引用边/解析失败/配对缺失一律 fail-closed，不降级为 skip。
7. **排除项**：Non-Goals 照录——数据库层验收（db-schema WI6）、gen-migration 投影、Nop 侧构建/语义重算（parity-wi4）、模型实体语义深验（orm 各 WI）。
8. **effort bound**：单工作项、两阶段、单一证据面（runner/tools 守卫 + 证据测试 + 文档同步），不扩面到其他 family。

## Goals

- 增量落位（评审定 runner/suite 证据侧 + 模型加载面）：
  - 162 项逐项加载→xdef 校验→引用闭包解析（一跳静态边 per caliber）→默认值语义对账：src 82 全量（零采样，§4.5）；build 80 侧裁决（重算禁令 vs 背书）。
  - 加载器在 booted VFS 上下文按生产语义解析传递闭包并 record/verify。
  - 默认值语义对账面（对齐 orm WI1 enc/domain 已交付面）。
  - 证据：全量加载/校验向量化 + 计数守卫（162 闭合、零静默漏项 fail-closed）。
- 发布要件：INV/README 更新、mbti（如涉）；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 数据库层验收（db-schema WI6）；gen-migration 投影（已有 173 case 承载）；Nop 侧构建；模型实体语义深验超闭包/默认值范围（orm 各 WI）。

## Task Route

- Type: `implementation`（闭包加载/校验对账 harness 扩展）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && moon test --target all` |
| `moon-info` | `cd nop-compat/runner && moon info` |
| `ci-report` | `bash tools/ci-report.sh` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-29-8200-wi2-model-orm-closure-plan.md` |

## Phase 1 — 闭包对账 + 全树验证

Targets: `nop-compat/runner/**`（如涉）, `nop-compat/tools/**`, owner doc 状态同步, 本计划

- [x] Add: 162 项闭包加载/校验/默认值对账 harness 扩展 + 计数守卫 + 证据测试 + README 同步。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`ci-report` exit 0；新守卫 exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 闭包对账就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（逐项抽复核+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nmod2-1-1 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass moon-check-all exec-nmod2-1-2 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass moon-fmt exec-nmod2-1-3 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass moon-test-all exec-nmod2-1-4 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass moon-test-member exec-nmod2-1-5 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass ci-report exec-nmod2-1-6 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass moon-info exec-nmod2-1-7 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass age-docs exec-nmod2-1-8 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass check-plan-receipt-format exec-nmod2-1-9 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass plan-check exec-nmod2-1-10 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass guard-tools exec-nmod2-1-11 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- pass check-log-order exec-nmod2-1-12 exit=0 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1
- payload 6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1 base=d14b4b8e87afe9fbb12705bced58531b6e46c5cb paths=["docs/architecture/nop-compatibility-scope.md","docs/logs/2026/12-29.md","docs/plans/nop-model-compat/2026-12-29-8200-wi2-model-orm-closure-plan.md","nop-compat/runner/README.md","nop-compat/runner/model_orm_closure.mbt","nop-compat/runner/model_orm_closure_data.mbt","nop-compat/runner/model_orm_closure_tests.mbt","nop-compat/tools/README.md","nop-compat/tools/check-orm-closure.mjs","nop-compat/tools/orm-closure-guards.test.mjs"]

## Independence Record

- Plan author: lead · Plan review: nmod2-plan-reviewer · Executor: nmod2-executor · 复审: nmod2-reverifier · Closure audit: nmod2-closure-auditor（互异、冷启动；与 nmod1/norm3/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-2026-12-29-8200-wi2-model-orm-closure-plan-1-8f4a2c31 to nmod2-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-2026-12-29-8200-wi2-model-orm-closure-plan-1-8f4a2c31
  （冷启动独立评审，实测 nopDir HEAD=`4d7034d0` + inventory pin 亲核：①162=82 非 build（src/main+src/test 夹具+nop-cli demo `_vfs`）+80 build；relPath 仅 76 且跨 module 异文（`nop/test/orm/app.orm.xml` 5 持有者异 sha）→ 配对口径钉逐 path 项；②build-80 裁决=逐项同 sha 配对背书（`target/classes`↔`src/main/resources`、`target/test-classes`↔`src/test/resources`，执行时在盘实测 sha，不信任 pin 文本），实测 80/80 同 sha，与 parity WI3 不重算裁决不冲突（哈希守卫≠语义重算），162/162 无静默漏项闭合；③闭包口径照录 roadmap WI2 行并实测锚定（98/162 项带一跳边，dict×278+extends×64；传递闭包 booted VFS record/verify；`_vfs/_delta`+测试夹具按 `caliber.builtinBoundary` 全纳入，_delta orm 12 条在盘）；④默认值对账形状钉为逐实体/属性抽取+与 orm WI1 enc/domain 面同形 record/verify、不执行数据库；⑤dsl:orm 边界裁决=模型侧本 WI/套件侧缺口登记 WI13+carrier=parity-wi4，命名不冲突并行，本 WI 不宣称套件侧覆盖；⑥fail-closed EXPECTED_ORM_COUNT=162+未知边/解析失败/配对缺失不降级；⑦⑧排除与 effort bound（单工作项两阶段单证据面）核成立。评审就地修正：frontmatter `verify` 补 `ci-report`（Proof 行已引用而键缺失，WI1 先例）；prereqs 表补 `moon-info` 行（frontmatter 列名存在而表无定义，占位禁令）；Mission 内两处未决问句改引 Closed Adjudication ②/⑤；`## Verification` 占位注记保留原位；keys `nmod2-*` 与 nmod1/norm3/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异已核。）

## Execution

- Executor: nmod2-executor

2026-12-29（nmod2-executor，冷启动执行）：

- **tools 实盘守卫（裁决①②③④⑥主面）**：新增 `nop-compat/tools/check-orm-closure.mjs`（nopDir READ-ONLY，实跑 exit 0）——①inventory orm 族逐 path 项计数恰 162（EXPECTED_ORM_COUNT fail-closed）、src/build=82/80、`_delta` orm 12、一跳边清单重数断言 dict×278+extends×64/98（裁决①③探针亲核）；②**build-80 endorsement-by-pairing**：`/target/classes/`↔`/src/main/resources/`（47）、`/target/test-classes/`↔`/src/test/resources/`（33）逐 path 项**执行时在盘 sha256 判等**（不信任 pin 文本），配对且同 sha 计 validated、不重算语义（parity WI3 不重算裁决不冲突——哈希配对是新守卫证据），实测 80/80 同 sha，无对应/异 sha=exit 1；③src-82 全量加载：严格 XML 结构解析（根 `<orm>`）+ `x:schema` 挂载契约校验（dsl WI3 xdef 契约面 `/nop/schema/orm/orm.xdef` 挂载，extends-base 碎片经继承链承 schema=XDslExtender.buildSource:257-260 生产语义）+ **booted VFS**（逐 module 分层挂载——relPath 非唯一（76 distinct/162 项）故同 relPath 异 module=异资源；`_delta` 全局覆盖 shadow base；跨层确定性回退）传递闭包解析：x:extends 相对目录解析+`super`={currentPath} super 命名空间语义（XDslExtender.java:283-290）、`xdef:default-extends` 缺资源忽略面（XDefinition.java:71-75 `nop.xdef.ignore-unknown-default-extends`）、template/lint 夹具投影载体分区（codegen 模板与 lint 负例夹具不经运行时加载器，引用边记 projection refs 不 fail-closed）、`ext:dict`(269)/`obj:`(0)/枚举类名(0) 字典码面分区、静态 dict 资源解析 `dict/<ref>.dict.{yaml,xml,json}`；未解析引用 exit 1 无 skip 降级；④默认值语义对账面：逐实体 `*Prop` 默认属性族 + 列 `default=` 抽取（无 DB 执行、无实体运行时读写，orm WI 边界）；⑤`--emit-mbt` 再生 runner 数据单载体（regen 逐字节稳定实测）。
- **runner 数据面 + typed 对账面 + 守卫测试（全内联 fixture 零宿主读取）**：新增三文件于 `nop-compat/runner/`——`model_orm_closure_data.mbt`（GENERATED，`nop-compat-orm-closure/1` 内嵌 JSON 单载体）、`model_orm_closure.mbt`（`parse_orm_closure` 封闭校验：schema/162 语料闭包/ormTotal=src+build/**pairedEndorsed=buildTotal**（裁决②配对缺口 fail-closed）/一跳边 278+64/98 钉定（裁决③）/unresolved=0+srcCovered=82 无静默漏项（裁决⑥，无 skip 降级）/xdef 挂载契约面非空/模块面字典序唯一求和闭包；`orm_closure_check` 守卫入口 ci-report 链可达）、`model_orm_closure_tests.mbt` 14 例（spot 计数钉定+全负例族）。runner README 模块表同步 3 行、tools README 2 行、owner doc `nop-compatibility-scope.md` §4.5 增 ORM 证据面行（含裁决⑤边界声明：模型侧证据不构成套件侧 dsl:orm 覆盖，缺口 carrier=parity-wi4）。
- **162 项闭包对账表（实测，裁决①-⑥全覆盖）**：

| 面 | 实测 | 裁决 |
| --- | --- | --- |
| orm inventory 总数 | 162 = 82 src + 80 build（ EXPECTED_ORM_COUNT fail-closed） | ①⑥ |
| src 侧拆分 | src/main 48 + src/test 夹具 33 + `nop-runner/nop-cli/demo/_vfs` 1 | ①③ |
| build 侧拆分 | target/classes 47 + target/test-classes 33，80/80 在盘同 sha 配对背书 | ② |
| relPath 唯一性 | 162 项仅 76 distinct relPath（逐 path 项配对，不聚合） | ① |
| `_delta` orm | 12（src 6 + build 6，覆盖与夹具全纳入） | ③ |
| 一跳静态边 | dict×278 + extends×64，98 项携带（清单重数断言 fail-closed） | ③ |
| 传递闭包解析 | extends 已解析 26 + super×12、静态 dict 0、`ext:dict` 码面 269、delta 覆盖应用 12、template 载体 1（projection refs 1）、lint 夹具 4、继承链承 schema 5、**unresolved 0**、modelsParsed 112/遍历闭包 srcCovered 82/82 | ③⑥ |
| xdef 契约挂载 | `/nop/schema/orm/orm.xdef`（唯一，全部 82 项 schema 可达；default-extends 缺资源=生产忽略面） | ③ |
| 默认值面 | entities 349、带默认属性实体 202、`*Prop` 槽 9（createTime/creater/updateTime/updater/version/deleteFlag/deleteVersion/shard/tenant Prop）、列 default 0；28 module 分面求和闭包 | ④ |
| 零静默漏项 | 162/162 闭合（82 全量校验 + 80 配对背书），无 skip 降级 | ⑥ |

- **边界裁决落位（⑤⑦⑧）**：本 WI 仅交付模型侧加载/校验/默认值对账证据（runner/tools harness），不宣称套件侧 dsl:orm 覆盖（README/owner doc 行明示，缺口登记 WI13、record carrier=parity-wi4）；排除面未触碰（db-schema/gen-migration/Nop 构建/实体语义深验）；单工作项单证据面，未扩族。
- **验证（实跑）**：见下方 Verification 行；RAW 尾行（`moon test --target all | tail` 口径）——全树 wasm `Total tests: 2132, passed: 2132, failed: 0.` · wasm-gc `Total tests: 2093, passed: 2089, failed: 0, unsupported: 4.` · js `Total tests: 2095, passed: 2095, failed: 0.` · native `Total tests: 2137, passed: 2135, failed: 0, unsupported: 2.`（对基线 2118/2079=2075+4/2081/2123=2121+2 全树均匀 +14 = 本 WI runner 14 例，零回退；本轮无并行执行者）；成员级 `cd nop-compat/runner` 四后端各 141=127+14 全绿；`node tools/check-test-counts.mjs 2132,2093,2095,2137` exit 0；新守卫实跑 exit 0（`check-orm-closure.mjs` 162/162 闭合 + `orm-closure-guards.test.mjs` 9/9 + WI1 守卫复跑 `reconcile-model-families.mjs`/`check-model-hashes.mjs` exit 0）；`ci-report` exit 0（pass=0 fail=0 not-run=220 error=0 aggregate=not-run，套件语料零触碰）；`moon info` mbti 再生（gitignore 生成物，零 tracked diff）；偏差：①一跳边 `dict` 边在本语料全部为 `ext:dict=` 码面属性行（静态 dict 资源引用 0），计数与裁决探针一致、分区面如实记录；②plan-status executor 识别提示为已知文本形态注记（read-only proof gate，非身份认证）。


- 2026-12-29：复审 pass #reverify-nmod2-reverifier-1-e31ee16e（nmod2-reverifier 冷启动独立，零编辑）：裁决①-⑧逐项亲核（162=82+80 recount 亲测；**80/80 全量逐 path 实盘 sha 配对背书非抽样**，app.orm.xml 亲测 7 path 项/4 module/4 互异 sha 每对同 sha；一跳边 278+64/98 亲测；传递闭包 unresolved 0/srcCovered 82/82/modelsParsed 112；默认值 349/202/9/0 复跑；fail-closed 负例实跑——临时 inventory 减 4 项 exit 1）；偏差①-③如实（dict 分区/extends 省略面/plan-status 文本注记）；门禁全复跑 exit 0（2132/2093=2089+4/2095/2137=2135+2 零回退、runner、ci-report、orm 守卫+9/9+WI1 双守卫、age-docs 三检、counts、log-order、moon info 零 tracked diff）；snapshot 零漂移 payload=e31ee16e4b539509ee8de86e0a9fc44db1c7f62dd84deec20a1f36a82e373bc8 base=d14b4b8；P3 注记 3 条不阻塞（①计划文字 app.orm.xml 实为 7 项/4 module/4 sha；②nopDir「11008 在盘」表述与实测不符=git 可见口径；③member moon test 实报 workspace 总量口径，门禁仍全绿）
## Closure
- dispatch audit #audit-nmod2-closure-auditor-1-5b0d4993 to nmod2-closure-auditor
- accepted #audit-nmod2-closure-auditor-1-5b0d4993: 2026-12-29 WI2 162 个内置 *.orm.xml 闭包全量加载/校验/默认值对账 冷启动独立收口审计 pass（nmod2-closure-auditor 冷启动零编辑，五方互异，HEAD d14b4b8）：snapshot 10 声明路径逐位复现 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1 base=d14b4b8（与 coordinator 快照 bit-identical；e31ee16e 为执行/复审时点历史值——lesson-10 renewal 链在案）；实质抽检全 pass（check-orm-closure 实跑 162/162 闭合 src82 全量 xdef 校验 parsed112/extends26+super12/delta12/unresolved0 + build 80/80 同 sha 配对背书 per-path；defaults 349/202/9/0 与 runner 数据面逐字段一致；一跳边 278+64/98 fail-closed 断言 L511；负向量 parseXml 严格抛/resolve null/pairCounterpart null；EXPECTED_* 冻结 162/82/80/278/64/98；dsl:orm 边界三处明示模型侧证据不构成套件侧覆盖 carrier parity-wi4/WI13）；回执面 pass（12 pass 行语法/落位、复审回执 #reverify-nmod2-reverifier-1-e31ee16e、Draft pair 8f4a2c31 canonical、Executor 行、Independence 五方+18 前缀互异、log WI2 节、plan-check exit 0、receipt-format 3 plans 0 malformed）；复跑 moon check --deny-warn(236 tasks)/scoped fmt/age-docs 三检/ci-report exit 0、runner js 2095/2095（含 +14）。roadmap WI2 勾选 post-commit（payload 外）。 payload=6b726ae897031665aec1b101965f31246abaa9f6fc16fcc860c8fc6b5413c3f1 ownership=whole-files



## Deferred But Adjudicated

（数据库层验收 → db-schema WI6；gen-migration → 既有 case；Nop 构建/重算 → parity-wi4 载体；实体语义深验 → orm 各 WI）
