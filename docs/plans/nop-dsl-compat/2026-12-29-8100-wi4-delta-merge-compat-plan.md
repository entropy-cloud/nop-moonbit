---
status: active
mission: nop-dsl-compat
work-item: WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-8100-wi4-delta-merge-compat-plan x:extends 继承与 Delta 合并语义兼容

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` WI4；Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`
> Related: deps WI3 ✓ + nop-first-batch WI6 ✓（nop-delta 已交付）；Deliverable：继承/Delta 兼容层 + suite 证据。评审须对账已交付 `modules/nop-delta/`（merge 机制已交付——真实增量逐项对账）并锚上游 XdlLoader/DeltaMerger 语义。

## Current Baseline

- moon.work 62 members；dsl WI3 ✓（xdef 校验契约——base-not-shadowed 双层 VFS 在位）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-xlang/nop-core XdlLoader/DeltaMerger（相对/classpath base、`super`、merge/replace/remove、子节点隐式 replace、DeltaJsonLoader、整文件替换 vs 差量合并失败形态、Delta 路径对应规则）。
- 已交付 `modules/nop-delta/`（merge 机制）——评审者对账既有面 vs WI4 增量（避免重复交付）。

## Closed Adjudication（评审者 ndsl4-plan-reviewer 亲写，2026-12-29，verdict pass）

**① 上游逐文件锚 @`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`**（本评审实测 `git cat-file -t` = commit 且 `master --contains` 通过，工作树 HEAD `4d7034d038ee…` 含该祖先；上游无 `XdlLoader` 类名——继承/合并面实落以下文件，计划表述改锚实名）：

- 合并算子族：`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/delta/DeltaMerger.java:45-101`（`merge` 按 `XDefOverride` 分支 REPLACE/REMOVE/PREPEND/APPEND/MERGE/MERGE_SUPER/MERGE_REPLACE/BOUNDED_MERGE；:47-52 `defNode` 无子节点时 `defaultOverride=MERGE_REPLACE`＝**子节点隐式 replace**；`:53-57` final 节点拒覆盖 `ERR_XDSL_FINAL_NODE_NOT_ALLOW_OVERRIDE`、`:60-62` 合算子为 null 报 `ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE`）；算子归并 `delta/OverrideHelper.java`（`getOverride`/`mergedOverride`）；`super` 错误族 `ERR_XDSL_NOT_FIND_SUPER_NODE`/`ERR_XDSL_SUPER_NODE_NOT_ALLOW_BODY`（同文件 import 块 :27-36）。
- 继承链与指令面：`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xdsl/XDslExtender.java:202-247`（`x:extends` 路径读取与 linearized extends 逐层 `mergeNode`）、`:272-283`（csv 多 base、`x:extends="none"` 忽略 defaultExtends、**`x:extends="super"` → 实际加载路径 `super:{currentPath}`**）、`:303-310` + `:411-436`（`x:gen-extends` 执行后删除、子节点 `x:extends` 先于 `x:exp-extends` 处理）、`:475-483`（`x:post-extends` 确定性末相）；相位声明 `xdsl/XDslExtendPhase.java:21`。
- JSON 差量面：`nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/delta/DeltaJsonLoader.java:38-52`（`resolveExtends`→`JsonExtender.xtend` + `cleanDelta`）、`:56-90`（`getGenExtends` 承接 `x:gen-extends`）；`delta/JsonExtender.java:64-110`（csv `x:extends`、相对路径转绝对 `toAbsolutePaths` :95-98、静态 base 链合并 :104-110、处理后标记 replace :88-89）。
- Delta 路径对应规则：`nop-kernel/nop-core/src/main/java/io/nop/core/resource/store/DeltaResourceStore.java:37-38`（解析 `/nop/commons/a.html` 依次尝试 `/_delta/{layer}/nop/commons/a.html` 按 layer 序）、`:139-146`/`:181-199`（`ResourceHelper.buildDeltaPath` 逐层 first-hit）；`nop-kernel/nop-core/.../ResourceHelper.java:348`（`buildDeltaPath`）；同目录 `_` 前缀相对 base（`x:extends="_app.orm.xml"`/`x:extends="_NopFileRecord.xmeta"`）由 suite driver 钉（见 ⑤）。VFS 层级挂载面已由 dsl WI2 ✓ 交付，本 WI 只接不重建。

**② DELIVERED vs DELTA 对账（nop-delta 不重复交付）**：已交付 `modules/nop-delta/` 是 **schema 感知 ORM 表原型**——`ModelTable{FieldDef,ActionDef}` 上的 `DeltaLayer` 字段/动作重写合并（`README.mbt.md`：`merge_delta`/`merge_with_report`/`check_write`；`delta.mbt` 偏离登记：无 Add/Remove 能力），**不是 XNode/x:extends 合并器**，与上游 `DeltaMerger`（XNode + XDefOverride 算子）不同抽象、零交集——本 WI **不触碰、不扩展**该 module。真实增量落 `modules/nop-xdefs`（WI3 ✓ 已交付 model/parse/check 三包 + WI3 base-not-shadowed 双层 VFS `schema_vfs.mbt` + `load_schema` 槽位）：新 `src/delta/` 包承载 (a) XNode 级 `x:extends`/`x:gen-extends`/`x:post-extends`/`x:override` 指令面与 MERGE/REPLACE/REMOVE/APPEND/PREPEND/MERGE_SUPER/MERGE_REPLACE 投影（含子节点隐式 replace、final 拒覆盖、`super:{currentPath}`）；(b) 相对/`_`前缀/classpath base 解析接 WI3 LayeredVfs（base 层不随 case 遮蔽）；(c) DeltaJsonLoader/JsonExtender JSON 差量面投影；(d) 整文件替换 vs 差量合并失败形态（见 ③）与 `_delta/{layer}/{same-path}` 路径对应规则。

**③ 失败形态裁决（漏 `x:extends="super"`，按 lesson-15 逐分支实证规则）**：
- 分支 1：delta 文件**带** `x:extends="super"` → 差量合并，接受（上游 DeltaResourceStore/DeltaMerger 语义）。
- 分支 2：delta 文件**漏** `x:extends="super"` → 上游**静默整文件替换、无错误、validate 通过**（Nop 无 loud 错误码）——MoonBit 合同面**同样接受**（suite 单向 oracle：Nop 接受处 MoonBit 报错即假兼容）；响亮化落在**登记面**：README 分歧表逐分支行 + 冻结「replace-vs-merge 差异」契约测试 + 本裁决记录，**不做运行时 loud 拒绝、不伪装成校验错误**。
- 分支 3：`x:extends` 指向**不存在**的 base → 上游 loud `ERR_XDSL_NOT_FIND_SUPER_NODE` 族拒绝——MoonBit 对齐 loud 错误（错误码化，对齐 WI3 错误定位形）。

**④ Delta 路径对应规则（合同面声明）**：`_delta/{layerId}/{原路径}` 逐层序 first-hit-wins（层序与挂载语义 = WI2 已交付 VFS 面，本 WI 只做 delta 文件→base 文件路径对应与 `x:extends="super"` 绑定校验投影）；同目录 `_` 前缀相对 base；`super:{currentPath}` 自路径；`/nop/...` classpath base 走 base 层。

**⑤ 证据形态 + suite driver 现实**：delta/extends **有已声明契约**——非 Driver-direct：`drivers/dsl/xdef.md` §b（5 active case 含 `extends-basic`，classpath VFS base 不遮蔽 §b）、`drivers/dsl/xmeta.md` §b（2 active case，`x:extends="_NopFileRecord.xmeta"` 同目录相对 base，base 文件随 case 逐字节复制）、`drivers/dsl/xdsl.md` §a/§b（2 case，信封同形但**无 delta/extends case**）；`api-model.md`/`orm.md` 描述 extends 形态但 suite v1.0.0 基线内 **0 active case**（roadmap Current Baseline：dsl 12 = xdef 5/xdsl 2/xmeta 2/xpl 3）——watch-only 登记，不作为证据。合同落 `modules/nop-xdefs/src/delta/` 契约函数（不 import nop-compat），验收对照上述已声明 case 的固定 expected 形态（WI3 ③ 同形）。

**⑥ 排除面**：真实 classpath/目录 IO 与文件监听（宿主）；codegen 生成执行；xmeta 实体映射/ORM 语义（WI5）；`nop-delta` ModelTable 原型（②）；xwf channel-gap（`unknown-model-file-type` 冻结口径，WI3 既有）；api-model/orm 0-case 面（watch-only）。

**⑦ 工作量边界**：单一 work item 不拆分；2 phases（语义契约+证据+全树验证 / 复审+收口），结果面单一（`modules/nop-xdefs` 增量 + 契约测试族）。

## Goals

- 增量落位（**评审定**：扩展既有 `modules/nop-xdefs`——新 `src/delta/` 包；不触碰 `modules/nop-delta/`）：
  - `x:extends`/`x:gen-extends`/`x:post-extends`/`x:override` 语义投影：相对/classpath base 解析、`super`、merge/replace/remove、子节点隐式 replace。
  - DeltaJsonLoader 面；整文件替换 vs 差量合并的失败形态（漏 `x:extends="super"` 静默丢失平台能力——响亮化或登记）与 Delta 路径对应规则。
  - 证据：继承/Delta 合并语义契约测试族 + suite 已声明 `dsl:xdef`（5 case 含 extends-basic）/`dsl:xmeta`（2 case 相对 delta base）契约形态对照（Closed Adjudication ⑤）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 classpath/目录 IO（宿主）；codegen 生成执行（其它 WI）；其它 surface driver（除非 suite 已声明）。

## Task Route

- Type: `implementation`（继承/Delta 合并语义契约）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-29-8100-wi4-delta-merge-compat-plan.md` |

## Phase 1 — 合并语义契约 + 证据 + 全树验证

Targets: modules/nop-xdefs, owner doc 状态同步, 本计划

- [x] Add: 继承/Delta 合并语义契约投影 + 失败形态响亮面 + 证据测试族 + README/INV 更新。（`modules/nop-xdefs/src/delta/` 新包：delta.mbt 合并算子契约 / extends.mbt 继承链 + 路径对应 + DeltaVfsLoader / json_delta.mbt JSON 差量面 / README.mbt.md 分歧表+降级表 / delta_test.mbt 20 test 块；module README + moon.mod description 同步）
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行 wasm 2118/2118 · wasm-gc 2079=2075+4 · js 2081/2081 · native 2123=2121+2，均匀 +35 = 本执行者 20 块 + 并行 norm3 nop-dao 15 块）；`node tools/check-test-counts.mjs 2118,2079,2081,2123` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 合并语义契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。（复审归 ndsl4-reverifier，执行者不自签；日志 WI4 节已落 `docs/logs/2026/12-29.md`）
- [x] Proof: 复审 pass；`plan-check` exit 0。（执行窗口 plan-check exit 0 receipt integrity PASS pending-reverify 预期；复审复跑归 ndsl4-reverifier）

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。（执行窗口门禁全绿实测；复审归 ndsl4-reverifier）

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-ndsl4-1-1 exit=0 payload=e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06
- pass moon-check-all exec-ndsl4-1-2 exit=0 payload=e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06
- pass moon-fmt exec-ndsl4-1-3 exit=0 payload=e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06
- pass moon-test-all exec-ndsl4-1-4 exit=0 payload=e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06
- pass moon-test-member exec-ndsl4-1-5 exit=0 payload=e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06
- pass moon-info exec-ndsl4-1-6 exit=0 payload=e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06
- pass age-docs exec-ndsl4-1-7 exit=0 payload=e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06
- pass plan-check exec-ndsl4-1-8 exit=0 payload=e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06

- payload e8a974a6d4d7a3437e7f81af6f4f3f0e248289a29faa8da7d87f151a7e65ec06 base=dcbc9b8ee1f26ca8b355613b9c2fed47959aee60 paths=["docs/logs/2026/12-29.md","docs/plans/nop-dsl-compat/2026-12-29-8100-wi4-delta-merge-compat-plan.md","modules/nop-xdefs/README.mbt.md","modules/nop-xdefs/moon.mod","modules/nop-xdefs/src/delta/README.mbt.md","modules/nop-xdefs/src/delta/delta.mbt","modules/nop-xdefs/src/delta/delta_test.mbt","modules/nop-xdefs/src/delta/extends.mbt","modules/nop-xdefs/src/delta/json_delta.mbt","modules/nop-xdefs/src/delta/moon.pkg"]

## Independence Record

- Plan author: lead · Plan review: ndsl4-plan-reviewer · Executor: ndsl4-executor · 复审: ndsl4-reverifier · Closure audit: ndsl4-closure-auditor（互异、冷启动；与 ndsl3/norm3/nmod1/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

（评审者亲写：Closed Adjudication ①-⑦ 已由 ndsl4-plan-reviewer 落入本计划并就地修正 key 占位 `<评审定模块>`→`modules/nop-xdefs`、nop-delta 不重复交付对账与失败形态裁决；verdict pass。）

- dispatch review #review-20261229-8100-wi4-delta-merge-compat-plan-1-1e4a7c39 to ndsl4-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-8100-wi4-delta-merge-compat-plan-1-1e4a7c39
  （冷启动独立评审者亲写 Closed Adjudication ①-⑦：①上游锚 @`5b0e96ca` 祖先实测通过（HEAD `4d7034d038ee…`）——DeltaMerger.java:45-101（八算子/子节点隐式 MERGE_REPLACE :47-52/final 拒覆盖/NOT_ALLOW_MERGE）、OverrideHelper.java、XDslExtender.java:202-247/272-283（`super:{currentPath}`）/:303-310/:411-436/:475-483（gen-extends 删除/子节点先于 exp-extends/post-extends 末相）、XDslExtendPhase.java:21、DeltaJsonLoader.java:38-90 + JsonExtender.java:64-110（相对路径 :95-98/静态链 :104-110/处理后标记 replace :88-89）、DeltaResourceStore.java:37-38/139-146 + ResourceHelper.java:348（`_delta/{layer}/{same-path}` first-hit）；上游无 `XdlLoader` 类名，计划锚改实名；②DELIVERED vs DELTA——`modules/nop-delta`=ModelTable ORM 表原型（无 Add/Remove、非 XNode 合并器，README+delta.mbt 偏离登记在案）零交集不触碰不扩展；真实增量=nop-xdefs 新 `src/delta/` 四项（指令面/合并算子投影、base 解析接 WI3 LayeredVfs、DeltaJsonLoader/JsonExtender 面、失败形态+路径对应规则）；③失败形态逐分支——带 super=合并接受、漏 super=上游静默整文件替换故 MoonBit 同接受+登记响亮化（分歧表逐分支行+冻结契约测试，不做运行时 loud 拒绝）、base 缺失=loud `ERR_XDSL_NOT_FIND_SUPER_NODE` 族拒绝；④路径对应规则 `_delta/{layerId}/{原路径}` first-hit + `_` 前缀同目录相对 + `super:{currentPath}` + classpath base 层，层级挂载归 WI2 已交付面；⑤证据=已声明契约非 Driver-direct：dsl:xdef 5 case（extends-basic）/dsl:xmeta 2 case（`_NopFileRecord.xmeta` 相对 base）/xdsl 2 case 无 extends case，api-model/orm 0 active case watch-only，合同落 nop-xdefs 不 import nop-compat（WI3 ③ 同形）；⑥排除面确认；⑦单一 work item 2 phases。keys 占位已修正、Non-Goals 对齐⑥、Independence（ndsl4-* 五方互异零交集）/probe pin/Verification placement note 均就序。）

## Execution

- Executor: ndsl4-executor
- 2026-12-29（冷启动独立执行）：①上游复核——pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（`git cat-file -t`
  = commit 亲验）逐文件读毕 Closed Adjudication ①锚面：DeltaMerger.java:45-101
  （八分支 + :47-52 defNode 无子节点 defaultOverride=MERGE_REPLACE + :53-57 final
  拒覆盖 + :60-62 NOT_ALLOW_MERGE_BETWEEN + REMOVE→x:abstract :160-175 +
  mergeAttrs tagName 采纳 + :213-235 overrideMerge/boundedMerge + :176-206
  replace/prepend/append/mergeReplace/mergeSuper）、OverrideHelper.java
  （s_mapping 全表逐行含「存在问题」注释行 + getOverride 算子链 + 
  ERR_XDSL_INVALID_OVERRIDE_ATTR）、XDslExtender.java:202-247/272-283
  （`super` → `super:{currentPath}` + ERR_XDSL_SUPER_EXTENDS_NO_CURRENT_PATH +
  `none` 忽略 defaultExtends + csv）/303-310（gen-extends 处理后
  detach）/:411-436（extendsSub 子节点先处理）/:475-483（post-extends 确定性
  末相）、DeltaJsonLoader.java:38-90 + JsonExtender.java:64-110（静态链
  :104-110 + toAbsolutePaths :95-98 + 处理后 `x:override=replace` 标记
  :88-89 + cleanDelta）、DeltaResourceStore.java:37-38/139-146 +
  ResourceHelper.java:348（`/_delta/{layerId}{path}` 逐层 first-hit）+
  driver 契约 `nop-compat/suite/drivers/dsl/xdef.md` §b（5 case 含
  extends-basic）/`xmeta.md` §b（2 case `x:extends="_NopFileRecord.xmeta"`
  同目录相对 base）。②DELTA 落位（既有 `modules/nop-xdefs` model/parse/check
  三包零重做零触碰；`modules/nop-delta` ModelTable 原型零触碰）：新
  `src/delta/` 包四文件——`delta.mbt`（merge 八分支投影：def_has_child=false →
  子节点隐式 MERGE_REPLACE、x:final 拒覆盖 + for_prototype 豁免、归并 None →
  ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE、override_attr 非法文本 →
  ERR_XDSL_INVALID_OVERRIDE_ATTR、合并后 x:override 写回归并算子、REMOVE
  x:abstract 置位、mergeAttrs 标签采纳、mergeChildren 同标签配对递归）+
  `merged_override`（OverrideHelper.s_mapping 全表）+ `extends.mbt`
  （resolve_extends：csv/none/super→super:{currentPath} 空路径 loud、同目录
  相对绝对化（`_` 前缀承载）、extendsSub 子节点先处理、gen-extends 处理后
  删除（cp 求值 = 宿主排除，inline 源承接）、post-extends 末相、结果剥离
  x:extends；delta_layer_path = buildDeltaPath 形 + resolve_delta_first_hit
  逐层 first-hit 声明面；DeltaVfsLoader = WI2 ✓ LayeredVfs 挂载面接入
  （mounted-not-rebuilt，租户段前缀化挂载便捷门面 = WI3 VfsSchemaRegistry
  同形）+ 缺失 base loud ERR_XDSL_NOT_FIND_SUPER_NODE + `super:` 前缀剥离
  自路径装载）+ `json_delta.mbt`（json_resolve_extends/json_merge/
  json_clean_delta：静态链 merge、相对→绝对、处理后 x:override=replace
  标记、cleanDelta 去键）+ `README.mbt.md`（失败形态分歧表逐分支行——
  分支1 带 super=合并接受 ✅、分支2 漏 super=上游静默整文件替换 → MoonBit
  同接受 + 冻结契约测试（响亮化 = 登记面，无运行时 loud 拒绝）、分支3
  缺失 base = loud ERR_XDSL_NOT_FIND_SUPER_NODE ✅ + 保真/降级表 15 行）。
  ③证据：`delta_test.mbt` 20 test 块（归并表逐行、八分支/隐式 replace/final
  豁免、extends-basic 形、super 自路径、super 空路径、none 忽略 default、
  漏 super 静默整文件替换冻结形、缺失 base loud、gen/post 相位、子节点
  extends 先处理、xmeta 同目录相对 base 经 LayeredVfs、delta path 形 +
  first-hit、LayeredVfs 挂载接入、JSON 四面、invalid override）。④README
  同步：module README WI4 增量一面 + 依赖方向 delta 行、moon.mod
  description additive、delta 包 README；`moon info` mbti 再生（gitignore
  生成物，tracked 零 diff）。⑤全树门禁：moon check --deny-warn /
  --target all / moon fmt --check / moon test --target all（wasm 2118/2118 ·
  wasm-gc 2079=2075+4 · js 2081/2081 · native 2123=2121+2，均匀 +35 = 本
  执行者 20 块 + 并行 norm3 nop-dao session 15 块，零回退零失败）+
  `node tools/check-test-counts.mjs 2118,2079,2081,2123` exit 0；age-docs
  三检 / check-plan-receipt-format / plan-status --check（pending-reverify
  预期 exit 0）/ check-log-order exit 0；payload = commit-plan --snapshot
  固定点。偏差：①门禁窗口与并行 norm3（nop-dao，非本 touch surface）共享
  全树 gate，其 orm_session_wbtest.mbt 在途未阻断本轮门禁终态全绿；②suite
  侧零触碰（契约函数不 import nop-compat，WI3 ③ 同形；driver 证据 = 已声明
  dsl:xdef/dsl:xmeta 契约形对照，api-model/orm 0 active case watch-only
  未作证据）；③`nop-delta` 零触碰（ adjudication ② DELIVERED 零交集）；
  ④Phase 2 复审未自签——归 ndsl4-reverifier。未 commit（交付归
  coordinator）。


- 2026-12-29：复审 pass #reverify-ndsl4-reverifier-1-1d350791（ndsl4-reverifier 冷启动独立，零编辑）：上游逐文件复读全锚（DeltaMerger:45-101 子隐式 MERGE_REPLACE:47-52/final:53-57+forPrototype 豁免/REMOVE→x:abstract；OverrideHelper s_mapping 含 4「存在问题」行全投影+INVALID_OVERRIDE_ATTR:138；XDslExtender super:{currentPath}+none 清除+gen-extends detach+extendsSub child-first+post-extends 末相；DeltaJsonLoader+JsonExtender rel→abs+replace 标记:88-89；DeltaResourceStore+ResourceHelper:348 first-hit）；落地 spot-check 逐面过（八算子/归并表/extends 链序/JSON 差量/_delta 路径/DeltaVfsLoader 挂载复用 WI2 LayeredVfs/漏 super 接受+冻结契约测试 delta_test.mbt:390/410/623+缺 base loud ERR_XDSL_NOT_FIND_SUPER_NODE）；零触碰实证（nop-delta diff 空/nop-xdefs 零 nop-compat import/suite 零触碰/mbti 零 tracked diff）；门禁实跑全绿 RAW（2118/2079=2075+4/2081/2123=2121+2=ndsl4+20+norm3+15 归因一致、counts/log-order）；snapshot payload=1d350791ce221ee9… base=9e11d2e——对声明 d319008f 漂移已归因共享 docs/logs norm3 并发 append（偏差① 预登记），计划/代码 8 路径与声明一致，fixed-point 由收口时刻快照裁定
## Closure
- dispatch audit #audit-ndsl4-closure-auditor-1-e8a974a6 to ndsl4-closure-auditor
- 形态偏差登记（收口）：`docs/logs/2026/12-29.md` 的 WI4 日志节已随并行 orm-compat WI2 交付提交（e7650f1a）先行落盘，本提交按 commit-plan 「paths 须恰为变更文件」规则排除该不变路径，仅承载计划回执规范化（lesson-10 renewal 至 336f8d69 定点）+ 8 个 nop-xdefs 交付文件。内容完整性与 10 路径快照复算一致（复审者 1d350791/审计者 eb0e49e1 链在案）。

- accepted #audit-ndsl4-closure-auditor-1-e8a974a6: 2026-12-29 WI4 x:extends 继承与 Delta 合并语义兼容 冷启动独立收口审计 pass（ndsl4-closure-auditor 冷启动零编辑，五方互异，HEAD 9e11d2e）：snapshot 10 声明路径复现 payload=336f8d6959ad97ab21060e4fce014767b3591c5e1dc195c0b0f3e1c311ab2841 base=9e11d2e（收口规范化后稳定定点——d319008f/1d350791/eb0e49e1 为执行/复审/收口时点历史值，漂移链=共享 docs/logs norm3 并发 append+coordinator 回执编辑，lesson-10 renewal 在案）；实质抽检全 pass（合并八分支投影含子隐式 MERGE_REPLACE+final guard forPrototype 豁免；OverrideHelper s_mapping 全表含 4「存在问题」行；extends 链序 super:{currentPath}+gen detach+post 末相；JSON 差量 rel→abs+replace 标记；_delta 逐层 first-hit 挂载复用 WI2 LayeredVfs；失败形态分支2 漏 super=接受+冻结契约测试 delta_test.mbt:390/410/623 无运行时 loud、分支3 缺 base loud ERR_XDSL_NOT_FIND_SUPER_NODE；nop-delta 零触碰 diff 空；nop-xdefs 零 nop-compat import grep 零命中；suite 零触碰）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-ndsl4-reverifier-1-1d350791 含漂移归因、Draft Review canonical、Executor 行、Independence 五方、plan-check exit 0、receipt-format 4 plans 0 malformed）；复跑 moon check --deny-warn(236 tasks)/check-all/fmt exit 0、test-all 2118/2079=2075+4/2081/2123=2121+2（=ndsl4+20+norm3+15 归因一致）、成员级+counts+log-order exit 0。roadmap WI4 勾选 post-commit（payload 外）。 payload=336f8d6959ad97ab21060e4fce014767b3591c5e1dc195c0b0f3e1c311ab2841 ownership=whole-files



## Deferred But Adjudicated

（真实 IO → 宿主；codegen → 其它 WI；未声明 surface driver → 后续）
