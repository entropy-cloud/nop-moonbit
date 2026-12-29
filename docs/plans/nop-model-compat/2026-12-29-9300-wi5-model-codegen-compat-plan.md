---
status: active
mission: nop-model-compat
work-item: WI5
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-9300-wi5-model-codegen-compat-plan 模型驱动 codegen 外部生成物契约兼容

> Source: `docs/roadmaps/nop-model-compat-roadmap.md` WI5；Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`
> Related: deps WI2 ✓/WI3 ✓/WI4 ✓ + kernel WI14 ✓（nop-codegen 已交付——模型→代码可插拔输出）；Deliverable：codegen 外部契约对账 + suite 证据（ORM→实体/DAO/xmeta/xbiz/API/GraphQL schema/REST 操作/DDL 的外部可观察结果；不要求内部 Java 源码目录结构逐字一致）。评审须对账已交付 nop-codegen 生成面与各模型投影面（nop-orm-model/nop-rpc-model/nop-biz-model/delta）并锚上游 codegen 实名文件。

## Current Baseline

- moon.work 64 members；kernel WI14 ✓（nop-codegen 模型→代码可插拔输出面——DELIVERED 实测：`modules/nop-codegen` 仅 3 个 `pkg.generated.mbti`（src/gen、src/render、src/task），0 个 `.moon` 测试块，即既有面=纯 mbti 接口（`generate_entity`/`generate`/`resolve_target_path`/`MinimalRenderer`/`InMemoryOutputTarget`/`MapTemplateLoader` 等），无既有测试基线可回退）；model WI2 ✓（162 ORM 闭包加载/校验）/WI3 ✓（ApiModel op 投影）/WI4 ✓（BizModel 投影+912 语料）；nop-orm-model DDL/diff 面已交付（db-schema WI2）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，评审亲测 `git merge-base --is-ancestor` 于 nopDir HEAD `7ade1ff65c` 祖先成立）：codegen 产物外部契约按家族逐文件实名锚定——上游 **无 `GenBeanForEntity`/`GenDaoForEntity` 类**（初稿占位名已废），生成全部为模板驱动：入口 `nop-kernel/nop-codegen/src/main/java/io/nop/codegen/XCodeGenerator.java`；实体=`_vfs/nop/templates/orm-entity/{...}/_gen/_{entityModel.simpleClassName}.java.xgen` + `{entityModel.simpleClassName}.java.xgen`；DAO=`orm/{appName}-dao/.../{entityModel.shortName}Mapper.java.xgen` + `beans/_dao.beans.xml.xgen`；xmeta=`templates/meta/.../{entityModel.shortName}.xmeta.xgen`（+`{deltaDir}/_...xmeta.xgen`）；xbiz=`orm/{appName}-service/.../{entityModel.shortName}.xbiz.xgen`+`_{...}.xbiz.xgen`；API=`templates/api/{apiModuleName}/.../{serviceModel.name}.java.xgen`+`beans/{messageModel.name}.java.xgen`+`{messageModel.name}.xmeta.xgen`；REST/crud=`templates/crud-api/{apiPackagePath}/crud/{...}{entityModel.shortName}Api.java.xgen`+Input/OutputBean；DDL=`nop-persistence/nop-orm/src/main/java/io/nop/orm/ddl/DdlSqlCreator.java`（+`ddl/model/DdlTableDef.java` 等）+ `templates/orm/deploy/sql/{dialect}/_create_{appName}.sql.xgen`；GraphQL schema 无静态模板——由 nop-graphql-core 运行时从 xmeta/xbiz 构建，属投影级契约面。

## Closed Adjudication

1. **DELIVERED vs DELTA**：DELIVERED=kernel WI14 nop-codegen 三包 mbti 接口面（0 测试块，见 Baseline 实测）+ model WI2/WI3/WI4 三投影面 + nop-orm-model DDL/diff 面；DELTA=零——既有机型/投影/DDL 面不重做，本项仅新增按家族契约向量测试（落 `modules/nop-codegen`）+ 门禁。
2. **对账机制（逐家族钉死）**：一律 **契约 face**（projection-level contract vectors），派生自已交付投影面（orm-model/rpc-model/biz-model/orm DDL）+ inventory 语料钉定摘要；**不实时再生任何 Java 源码级产物**（parity WI3 不重算边界照录：`check-orm-closure.mjs` 对 `/target/classes/` 项按 pairing-endorsed 处理，inventory `nop-builtin-models.json`（11008 items）中 `_gen/` 产物（如 `nop/ai/pages/.../_gen/_NopAiChannelSession.view.xml`、asset-java 394 项）均为 pin-digest 背书文件，对账只比 inventory sha256 与投影 face，不重算）。GraphQL schema/REST 面 = 从已交付 xmeta/xbiz/api 投影 face 推导的 schema 形契约（字段/类型/操作名），非运行时执行。
3. **corpus 可驱动子集裁决**：suite 实测无 codegen contract case 家族——`cases/dsl/xmeta` 仅 2、`cases/dsl/xdef` 5、`cases/graphql/Query` 7（orm-user-findpage/introspection 等）、`cases/rpc/jsonrpc`；无 `api-model` case。契约向量因此落 `modules/nop-codegen` 测试（自持 fixture，引用 inventory 摘要作期望输入），**suite 零触碰**；roadmap 行 "suite 证据" 以"契约向量 + fail-closed 计数守卫"兑现，不新建 suite case。
4. **证据形态**：八家族（实体/DAO/xmeta/xbiz/API/REST/GraphQL 形/DDL）各 ≥1 契约向量 + `EXPECTED_*` fail-closed 计数（含家族计数断言）+ 篡改探针（digest 不符即红）；全树四后端绿不回退。
5. **排除**：见 Non-Goals（Java 目录逐字、模板引擎内部、GraphQL/REST 运行时执行、suite case 新增）。
6. **effort bound**：单工作项两阶段、单证据面（modules/nop-codegen 契约向量），成立。

## Goals

- 增量落位（DELTA 已钉死：nop-codegen 既有 mbti 面零重做；wire 已交付模型投影面）：
  - 外部生成物契约投影：按 corpus 可驱动子集逐类对账外部可观察结果（实体字段集/类型映射、DAO 面、xmeta/xbiz 生成形、API 面、GraphQL schema 形、REST 面、DDL 形）。
  - 证据：八家族契约向量（落 `modules/nop-codegen` 测试，自持 fixture）+ `EXPECTED_*` 计数守卫 fail-closed + 篡改探针；suite 零触碰（Closed Adjudication ③：无既有 codegen contract case 家族，不新建）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- Java 源码目录逐字一致（明令排除）；Java 字节级模板渲染输出一致（只对齐契约 face）；codegen 模板引擎内部（kernel WI14 面）；GraphQL/REST 运行时执行（各运行时 WI）；suite case 新增/修改（suite 零触碰）。

## Task Route

- Type: `implementation`（codegen 外部契约对账）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-codegen && moon test --target all` |
| `moon-info` | `cd modules/nop-codegen && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-29-9300-wi5-model-codegen-compat-plan.md` |

## Phase 1 — 外部契约对账 + 全树验证

Targets: `modules/nop-codegen`, owner doc 状态同步, 本计划

- [x] Add: 八家族外部契约向量（实体/DAO/xmeta/xbiz/API/REST/GraphQL 形/DDL，派生自已交付投影面+inventory 钉定摘要）+ `EXPECTED_*` 计数守卫 fail-closed + 篡改探针 + README/INV 更新（suite 零触碰）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 外部契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对账逐项复核+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nmod5-1-1 exit=0 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66
- pass moon-check-all exec-nmod5-1-2 exit=0 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66
- pass moon-fmt exec-nmod5-1-3 exit=0 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66
- pass moon-test-all exec-nmod5-1-4 exit=0 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66
- pass moon-test-member exec-nmod5-1-5 exit=0 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66
- pass moon-info exec-nmod5-1-6 exit=0 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66
- pass age-docs exec-nmod5-1-7 exit=0 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66
- pass plan-check exec-nmod5-1-8 exit=0 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66

- payload 405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66 base=1278c7ee0d0af40ea227597466880c25ed7da589 paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md","docs/plans/nop-model-compat/2026-12-29-9300-wi5-model-codegen-compat-plan.md","modules/nop-codegen/README.mbt.md","modules/nop-codegen/moon.mod","modules/nop-codegen/src/contract/contract.mbt","modules/nop-codegen/src/contract/contract_test.mbt","modules/nop-codegen/src/contract/moon.pkg"]

## Independence Record

- Plan author: lead · Plan review: nmod5-plan-reviewer · Executor: nmod5-executor · 复审: nmod5-reverifier · Closure audit: nmod5-closure-auditor（互异、冷启动；与 nmod4/nmod3/nmod2/nmod1/neng5/neng4/nsr2/nsr1/ndb4/norm5/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-9300-wi5-model-codegen-compat-plan-1-5b0e96ca to nmod5-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-9300-wi5-model-codegen-compat-plan-1-5b0e96ca
  （冷启动独立评审，亲测：nopDir HEAD=`7ade1ff65c`，pin `5b0e96ca…` `merge-base --is-ancestor` 成立；①上游无 `GenBeanForEntity`/`GenDaoForEntity` 类（全仓 find 零命中），生成全为模板驱动——逐家族实名锚定 XCodeGenerator.java + orm-entity/orm(dao)/meta(xmeta)/orm(service xbiz)/api/crud-api/`DdlSqlCreator.java`+deploy/sql 模板；GraphQL schema 无静态模板=运行时构建→投影级契约面，机制②钉死；②DELIVERED 实测=`modules/nop-codegen` 3×pkg.generated.mbti、0×.moon 测试块→DELTA=仅新增契约向量，零重做；③机制裁决：全家族契约 face（投影面+inventory `nop-builtin-models.json` 11008 items 钉定摘要，含 `_gen/` 产物 asset-java 394 等 pin-digest 背书），parity WI3 不重算边界照录（check-orm-closure `/target/classes/` pairing-endorsed），不实时再生 Java 源码级产物；④corpus 裁决亲测：suite 无 codegen contract case 家族（dsl/xmeta 2、dsl/xdef 5、graphql/Query 7、rpc/jsonrpc、无 api-model case）→ 向量落 modules/nop-codegen 自持 fixture，suite 零触碰；⑤证据形=八家族向量+`EXPECTED_*` fail-closed+篡改探针；⑥占位回填：`moon-test-member`/`moon-info`/Phase1 targets 具名 `modules/nop-codegen`，标题号 9200→9300 对齐文件名；⑦Non-Goals/Deferred 补齐（GraphQL/REST 运行时执行、字节级渲染一致、suite case 新增、占位名废弃）；⑧effort bound=单工作项两阶段单证据面成立；keys `nmod5-*` 与 nmod4/nmod3/nmod2/nmod1/neng5/neng4/nsr2/nsr1/ndb4/norm5/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异已核；`## Verification` 占位注记保留原位。）

## Execution

- Executor: nmod5-executor
- 2026-12-29：Phase 1 执行完成（nmod5-executor 冷启动独立执行；nopDir=../nop-entropy-wt/nop-entropy-master READ-ONLY 只探针未改动；suite 零触碰）。
  - DELTA 落位（Closed Adjudication ①-⑥ 遵守）：新包 `modules/nop-codegen/src/contract/`（contract.mbt 冻结 `EXPECTED_*` 常量族 + contract_test.mbt 十测试块 + moon.pkg test-import 块 + `pkg.generated.mbti`），既有 gen/render/task 三包 mbti 面零重做（git diff 仅 moon.mod +3 行 import 增列；三个既有 `pkg.generated.mbti` 零漂移，`moon info` 复跑 no-diff）。
  - 八家族向量在案（Adjudication ④）：①实体=`@gen.build_entity` 字段集/std-type 映射（String/Int/Double/Bool）+ 自持 orm-entity `_gen` 模板经 `@task.generate` 产出 `_ChannelSession` JavaBean 可观察形（PROP_ID 序 6/6、注释标签、propId/标签经 nop-orm-model `OrmColumnModel.prop_id/display_name` 投影 face 携带）；②DAO=Mapper 接口 face（4 方法）+ `_dao.beans.xml` shape（bean 计数 1）；③xmeta=静态 xmeta shape（`x:schema="/nop/schema/xmeta.xdef"` 头 + prop 计数 6）+ `_ChannelSession.xmeta` delta 伴生落位（2 文件）；④xbiz=wire nop-biz-model（`XBI_FAMILY_ITEM_COUNT` 912 ↔ corpus 912、选中 corpus item `sha256_hex(text)==item.sha256` 逐位守卫 + `parse_xbiz_model`+`graphql_face` 分类封闭对账 actions + `x:extends="_` delta 头形在场）；⑤API=wire nop-rpc-model（`API_FAMILY_ITEM_COUNT` 4、4/4 sha 守卫 + validate 空 + `operation_faces` rule 锚 executeRule mutation + `ApiSpiFace::of` 模板落位三路径形 templates/api/{app}-api/…/beans/_gen/_<MessageName>.java.xgen）；⑥REST=crud-api `{Simple}Api.java`（5 操作）+ Input/OutputBean（2 文件）shape + `FORCE_OVERRIDE_MARKER` 保留层标记镜像位；⑦DDL=wire nop-orm-model（封闭方言词表 21 + mysql 反引号/postgresql 双引号 CREATE TABLE 双方言形 + 列/PK 约束形）；⑧GraphQL=投影级契约 face（Adjudication ②：无静态模板，不运行时执行）——xbiz fixture（query findSession/mutation changeState/internal doInternal 注册 1）投影分类 + 实体字段→GraphQL 标量映射（String/Int/Boolean/Float）派生形。
  - 守卫活性（Adjudication ⑤）：家族计数守卫测试（`EXPECTED_CONTRACT_FAMILY_COUNT=8`、pin commit 40 字符、inventory 11008/asset-java 394、orm 162/xmeta 1028/xbiz 912/api 4 非零封闭）+ 篡改探针（fixture 钉定 digest `76cfc1d4…` 原形合/篡改形红 `sha256_hex` 不等 + 未知模板 `GTemplateMissing` fail-closed + 越级路径 `GBadPath` 拒绝）。
  - 门禁实跑：`moon check --deny-warn`（member 246 tasks）/`--target all` exit 0；`moon fmt --check` exit 0；全树 `moon test --target all` RAW 尾行 wasm `Total tests: 2305, passed: 2305, failed: 0.` / wasm-gc `2266, passed: 2262, failed: 0, unsupported: 4` / js `2268, passed: 2268, failed: 0` / native `2310, passed: 2308, failed: 0, unsupported: 2`——相对给定基线 2295/2256=2252+4/2258/2300=2298+2 均匀 +10（本 WI 十测试块），零回退；`node tools/check-test-counts.mjs "2305,2266,2268,2310"` exit 0；member `moon test --target all` 同 RAW；`moon info` 交付面零漂移；age-docs 三检 exit 0（references 171 docs / timeliness 67 docs / garbled 508 files 0 blocking）；`plan-status --check` exit 0（pending-reverify 预期态）；`check-plan-receipt-format`（5 plans 0 malformed）与 `check-log-order` exit 0。
  - 偏差登记：①README/INV 更新以 `modules/nop-codegen/README.mbt.md` 承载（包布局 `contract` 行 + 依赖方向行 + 保真/降级表「外部生成物契约对账（八家族）」行），owner doc `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md` 增 §6b「移植落位：codegen 模块面与外部生成物契约」同步（Phase 1 targets 具名 owner doc 状态同步）；②suite 零触碰遵守（未新建任何 suite case，Adjudication ③）；③nop-record 无 xmeta 语料面（其 mbti 为二进制 record 读写面），xmeta 家族向量按 Adjudication ② 机制以自持 fixture 模板 + corpus 形对账承载（非偏差性机制选择，in-package 注释锚定）；④并行执行者未见共窗噪声（四后端计数均匀 +10，无归属不明的失败）。
  - snapshot（commit-plan --snapshot 固定点）见 `## Verification` payload 行。


- 2026-12-29：复审 pass #reverify-nmod5-reverifier-1-863b236b（nmod5-reverifier 冷启动独立，零编辑）：裁决①-⑥全遵守，八家族契约向量源检+复跑全绿（①实体 build_entity 字段集/std-type+PROP_ID 6/6+OrmColumnModel.prop_id/display_name face；②DAO Mapper 4 方法+beans.xml bean=1；③xmeta x:schema 头+prop=6+_delta 伴生 2 文件——自持 fixture 偏差注记已在 Execution③ 登记；④xbiz wire 912↔corpus sha 逐位+parse+graphql_face 分类封闭+x:extends delta 头；⑤API 4/4 sha 守卫+executeRule mutation 锚+ApiSpiFace 三路径形；⑥REST 5 操作+Input/OutputBean+FORCE_OVERRIDE_MARKER；⑦DDL 21 方言封闭词表+mysql 反引号/pg 双引号双形+PK 约束；⑧GraphQL 投影级分类封闭+四标量映射）；EXPECTED_* pins 亲算 inventory 11008/162/1028/912/4/394 逐位合+篡改探针活性实测；上游实名锚亲验（GenBeanForEntity 缺席+XCodeGenerator/orm-entity/crud-api 模板/DdlSqlCreator 在场；pin 对新 HEAD 7cda6a4668 is-ancestor 仍成立）；fixture 为镜像 corpus 形序数模式非逐字节值——与契约 face 机制一致如实记录；零重做/零触碰（moon.mod 仅 +3 additive imports 无环亲验、三 mbti 零漂移、suite 零触碰）；门禁复跑全 exit 0（2305/2266=2262+4/2268/2310=2308+2 逐位、member、counts/log-order）；snapshot 零漂移 payload=863b236bebc652e347419b27542049829335d76f0a3617a39a514e7bc90b0c62 base=1278c7e
## Closure
- dispatch audit #audit-nmod5-closure-auditor-1-40569938 to nmod5-closure-auditor
- accepted #audit-nmod5-closure-auditor-1-40569938: 2026-12-29 WI5 模型驱动 codegen 外部生成物契约兼容 冷启动独立收口审计 pass（nmod5-closure-auditor 冷启动零编辑，五方互异，HEAD 1278c7e）：snapshot 8 声明路径逐位复现 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66 base=1278c7e（与 coordinator 快照 bit-identical；863b236b 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（contract.mbt 18 EXPECTED_* pins——家族数 8/inventory 11008/asset-java 394/orm 162/xmeta 1028/xbiz 912/api 4/fixture digest 76cfc1d4/FORCE_OVERRIDE 标记+contract_test 10 块八家族向量（wi5-orm-entity/dao/xmeta/xbiz/api/rest/ddl+wi8-graphql 投影级）+守卫 fail-closed pins+篡改探针（digest 活性/生成 fail-closed/未知模板/坏路径）；import 无环——nop-codegen→biz-model/core/orm-model/rpc-model 无反向边；delivered gen/render/task mbti 零触碰；suite 零触碰）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-nmod5-reverifier-1-863b236b、Draft pair …-5b0e96ca canonical、Executor 行、Independence 五方+29 前缀互异、log WI5 节、plan-check exit 0、receipt-format 5 plans 0 malformed）；复跑 moon check --deny-warn(246 tasks)/scoped fmt(nop-codegen)/age-docs 三检 exit 0、nop-codegen js 2268/2268（含 contract 10）。roadmap WI5 勾选 post-commit（payload 外）。 payload=405699384abed783e63c46eee16daabc29f8e2d8a1afb21b402a5827d8a4ea66 ownership=whole-files



## Deferred But Adjudicated

（模板引擎内部 → kernel WI14 面；GraphQL/REST 运行时 → 各运行时 WI；Java 目录逐字与字节级模板渲染一致 → 明令排除；suite codegen contract case 新增 → 排除（证据以 modules/nop-codegen 契约向量承载）；`GenBeanForEntity`/`GenDaoForEntity` 上游不存在，初稿占位名废弃，实名锚见 Baseline）
