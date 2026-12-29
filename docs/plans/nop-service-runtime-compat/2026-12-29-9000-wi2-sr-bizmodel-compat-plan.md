---
status: active
mission: nop-service-runtime-compat
work-item: WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-9000-wi2-sr-bizmodel-compat-plan BizModel 执行语义兼容

> Source: `docs/roadmaps/nop-service-runtime-compat-roadmap.md` WI2；Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`（=nop-model-compat WI4 Owner 同文）
> Related: deps 全部已交付（data-service WI9 ✓ nop-biz 运行时面 + model WI4 ✓ xbiz 投影 + WI5 ✓ + parity WI1 ✓）；Deliverable：BizModel 兼容扩展 + 驱动证据。评审须对账已交付 modules/nop-biz（data-service WI9 运行时链）与 model WI4 nop-biz-model 投影面（wire-not-rebuild）并锚上游 BizModel 实名文件。

## Current Baseline

- moon.work 64 members；data-service WI9 ✓（nop-biz BizModel/CrudBiz/service context/拦截器链/action 调度运行时）；model WI4 ✓（nop-biz-model xbiz 结构投影——运行时执行不在其边界）；orm WI5 ✓；runner adapter ✓；service-runtime WI1 ✓（运行时装配）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：BizModel 执行语义（`@BizQuery`/`@BizMutation`/`@BizAction`、`I*Biz` 同步、`CrudBizModel` 标准方法与自定义方法/重名约束、1–5 参数与 `@RequestBean`、实体/DTO/`@DataBean` 返回、`@BizLoader` 含 `autoCreateField`/`@LazyLoad`/auth、`bo:` 动作、`{bizObj}__{method}` operationName 体系、xmeta/xbiz 驱动的动态与静态 BizObject 注册及解析序、xmeta 可见字段/selection 裁剪、dict `_label`、`@query:` 机制）。评审者逐文件实名锚定并对账 nop-biz 既有面（WI9 拦截器/action 调度已交付——DELTA 为执行语义缺口）。

### 上游逐文件实名锚（upstream READ-ONLY `nop-entropy-master` @ `5b0e96ca`，评审已验 ancestor）

| 语义族 | 上游实名文件锚 |
| --- | --- |
| 注解面 | `nop-kernel/nop-api-core/src/main/java/io/nop/api/core/annotations/biz/BizQuery.java` / `BizMutation.java` / `BizAction.java` / `BizLoader.java`（value/autoCreateField/forType，L23–39）/ `RequestBean.java`；`annotations/data/DataBean.java` |
| `I*Biz` 同步接口 | `nop-service-framework/nop-biz/src/main/java/io/nop/biz/api/IBizModel.java` L17–20（getActions/getAction/getMetaDir） |
| CrudBizModel 标准方法/自定义/重名 | `nop-service-framework/nop-biz/src/main/java/io/nop/biz/crud/CrudBizModel.java`（2337 行，standard CRUD 方法族）+ 重名约束经 `BizObjectBuilder` 统一后处理抛错 |
| 参数/返回形 | `annotations/biz/BizArgsNormalizer.java`；`io/nop/biz/impl/BizObjectImpl.java` L255–288（arg kind 校验：ServiceContext/FieldSelection 注入） |
| 注册与解析序 | `io/nop/biz/impl/BizObjectManager.java` L56（IBizObjectManager+IGraphQLSchemaLoader，bizObjCache）；`io/nop/biz/impl/BizObjectBuilder.java` L64–65（三态解析：`{name}_{op}.xbiz` ∨ `{name}.xbiz`+`{name}_{op}.xmeta` ∨ DataLoader）、L175（xbiz 声明/Java 反射/base=crud 统一后处理）、L239–264（xmeta 路径解析序） |
| xmeta 裁剪/`_label`/`@query:` | `BizObjectBuilder` L45（SchemaLoader）；xmeta 可见字段/selection 裁剪与 dict `_label` 经 xmeta Schema 投影；`@query:`/`@mutation:` 为页面取数 URL 前缀机制（`docs-for-ai/00-start-here/application-project-pitfalls-frontend.md` L8；`docs-for-ai/03-runbooks/add-runtime-or-related-page.md` L20,29）——投影为 `BizObj__method` 取数形，不做页面层 |

### 评审对账（DELIVERED vs DELTA）与落位裁定

1. **DELIVERED（nop-biz WI9 面）**：`modules/nop-biz/src/core/`（core.mbt ServiceContext/BizModel register+invoke+decorators；interceptor.mbt XplOrmInterceptor pre/post 分发；ops.mbt CrudOps find/update/delete/batch；crud.mbt CrudBiz get/save/update/delete/find_page）——测试块 33（core_wbtest 15 + interceptor_wbtest 7 + ops_wbtest 11）。**wire-not-rebuild**：WI9 面零重做。
2. **DELIVERED（model WI4 投影面）**：`modules/nop-biz-model/src/bizmodel/`（xbiz 结构投影 parse/corpus，bizmodel_wbtest 7 测试块）——执行语义本计划只 **wire** 该投影，不改投影结构。
3. **DELTA（本计划交付物）**：执行语义缺口 = 注解分族（query/mutation/action 语义区分）、标准方法与自定义/重名约束、1–5 参数+`@RequestBean`、实体/DTO/`@DataBean` 返回形、`@BizLoader`（autoCreateField/@LazyLoad/auth face 投影）、`bo:` 动作、`{bizObj}__{method}` operationName、注册解析序 wire、xmeta 裁剪/`_label`/`@query:` 取数形。
4. **落位裁定**：**扩展 `modules/nop-biz` 新子包**（如 `src/bizsem/`），不建新 module、不动 nop-biz-model 结构——符合 `docs/architecture/nop-moonbit-naming-and-packaging.md`（模块边界 = 运行时职责，执行语义属 service 运行时）。`moon-test-member`/`moon-info` 落位模块 = `modules/nop-biz`。
5. **auth 边界**：`@BizLoader` auth 只投影 loader 声明面（face）；auth 数据权限 **enforcement** = service-runtime WI4，本计划不做。
6. **证据形**：注入闭包先例形契约测试族（WI9 wbtest 同形）。
7. **effort 界**：单工作项（WI2），Phase 1 交付 + Phase 2 复审收口，不跨 plan。

## Goals

- 增量落位（评审对账后定 DELTA——nop-biz WI9 面零重做；nop-biz-model 投影面 wire）：
  - 执行语义投影：@BizQuery/@BizMutation/@BizAction 分族、CrudBizModel 标准方法与自定义/重名约束、1–5 参数+`@RequestBean`、实体/DTO/`@DataBean` 返回形、`@BizLoader`（autoCreateField/@LazyLoad/auth）、`bo:` 动作绑定、operationName 体系。
  - xmeta/xbiz 驱动的动态/静态 BizObject 注册与解析序（wire nop-biz-model 投影面）；xmeta 可见字段/selection 裁剪、dict `_label`、`@query:` 机制。
  - 证据：执行语义契约测试族（注入闭包先例形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- GraphQL/REST 传输层（api WI1）；真实网络；auth 数据权限 enforcement（service-runtime WI4）；codegen。

## Task Route

- Type: `implementation`（BizModel 执行语义契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-biz && moon test --target all` |
| `moon-info` | `cd modules/nop-biz && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-service-runtime-compat/2026-12-29-9000-wi2-sr-bizmodel-compat-plan.md` |

## Phase 1 — 执行语义契约 + 证据 + 全树验证

Targets: `modules/nop-biz`（新子包 `src/bizsem/`）, owner doc 状态同步, 本计划

- [x] Add: 执行语义投影 + 注册解析序 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。（新基线 2287/2248/2250/2292 = 均匀 +25：本执行者 bizsem 14 块 + 并行 ndb4 nop-dbtool contract 在途 11 块；RAW 尾行见 `## Verification`）

Exit Criteria:

- [x] 执行语义契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-nsr2-1-1 exit=0 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841
- pass moon-check-all exec-nsr2-1-2 exit=0 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841
- pass moon-fmt exec-nsr2-1-3 exit=0 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841
- pass moon-test-all exec-nsr2-1-4 exit=0 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841
  - RAW 尾行：wasm `Total tests: 2287, passed: 2287, failed: 0.` · wasm-gc `Total tests: 2248, passed: 2244, failed: 0, unsupported: 4.` · js `Total tests: 2250, passed: 2250, failed: 0.` · native `Total tests: 2292, passed: 2290, failed: 0, unsupported: 2.`（对基线 2262/2223=2219+4/2225/2267=2265+2 均匀 +25 = bizsem 14 + 并行 ndb4 nop-dbtool 11；`node tools/check-test-counts.mjs 2287,2248,2250,2292` exit 0）
- pass moon-test-member exec-nsr2-1-5 exit=0 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841
  - 成员级 `cd modules/nop-biz && moon test --target all` 四后端全绿（core 33 + bizsem 14 ×4）
- pass moon-info exec-nsr2-1-6 exit=0 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841
  - `moon info` 后本执行者文件零 diff（bizsem mbti 再生幂等）
- pass age-docs exec-nsr2-1-7 exit=0 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841
  - `check-doc-references`（171 docs）/`check-doc-timeliness`/`check-docs-garbled --blocking` 均 exit 0
- pass plan-check exec-nsr2-1-8 exit=0 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841
  - `plan-status --check` exit 0（pending-reverify 预期：Phase 2 复审未启动）；`check-plan-receipt-format docs/plans/nop-service-runtime-compat` 0 malformed

- payload 84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841 base=05bd63bafac53ea9e874e4b80a8635302ac551ce paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/service-framework.md","docs/plans/nop-service-runtime-compat/2026-12-29-9000-wi2-sr-bizmodel-compat-plan.md","modules/nop-biz/README.mbt.md","modules/nop-biz/moon.mod","modules/nop-biz/src/bizsem/README.mbt.md","modules/nop-biz/src/bizsem/bizsem.mbt","modules/nop-biz/src/bizsem/bizsem_wbtest.mbt","modules/nop-biz/src/bizsem/moon.pkg"]

## Independence Record

- Plan author: lead · Plan review: nsr2-plan-reviewer · Executor: nsr2-executor · 复审: nsr2-reverifier · Closure audit: nsr2-closure-auditor（互异、冷启动；与 nsr1/norm5/nmod4/nmod3/nmod2/nmod1/norm4/norm3/ndsl5/ndsl4/neng4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Execution

- Executor: nsr2-executor
- 2026-12-29（Phase 1 冷启动执行）：落位遵评审裁定——`modules/nop-biz` 新子包 `src/bizsem/`（不建新 module、nop-biz-model 结构零改动）；WI9 core/interceptor/ops/crud 33 测试块与 WI4 `src/bizmodel/` 投影零触碰，wire `entropy-cloud/nop-biz-model/bizmodel`（moon.mod additive import `nop-biz-model@0.1.0`）。上游 cite 全部亲验（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca`，HEAD `7ade1ff` 祖先）：BizQuery/BizMutation/BizAction/BizLoader（value/autoCreateField L31/forType/forTypeName）、RequestBean 示例形、DataBean、LazyLoad、BizActionArgKind 六种注入 kind、IBizModel L17-20、BizObjectManager L56 bizObjCache、BizObjectBuilder L64-65 三态注释/L175 统一后处理/L239-264 xmeta 路径序、CrudBizModel @BizQuery/@BizMutation 公开方法名族（`do*` 内部族排除）逐文件实名读源。交付 = INV-S1~S11 面（`bizsem.mbt`）+ 14 注入闭包形契约测试块（`bizsem_wbtest.mbt`：MockEnv `impl SemEnv` 事件序记录、initializer 注入闭包执行序断言）+ 包 README + module README additive（包计数 33→47）+ moon.mod description + owner doc `service-framework.md` §6 执行语义映射行 + log 一节。工具链事实登记：`method`/`dyn` 为保留字（字段名改 `method_name`/变量 `dyn_reg`）；BizModelFace 现含 `bo_builtin_decls` 字段（nmod4 增量，测试字面量补齐）；`String.substring` deprecated → `str[:idx].to_owned()`；`Option::is_empty` deprecated → `is None`。首轮 scoped check 观测并行 ndb4（nop-dbtool）中间态红共窗——非本 touch surface，其稳定后复跑全绿；Phase 2 复审未自签——归 nsr2-reverifier。


- 2026-12-29：复审 pass #reverify-nsr2-reverifier-1-73dba6a2（nsr2-reverifier 冷启动独立，零编辑）：INV-S1~S11 齐备逐项亲验（三注解分族 SemKind graphql_exposed=kind≠Action/tx_candidate=Mutation；CrudBizModel 34-item pin 逐字核对无缺；重名 EStandardNameCollision fail-fast；1-5 arity+ArgKindFace 七值+RequestBean 聚合；ReturnShape Entity/Dto/DataBean+safe_transfer；LoaderFace autoCreateField 缺省 false（BizLoader.java L31 亲验）/forType/lazy_load/auth 声明面 enforcement=WI4 注记；bo_binding；operation_name+@query:/@mutation: 前缀；resolve_biz_object 三态序 L64-65/L239-264 逐行对账+EMissingMetaFile/EResourceNotExists/EUnknownBizObj 分支；post_process 序 L175；trim_selection+dict_label_fields）；上游 cite 全部亲验；零触碰 git 实证（nop-biz 仅 README+moon.mod additive、nop-biz-model 零 diff、import 无环）；门禁复跑全 exit 0（2287/2248=2244+4/2250/2292=2290+2 逐字一致、成员四后端、info 幂等、counts/log-order）；snapshot 零偏离 payload=73dba6a2c823244892130c49b2b164556d76ea01c55ffa094cb3c11e8f774277 base=3282ba6；P2 观察（pin 集 5 个 relation 方法上游实为 @BizAction 措辞+copyForNew 不在集）登记不阻断——binding 契约=34-item pin，实现一致
## Closure
- dispatch audit #audit-nsr2-closure-auditor-1-84267471 to nsr2-closure-auditor
- accepted #audit-nsr2-closure-auditor-1-84267471: 2026-12-29 WI2 BizModel 执行语义兼容 冷启动独立收口审计 pass（nsr2-closure-auditor 冷启动零编辑，五方互异，HEAD 05bd63b）：snapshot 9 声明路径逐位复现 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841 base=05bd63b（与 coordinator 快照 bit-identical；73dba6a2 为执行/复审时点历史值——lesson-10 renewal 链在案（base 移动=db-schema WI4 交付 07a5fbce+tick 05bd63b payload 外推进），proof 行随之重锚=本编辑）；实质抽检全 pass（三态解析序 ① obj.xbiz→OpXbiz ② base.xbiz+obj.xmeta metaDir 优先 EMissingMetaFile ③ DataLoader/EResourceNotExists/EUnknownBizObj 对 BizObjectBuilder L64-65/L239-264 逐行吻合+MockEnv 事件序断言 L293/313/345；重名 EStandardNameCollision save/findPage L274/278；auth 声明面 only enforcement=WI4 bizsem.mbt L29-30/L46；operationName `{biz_obj}__{method_name}`→NopAuthUser__get；@query:/@mutation: 前缀；34-item pin 含 5 个 relation 方法+copyForNew 缺集=P2 登记一致非阻断；WI9 33 块 grep 确认+nop-biz-model 零 diff+bizsem untracked 新包子包）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-nsr2-reverifier-1-73dba6a2 含 P2 登记、Draft pair 216b2ead canonical、Executor 行、Independence 五方、log WI2 节、plan-check exit 0、receipt-format 2 plans 0 malformed）；复跑 moon check --deny-warn(245 tasks)/scoped fmt(nop-biz)/age-docs 三检 exit 0、nop-biz js 2250/2250（含 bizsem 14）。roadmap WI2 勾选 post-commit（payload 外）。 payload=84267471589e190f9f65bdfac5d167c406022d9c194c21b5d432d020351d1841 ownership=whole-files



## Deferred But Adjudicated

（传输层 → api WI1；auth enforcement → WI4；codegen → 后续；真实网络 → 宿主）

## Draft Review Record

- dispatch review #review-nsr2-2026-12-29-9000-wi2-sr-bizmodel-compat-plan-1-216b2ead to nsr2-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-nsr2-2026-12-29-9000-wi2-sr-bizmodel-compat-plan-1-216b2ead
  - 冷启动独立评审：上游 pin `5b0e96ca` ancestor 已验（HEAD `7ade1ff` 后代）；逐文件实名锚（BizQuery/BizMutation/BizAction/BizLoader/RequestBean/DataBean、IBizModel、CrudBizModel、BizObjectManager/BizObjectBuilder 三态解析序 L64-65/175/239-264）已按语义族写入 Baseline；DELIVERED 对账（nop-biz 33 测试块 + nop-biz-model 7 测试块，wire-not-rebuild）、落位裁定（扩展 nop-biz `src/bizsem/` 子包）、auth face/enforcement 边界（WI4）、注入闭包证据形、单工作项 effort 界均已 pin；`<评审定模块>` 占位已实化为 `modules/nop-biz`；keys 与 26 个其他工作项 actor 前缀五-way 互异；Non-Goals/Verification 位置注记保留。
