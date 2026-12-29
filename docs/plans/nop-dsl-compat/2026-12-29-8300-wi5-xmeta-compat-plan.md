---
status: active
mission: nop-dsl-compat
work-item: WI5
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-8300-wi5-xmeta-compat-plan XMeta 模型侧兼容

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` WI5；Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`
> Related: deps WI4 ✓ + nop-model-compat WI2 ✓ + parity WI1 ✓；Deliverable：`dsl:xmeta` 兼容证据 + 元数据投影契约扩展。评审须对账已交付 xmeta 相关面（WI1 xmeta 2 case runner 契约形/dsl:xmeta driver 注册）与 delta WI4 继承链面并锚上游实名 XMeta 语义（上游无 `XMetaLoader`/`XMetaModel` 类名：xmeta 走通用 xdsl-loader 注册，模型类为 `io.nop.xlang.xmeta.impl.ObjMetaImpl`，见 Baseline 实名锚）。

## Current Baseline

- moon.work 62 members；dsl WI3 ✓（xdef 校验+LayeredVfs）/WI4 ✓（x:extends 继承链+Delta 合并+`_` 前缀相对 base）；runner driver 契约 dsl:xmeta 2 case（`x:extends="_NopFileRecord.xmeta"` 相对 base 形）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-xlang/nop-orm-meta XMeta 模型侧（.xmeta 解析/XMetaModel/基类继承/graphql:* 元数据属性/字典引用声明/schema 校验形态）。评审者定位实名文件并逐文件锚（upstream 无 XMetaLoader 类名则实名锚）。
- 上游实名锚（pin `5b0e96ca24`，已验 `git merge-base --is-ancestor` 通过）：
  - 解析/校验面：`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xmeta.xdef` — 根 `<meta>` 节点即校验形（`xdef:bean-package="io.nop.xlang.xmeta.impl"`、`xdef:name="ObjMetaImpl"`、`xdef:ref="schema/obj-schema.xdef"`）。
  - 模型类：无独立 loader/model 源类——xmeta 经通用 xdsl-loader 注册装载：`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/initialize/RegisterModelDiscovery.java:166`、`XLangCoreInitializer.java:76`；注册形 `<xdsl-loader fileType="xmeta" schemaPath="/nop/schema/xmeta.xdef"/>`（`nop-runner/nop-cli-core/_dump/nop-app/nop/main/registry/app.registry.xml:225`）。
  - graphql:* 元数据属性声明面：`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/obj-schema.xdef`（L61–71 注释族 + L97–100 属性族：`graphql:dictName`/`graphql:dictValueProp`/`graphql:mapper`/`graphql:type` 等）。
  - 字典引用声明面：`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/schema.xdef:30`（属性 `dict="string"`）。
  - 继承/delta base 实例形：`nop-file/nop-file-meta/src/main/resources/_vfs/nop/file/model/NopFileRecord/_NopFileRecord.xmeta`（`x:schema="/nop/schema/xmeta.xdef"` + `x:gen-extends`/`x:post-extends` meta-gen xlib 链）。
- DELIVERED vs DELTA 对账：WI4 已交付面（`modules/nop-xdefs/src/delta/extends.mbt`：x:extends 链、`_` 前缀相对 base、Delta 合并）与本 WI 的 xmeta 侧继承/Delta 语义是同一语义族——WIRES not rebuilds，复用该面仅按 xmeta.xdef schema 形校验入口对接；WI3 已交付校验通道面（`modules/nop-xdefs/src/check/xschema.mbt`）为 xmeta 校验接受/拒绝形态的复用基座。真实 residue 仅两块：① xmeta.xdef 根 `<meta>` 形的 schema 校验入口（xdef 校验 face 对 xmeta 文件类型的绑定）；② graphql:*/dict 元数据属性在模型侧的声明投影契约（只声明面，不含执行投影）。
- 落位裁决：`modules/nop-xdefs` 内扩展，不新建 module——继承/Delta 复用 WI4 `src/delta/` 面、校验复用 WI3 `src/check/` 面，residue 两块分别落 `src/check`（xmeta 校验入口）与新增 `src/xmeta/`（元数据声明投影）；跨 module 新建会割裂复用面且违背 module map 单一 xdefs 契约模块约定。

## Goals

- 增量落位（评审定落位 module——预期 nop-xdefs delta 面扩展或 xmeta 专包）：
  - `.xmeta` 解析/xdef 校验契约投影（schema 校验接受/拒绝形态对齐 WI3 xdef 面）。
  - `x:extends` 基类继承 + `_` 前缀 delta base 相对解析 + Delta 覆盖（复用 WI4 delta 面挂载，不重建）。
  - `graphql:*` 元数据属性与字典引用的模型侧声明面（投影契约；实体映射面=后续 WI）。
  - 证据：`dsl:xmeta` 契约形扩展（2 case 形固化+扩展向量）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 实体映射/GraphQL schema 生成（后续 WI/其它 roadmap）；真实 IO（宿主）；0-case faces（api-model/orm driver watch-only）。

## Task Route

- Type: `implementation`（XMeta 模型侧契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-xdefs && moon test --target all` |
| `moon-info` | `cd modules/nop-xdefs && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-29-8300-wi5-xmeta-compat-plan.md` |

## Phase 1 — 模型侧契约 + 证据 + 全树验证

Targets: 评审定模块, owner doc 状态同步, 本计划

- [x] Add: XMeta 模型侧契约投影（解析/继承/Delta/graphql:* 声明面/校验形态）+ 证据测试族 + README/INV 更新。（落位 `modules/nop-xdefs`：`src/check/xmeta_entry.mbt` 校验入口绑定 + 新 `src/xmeta/` 通道/投影包 + 9 test 契约向量；WI4 delta/WI3 check 面 wire-only 零重建。）
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行 2177/2138=2134+4/2140/2182=2180+2）；`node tools/check-test-counts.mjs 2177,2138,2140,2182` exit 0；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0；`age-docs`/`plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 模型侧契约就位、全树四后端绿。（执行窗口门禁全绿实测。）

证据形（裁决）：固化既有 `dsl:xmeta` 2 case 契约形（`nop-compat/suite/cases/dsl/xmeta/file-record-extends|file-record-delta/case.json`：`xmeta.validate` 通道、`{exitCode, files:[{file,status}], summary}` expected 形、同目录 `x:extends="_NopFileRecord.xmeta"` 相对 base）为回归基线，再扩向量：拒绝形（xmeta.xdef 不接受构造的非零 exit/FAIL 逐文件形）、graphql:*/dict 属性声明面存在与类型校验形、`_` 前缀 delta base 相对解析失败形（缺 base 文件）。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。（执行窗口门禁全绿实测；复审归 ndsl5-reverifier。）

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-ndsl5-1-1 exit=0 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92
- pass moon-check-all exec-ndsl5-1-2 exit=0 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92
- pass moon-fmt exec-ndsl5-1-3 exit=0 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92
- pass moon-test-all exec-ndsl5-1-4 exit=0 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92
- pass moon-test-member exec-ndsl5-1-5 exit=0 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92
- pass moon-info exec-ndsl5-1-6 exit=0 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92
- pass age-docs exec-ndsl5-1-7 exit=0 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92
- pass plan-check exec-ndsl5-1-8 exit=0 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92

- payload e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92 base=3b25b3bae2047fdeff3bb275b326ea046069328b paths=["docs/logs/2026/12-29.md","docs/plans/nop-dsl-compat/2026-12-29-8300-wi5-xmeta-compat-plan.md","modules/nop-xdefs/README.mbt.md","modules/nop-xdefs/moon.mod","modules/nop-xdefs/src/check/README.mbt.md","modules/nop-xdefs/src/check/xmeta_entry.mbt","modules/nop-xdefs/src/xmeta/README.mbt.md","modules/nop-xdefs/src/xmeta/meta_decl.mbt","modules/nop-xdefs/src/xmeta/moon.pkg","modules/nop-xdefs/src/xmeta/xmeta.mbt","modules/nop-xdefs/src/xmeta/xmeta_test.mbt"]

## Independence Record

- Plan author: lead · Plan review: ndsl5-plan-reviewer · Executor: ndsl5-executor · 复审: ndsl5-reverifier · Closure audit: ndsl5-closure-auditor（互异、冷启动；与 ndsl4/nmod2/nmod1/norm3/ndsl3/neng3/npar3/neng2/ndb3/norm2/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异——五方角色 ndsl5-* 与前列既有 actor 全部不同名）

## Draft Review Record

- dispatch review #review-20261229-8300-wi5-xmeta-compat-plan-1-1b7e3d42 to ndsl5-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-8300-wi5-xmeta-compat-plan-1-1b7e3d42
  - 上游 pin `5b0e96ca24` 祖先已验；上游无 `XMetaLoader`/`XMetaModel` 类名，已改实名锚（xmeta.xdef→ObjMetaImpl、xdsl-loader 注册、obj-schema.xdef graphql:*/dict、_NopFileRecord.xmeta 实例形）。
  - 落位裁决：`modules/nop-xdefs` 扩展（check 面对接 + 新增 `src/xmeta/`），不新建 module；WI4 delta 面与 WI3 校验面 wire-only 复用。
  - 证据形：2 case 契约形固化 + 拒绝/delta-missing 扩向量；占位 `<评审定模块>` 已填 `modules/nop-xdefs`；independence 去重（ndsl3 重复项）；exclusions/0-case watch-only 与单工作项单计划边界保留。

## Execution

- Executor: ndsl5-executor
- 2026-12-29（冷启动独立执行）：①上游复核——pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 逐文件复读
  Closed Adjudication 锚面：`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/
  schema/xmeta.xdef`（根 `<meta>` 节点即校验形：`xdef:bean-package=
  "io.nop.xlang.xmeta.impl"`/`xdef:name="ObjMetaImpl"`/`xdef:ref=
  "schema/obj-schema.xdef"`）、装载面实名锚 `nop-kernel/nop-xlang/src/main/
  java/io/nop/xlang/initialize/RegisterModelDiscovery.java:166` +
  `XLangCoreInitializer.java:76` + `nop-runner/nop-cli-core/_dump/nop-app/nop/
  main/registry/app.registry.xml:225`（`<xdsl-loader fileType="xmeta"
  schemaPath="/nop/schema/xmeta.xdef"/>` 逐字面——上游无
  `XMetaLoader`/`XMetaModel` 类名，模型类 `ObjMetaImpl`）、graphql:* 声明面
  `schema/obj-schema.xdef`（L61–71 注释族 + L97–100 属性族：
  `graphql:dictName`/`graphql:dictValueProp`/`graphql:mapper`/`graphql:type`
  等）、字典引用声明面 `schema/schema.xdef:30`（属性 `dict="string"`）、
  继承/delta base 实例形 `nop-file/nop-file-meta/src/main/resources/_vfs/nop/
  file/model/NopFileRecord/_NopFileRecord.xmeta`（`x:schema=
  "/nop/schema/xmeta.xdef"` + `x:gen-extends`/`x:post-extends` meta-gen 链）。
  ②DELTA 落位（评审裁决：`modules/nop-xdefs` 扩展，不新建 module；WI4
  `src/delta/` 与 WI3 `src/check/` 已交付面 wire-only 零重建零触碰）：
  `src/check/xmeta_entry.mbt`（xmeta 校验入口绑定——`XMETA_FILE_TYPE`/
  `XMETA_SCHEMA_PATH` xdsl-loader 注册形常量 + `xmeta_schema_compiled`（按
  schemaPath 经注入 registry 装载 → WI3 `compile` 引用解析排程）+
  `validate_xmeta_document`（根 `<meta>` 形判别，非 meta 根 = loud root-tag
  拒绝；命中 → WI3 既有 `validate_instance` 全走查））；新 `src/xmeta/` 包
  四文件——`xmeta.mbt`（validate 通道：复用 WI3 `validate_channel` 信封
  `{exitCode, files:[{file,status}], summary}`（注册词 = `xmeta`，未注册类型
  先拒）+ 逐文件读 case 语料（挂载于独立 LayeredVfs 的 WI4 `DeltaVfsLoader`
  门面）→ WI4 `resolve_extends` 继承链 wire 复用（`_` 前缀同目录相对 base +
  loud ERR_XDSL_NOT_FIND_SUPER_NODE；装载闭包 + 入口文档 gen 相位载体
  预剥离 = 模型边界投影，README 降级表登记——上游 meta-gen 元素在 parse 期
  经 xpl cp 求值消费，本包求值 = 宿主排除）→ `strip_xdsl_face`（`x:*`/
  `xmlns*` 属性与 `x:gen-extends`/`x:post-extends`/`meta-gen:*` 载体元素
  剥除）→ `validate_xmeta_document` 走查 → 信封收集 + `rejections` loud
  消息旁路面（信封逐文件仅 [OK]/[FAIL] 词形，上游错误详情走日志不入
  expected——xdef.md §b 口径））+ `meta_decl.mbt`（graphql:* 元数据属性与
  字典引用的模型侧声明投影面——`graphql_decl_face`（obj-schema.xdef L97-100
  prop 面 parse-and-carry）+ `dict_decl_face`（schema.xdef:30 `dict="string"`
  声明面）+ `carry_graphql_props`/`carry_dict_ref` 实例携带；投影-only，
  实体映射/GraphQL 生成 = 后续 WI 零触碰）+ `xmeta_test.mbt` 9 test 契约
  向量（dsl:xmeta 2 case 契约形内联镜像接受形 delta/extends、拒绝形
  precision 违反 int 值域 → FAIL 逐文件 + exit 1 + K of N failed、
  delta-missing loud ERR_XDSL_NOT_FIND_SUPER_NODE、校验入口绑定根
  `<meta>` 形接受 + 非 meta 根 loud + xmeta.xdef 未挂载 PRef、graphql:*
  声明面逐 attr 携带、dict 声明面、实例 graphql:*/dict 引用携带）+
  `README.mbt.md`（降级表 5 行）。③README/INV 同步：module README WI5
  增量两面 + 依赖方向 xmeta 行 + 保真/降级表 5 行、check 包 README WI5 节、
  moon.mod description additive；`moon info` mbti 再生（gitignore 生成物，
  tracked 零 diff）。④全树门禁：moon check --deny-warn / --target all /
  moon fmt --check / moon test --target all（wasm 2177/2177 · wasm-gc
  2138=2134+4 · js 2140/2140 · native 2182=2180+2，均匀 = 基线
  2132/2093=2089+4/2095/2137=2135+2 + 本执行者 9 + 并行 neng4 36，零回退
  零失败）+ `node tools/check-test-counts.mjs 2177,2138,2140,2182` exit 0；
  成员级 `cd modules/nop-xdefs && moon test --target all` 四后端全绿；
  `moon info` exit 0；age-docs 三检 / check-plan-receipt-format（5 plan
  0 malformed）/ plan-status --check（pending-reverify 预期）/ check-log-order
  exit 0；payload = commit-plan --snapshot 固定点（占位→payload 回填，
  Verification 回执行豁免面）。偏差：①门禁窗口与并行执行者 neng4
  （nop-task/tcc/job/batch/retry）共树共窗——其 README 面记录的本执行者
  在途失败（含 TEMP debug 块）均为本执行者调试中间态，终态全绿归零；
  ②fixture 面登记（README 降级表行）：端口解析契约要求 xdef 文件自身
  xmlns 绑定 = 挂载路径（WI3 resolve_keys 契约），xmeta.xdef/obj-schema
  fixture 按此形书写 + 根 `xdef:ref` 用绝对路径（上游为相对
  `schema/obj-schema.xdef`，装载语义同构）；③Phase 2 复审未自签——归
  ndsl5-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-ndsl5-reverifier-1-652e34f3（ndsl5-reverifier 冷启动独立，零编辑）：裁决逐文件复核全 pass（xmeta.xdef 根 <meta> 形/xdsl-loader 注册语义 RegisterModelDiscovery→config.loader/obj-schema.xdef L97-100 6-attr face 含 dictName/dictValueProp/schema.xdef:30 dict="string"/_NopFileRecord.xmeta；app.registry.xml:225 锚在 pin 树内不存在（_dump 非跟踪产物）按磁盘 HEAD 复核逐字面成立——复审注记）；偏差② 裁决 sound（xmlns=挂载路径为 parse.mbt:41 端口语义必需、绝对 xdef:ref 为 check.mbt:184 resolve 语义必需——与上游相对解析同构，lesson-15 registration-rule）；9 向量逐个读验 pass（accept/extends 链继承+剥除/precision 拒绝/delta-missing loud/入口绑定三形/graphql 6-attr/dict+负形/实例 carry+全 None）；WI3/WI4 零触碰实证；门禁独立复跑全绿 RAW（2177/2138=2134+4/2140/2182=2180+2 与预期精确一致、成员级、moon info 零 tracked diff、counts/log-order）；snapshot 零漂移 payload=652e34f3c1a7561124d3b545127ff6ed0c8281120968b7c3675febdf88848e0d base=3b25b3b
## Closure
- dispatch audit #audit-ndsl5-closure-auditor-1-e274868a to ndsl5-closure-auditor
- accepted #audit-ndsl5-closure-auditor-1-e274868a: 2026-12-29 WI5 XMeta 模型侧兼容 冷启动独立收口审计 pass（ndsl5-closure-auditor 冷启动零编辑，五方互异，HEAD 3b25b3b）：snapshot 11 声明路径逐位复现 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92 base=3b25b3b（与 coordinator 快照 bit-identical；652e34f3 为执行/复审时点历史值——lesson-10 renewal 链在案）；实质抽检全 pass（xmeta 入口绑定三形——注册常量/schemaPath 挂载→WI3 compile/未挂载 PRef loud；通道信封复用 validate_channel {exitCode,files:[{file,status}],summary}+注册词 xmeta 未注册预拒；WI4 resolve_extends wire LayeredVfs+`_` 前缀相对 base+ERR_XDSL_NOT_FIND_SUPER_NODE loud；strip_xdsl_face/detach_gen_carriers 模型边界投影（meta-gen cp 求值宿主排除登记）；graphql:* 6-attr（mapper/datePattern/type/jsonComponentProp/dictName/dictValueProp）+dict="string" 声明面投影；WI3/WI4 源零触碰 git 实证）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-ndsl5-reverifier-1-652e34f3、Draft pair 1b7e3d42 canonical、Executor 行、Independence 五方、log WI5 节、plan-check exit 0、receipt-format 5 plans 0 malformed）；复跑 moon check --deny-warn(237 tasks)/scoped fmt/age-docs 三检 exit 0、nop-xdefs js 2140/2140（含 xmeta 9 向量）。roadmap WI5 勾选 post-commit（payload 外）。 payload=e274868a76a18753ebdb7e4d24ee07b0b14b7773b74ba3c16472a60d27f37f92 ownership=whole-files



## Deferred But Adjudicated

（实体映射/GraphQL 生成 → 后续 WI；真实 IO → 宿主；0-case faces → watch-only）
