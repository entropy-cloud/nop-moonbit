---
status: active
mission: nop-dsl-compat
work-item: WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-7100-wi3-xdef-schema-validation-plan XDef/XDSL 加载与 schema 校验兼容

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` WI3；Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`
> Related: deps nop-kernel-runtime WI13 ✓（xdef/xschema 面）+ parity-acceptance WI1 ✓；Deliverable：`modules/nop-xdefs/` 校验契约扩展（评审对账既有 xdef module 命名）。评审须对账已交付 xdef/xschema 面并锚上游 validate 通道外部契约（`{exitCode, files:[{file,status}], summary}`、两类拒绝形态、`unknown-model-file-type`、多文件混合逐文件形态）。

## Current Baseline

- moon.work 62 members；runner adapter ✓；dsl WI2 ✓（VFS 契约——classpath VFS base 不随 case 遮蔽的锚面）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-xlang/nop-xdef 源（元素/属性允许集、必填/默认值/基数/类型转换、union subtype、约束、未知项策略、`x:schema` 元模型解析）+ `nop-compat` cli validate 驱动面。
- 已交付：xdef/xschema 相关 module（评审者定位精确 module 名与既有校验面）。

### Closed Adjudication（冷启动评审封闭裁决 ①-⑦）

① 上游逐文件锚 @`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（本评审实测 `git merge-base --is-ancestor` 对工作树 HEAD `4d7034d038ee…` 通过）：
- 元素/属性允许集 + 必填 + 基数 + 未知项策略：`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xdef/parse/XDefinitionParser.java:374`（`keys.MANDATORY` attrBoolean 解析）→ `:438`（setXdefMandatory）；`io/nop/xlang/xdef/impl/XDefNode.java:285`（unknownAttr 面）；`io/nop/xlang/xdef/impl/XDefRefResolver.java:99`（`ERR_XDEF_UNKNOWN_DEFINITION_REF` 显式拒绝）；`XLangErrors.java:879`（unknown-definition-ref 错误码）+ `:977`（`ERR_XDEF_UNKNOWN_STD_DOMAIN`，`xdef/domain/IStdDomainRegistry.java:16` 抛出）。
- 类型转换 std domain：`io/nop/xlang/xdef/domain/ConverterStdDomainHandler.java:10-30`（ITypeConverter 经 SysConverterRegistry）+ `CheckStdDomainHandler.java`。
- union subtype / cardinality / 必填 / 字典约束（实例侧 xschema）：`io/nop/xlang/xmeta/validate/SchemaBasedValidator.java:51-52`（isUnionSchema→validateUnion）、`:99-114`（union subtype 判别 prop 缺失=ERR_SCHEMA_UNION_SUB_TYPE_PROP_IS_EMPTY / 无子定义=ERR_SCHEMA_UNION_NO_SUB_SCHEMA_DEFINITION，getUnionSubSchema `:213-225`）、`:141-146`（validateCollection 基数）、`:162-164`（isMandatory→ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY）、`:88`（ERR_SCHEMA_PROP_VALUE_NOT_IN_DICT）；错误码全集见 `SchemaBasedValidator.java:35-40` import 面。
- `x:schema` 元模型解析（classpath VFS base）：`io/nop/xlang/xdsl/AbstractDslParser.java:274-295`（ResourceComponentManager.instance() 加载链 + collectDepends）；外部错误定位 `nop-kernel/nop-core/.../exceptions/ErrorMessageManager.java` + i18n 面 `nop-runner/nop-cli-core/src/main/resources/_vfs/i18n/{en,zh-CN}/nop-cli-errors.i18n.yaml`（`unknown-model-file-type` en:246 / zh-CN:340）。
- validate 通道驱动：`nop-kernel/nop-kernel-cli/src/main/java/io/nop/kernel/cli/commands/KernelCliValidateCommand.java:42/45`（逐文件 `[OK]`/`[FAIL]` 打印）、`:58/61`（`Validation completed:` summary 两形态）；未注册模型类型错误码 `nop-kernel/nop-core/.../CoreErrors.java:382`（`nop.err.core.component.unknown-model-file-type`）。suite 契约面：`nop-compat/suite/drivers/dsl/xdef.md` §b（`{exitCode, files:[{file,status}...], summary}` json-normalized、两类拒绝形态、classpath-VFS-base 不随 case 遮蔽 §b、多文件混合 §b、§d not-run 口径）+ `drivers/dsl/xdsl.md` §a（xwf channel-gap `unknown-model-file-type` 冻结口径）。

② DELIVERED vs DELTA 对账：**唯一已交付 module = `modules/nop-xdefs`**（module map §6 `nop-xdefs` 行：model/parse/check 三包 36 测试、四后端绿；全树无 `nop-xcore`/`nop-xdef` 单数形——不新建、不改名）。已交付面（`src/check/pkg.generated.mbti`）：compile→CompiledXDef、validate_instance、StdDomainRegistry（String/Int/Bool 三域）、check 五族约束；`src/check/check.mbt:274-317`（mandatory attr / unknown-attr+check-ns 策略）、`:320-327`（union cardinality）、`:368`（unknown-tag 策略）；`src/parse/parse.mbt:396-482`（x:schema 面经 schema_url~ 注入、`root_attr_schema` 对应上游 XDslKeys.SCHEMA）。既有**零覆盖增量**＝（a）xschema 实例侧语义投影（union subtype 判别、字典约束、集合基数、mandatory 属性全谱，对齐 SchemaBasedValidator 错误形态）；（b）`x:schema` 元模型解析走 nop-vfs LayeredVfs 声明面（schema_url 注入升级为 VFS 资源解析 + base 不被 case 输入遮蔽）；（c）validate 通道外部契约投影（exitCode/逐文件 status/summary/unknown-model-file-type/多文件混合）；（d）外部错误定位契约形（错误码化，i18n 文本渲染=宿主）。xmeta 实体映射/XDefMergeLoader 合并=既有 Deferred 不动（归 WI4/WI5）。

③ validate 通道契约落位：契约本体落 `modules/nop-xdefs` 校验函数（纯契约，不 import nop-compat）；driver 对接按 suite **已声明** `dsl` surface 执行——`dsl:xdef`（5 case：extends-basic/coder-record-file/coder-prompts/error-malformed-xml/error-unknown-schema）+ `dsl:xdsl`（2 case：wf-dingflow-xlib-load/wf-conditional-branch-cli-gap channel-gap），driver 契约 = `drivers/dsl/xdef.md`/`xdsl.md`；`.xwf` 等 kernel-cli 未注册类型仅冻结 `unknown-model-file-type` 拒绝形态（roadmap Current Baseline 通道缺口口径），成功加载形态不得宣称。无 `drivers/cli/validate.md` 独立契约文件——validate 信封由 dsl/xdef.md §b 承载，不另立 cli driver。

④ classpath-VFS-base 不遮蔽语义 vs 已交付 nop-vfs 面：上游 case 输入逐字节复制进工作区、base `/nop/schema/*.xdef` 经 jar 内置 classpath VFS 解析、case 不携带 base 副本（xdef.md §b）；MoonBit 形＝nop-vfs LayeredVfs 两层挂载——base 层挂内置元模型声明面（注入闭包），case 层独立挂载且解析 `x:extends`/`x:schema` base 时仅查 base 层（case 资源永不遮蔽 base），nop-xdefs 经 `src/check/check.mbt:13` load_schema 槽位接入该 LayeredVfs 闭包。

⑤ 排除面：真实 classpath 扫描/jar 装载（宿主）；codegen 生成面（WI 范围外）；i18n 文本渲染（宿主）；xmeta 实体映射/XDefMergeLoader（Deferred 归 WI4/WI5）；未声明 surface driver（Non-Goals/Deferred 已载，不重述）。

⑥ 工作量裁决：单一 work item 不拆分——增量集中于 `modules/nop-xdefs` 一模块校验契约面 + dsl driver 契约证据，phases 1-2 两相就序，远低于拆分阈值。

⑦ 通道缺口如实登记：xwf 成功加载在本通道不可达（xdsl.md §a 实测），按 channel-gap 显式登记不伪装成 DSL 语义失败；无 active case 的语义面不构成兼容声明（roadmap Cross-Cutting 口径）。

## Goals

- 增量落位（评审定：扩展既有 `modules/nop-xdefs`——唯一已交付 xdef module，全树无 nop-xcore/nop-xdef 单数形——+ 证据面）：
  - schema 校验契约投影：元素/属性允许集、必填/默认值/基数/类型转换、union subtype、约束、未知项策略、`x:schema` 元模型解析（classpath VFS base 不随 case 遮蔽——对齐 dsl WI2 VFS 面）、接受/拒绝与外部错误定位。
  - validate 通道外部契约：`{exitCode, files:[{file,status}], summary}`、格式错与未知/缺失 base 两类拒绝形态、未注册模型类型 `unknown-model-file-type` 显式拒绝、多文件混合 OK+FAIL 逐文件形态。
  - 证据：校验契约测试族（含 dsl surface driver 落位如 suite 已声明对应契约——评审核实）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 classpath 扫描（宿主）；codegen 生成面（其它 WI）；其它 surface driver（除非 suite 已声明）。

## Task Route

- Type: `implementation`（XDef/XDSL 校验契约扩展）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-29-7100-wi3-xdef-schema-validation-plan.md` |

## Phase 1 — 校验契约 + 证据 + 全树验证

Targets: `modules/nop-xdefs`, owner doc 状态同步, 本计划

- [x] Add: schema 校验契约投影 + validate 通道契约 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 校验契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。（复审归 ndsl3-reverifier，执行者不自签）
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。（执行窗口门禁全绿实测；复审复跑归 ndsl3-reverifier）

## Verification

- pass moon-check exec-ndsl3-1-1 exit=0 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a
- pass moon-check-all exec-ndsl3-1-2 exit=0 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a
- pass moon-fmt exec-ndsl3-1-3 exit=0 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a
- pass moon-test-all exec-ndsl3-1-4 exit=0 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a
- pass moon-test-member exec-ndsl3-1-5 exit=0 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a
- pass moon-info exec-ndsl3-1-6 exit=0 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a
- pass age-docs exec-ndsl3-1-7 exit=0 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a
- pass plan-check exec-ndsl3-1-8 exit=0 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a

（注记：moon-test-all RAW 尾行——wasm `Total tests: 1999, passed: 1999, failed: 0.` ·
wasm-gc `Total tests: 1960, passed: 1956, failed: 0, unsupported: 4.` ·
js `Total tests: 1962, passed: 1962, failed: 0.` ·
native `Total tests: 2004, passed: 2002, failed: 0, unsupported: 2.`
（对 ndb2 基线 1955/1916=1912+4/1918/1960=1958+2 四后端一致 +44 零回退——
本执行者 +19（nop-xdefs check 包 36→55 test 块：xschema 10 + VFS 解析 4 +
通道契约 5）+ 并行在途执行者 +25（nop-biz/nop-dao 未跟踪在途文件，非本 WI
面），零失败）。moon-test-member（cd modules/nop-xdefs）在 workspace 内解析为
全量口径，RAW 尾行与 moon-test-all 四 target 逐位一致（lesson 09 计数口径）。
check-test-counts 以新计数 `1999,1960,1962,2004` 实跑 exit 0（roadmap 基线
doc 更新归 coordinator）。moon-info（nop-xdefs）mbti 再生幂等零意外 diff。
age-docs = check-doc-references / check-doc-timeliness / check-docs-garbled
--blocking 三检查；plan-check = plan-status --check 回执落盘后复跑
（pending-reverify 预期）。）

- payload 655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a base=16264e1fd4a7bfb4942224bc99ee8895277288f0 paths=["docs/logs/2026/12-29.md","docs/plans/nop-dsl-compat/2026-12-29-7100-wi3-xdef-schema-validation-plan.md","modules/nop-xdefs/README.mbt.md","modules/nop-xdefs/moon.mod","modules/nop-xdefs/src/check/README.mbt.md","modules/nop-xdefs/src/check/check_wi3_test.mbt","modules/nop-xdefs/src/check/moon.pkg","modules/nop-xdefs/src/check/schema_vfs.mbt","modules/nop-xdefs/src/check/validate_channel.mbt","modules/nop-xdefs/src/check/xschema.mbt"]

## Independence Record

- Plan author: lead · Plan review: ndsl3-plan-reviewer · Executor: ndsl3-executor · 复审: ndsl3-reverifier · Closure audit: ndsl3-closure-auditor（互异、冷启动；与 ndsl2/ndb2/norm1/nsr1/ndb1/neng1/ndsl1/npar 全部互异）

## Draft Review Record

（评审者亲写：Closed Adjudication ①-⑦ 已由 ndsl3-plan-reviewer 落入本计划并就地修正 key 占位 `<评审定模块>`→`modules/nop-xdefs` 与模块对账；verdict pass。）

- dispatch review #review-20261229-7100-wi3-xdef-schema-validation-plan-1-b4e19c07 to ndsl3-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-7100-wi3-xdef-schema-validation-plan-1-b4e19c07
  （冷启动独立评审者亲写封闭裁决 ①-⑦ 入计划：①上游逐文件锚 @`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（实测 `merge-base --is-ancestor`=true，HEAD `4d7034d038ee…`）——XDefinitionParser.java:374/438（mandatory）、XDefRefResolver.java:99 + XLangErrors.java:879/977（未知项/stdDomain 显式拒绝）、ConverterStdDomainHandler.java:10-30（类型转换）、SchemaBasedValidator.java:51-52/99-114/141-146/162-164/88（union subtype/基数/必填/字典约束）、AbstractDslParser.java:274-295（x:schema 经 ResourceComponentManager classpath VFS）、KernelCliValidateCommand.java:42/45/58/61（逐文件 status + `Validation completed:` summary）、CoreErrors.java:382（unknown-model-file-type）+ nop-cli-errors.i18n.yaml en:246/zh-CN:340（外部错误定位）、suite drivers/dsl/xdef.md §b + xdsl.md §a（validate 信封与 channel-gap）；②DELIVERED vs DELTA——唯一已交付 module=`modules/nop-xdefs`（module map §6：model/parse/check 三包 36 测试；全树无 nop-xcore/nop-xdef 单数形），既有面 compile/validate_instance/StdDomainRegistry 三域/check 五族/union cardinality/unknown-attr-tag 策略零重做，增量四项=xschema 实例侧投影、x:schema 解析接 nop-vfs LayeredVfs（base 不遮蔽）、validate 通道契约投影、错误码化定位；③契约落 modules/nop-xdefs 校验函数（不 import nop-compat），driver 按 suite 已声明 dsl surface：dsl:xdef 5 case + dsl:xdsl 2 case（无独立 drivers/cli/validate.md，信封由 xdef.md §b 承载）；④base 层/case 层双层挂载、base 解析仅查 base 层、经 check.mbt load_schema 槽位接入；⑤排除面确认（classpath 扫描/i18n 渲染=宿主、xmeta/XDefMergeLoader=Deferred 归 WI4/WI5）；⑥单一 work item 不拆分；⑦xwf channel-gap 如实登记。keys/Non-Goals/Independence（ndsl3-* 五方互异，与 ndsl2/ndb2/norm1/nsr1/ndb1/neng1/ndsl1/npar 零交集）/probe pin（祖先已验）/Verification placement note 均就序。）
## Execution

- Executor: ndsl3-executor
- 2026-12-29（冷启动独立执行）：①上游复核——pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（工作树 HEAD
  `4d7034d038ee…` 为其后代）逐文件读毕裁决①锚面（XDefinitionParser.java:374/438、
  XDefNode.java:285、XDefRefResolver.java:99、XLangErrors.java:879/977、
  ConverterStdDomainHandler.java:10-30、SchemaBasedValidator.java:51-52/88/99-114/
  141-146/162-164/213-225、AbstractDslParser.java:274-295、
  KernelCliValidateCommand.java:42/45/58/61、CoreErrors.java:382）+ driver 契约
  `nop-compat/suite/drivers/dsl/xdef.md` §b / `xdsl.md` §a。②DELTA 落位（既有
  `modules/nop-xdefs` model/parse/check 三包 36 test 零重做）：增量① xschema
  实例侧投影 `src/check/xschema.mbt`（validate_xschema 判别序 union→obj→list→
  map-value→simple、错误码常量逐字面、`"*"` unknown-item 回落、默认值补位、
  DictIndex/SchemaValidator 注入契约、xschema_from_definition 桥接投影）；
  增量② x:schema VFS 解析 `src/check/schema_vfs.mbt`（VfsSchemaRegistry 经
  nop-vfs LayeredVfs base 层注入闭包接 load_schema 槽位 + CaseWorkspace 独立
  case 层 + resolve_instance_schema 链；BASE-NOT-SHADOWED 结构保证 + 负例
  测试冻结）；增量③ validate 通道契约 `src/check/validate_channel.mbt`
  （ValidateResult 信封 + summary 两形态逐字面 + 三拒绝形 +
  unknown-model-file-type 钉定）；增量④ xwf channel-gap 仅冻结拒绝形。
  ③证据：`check_wi3_test.mbt` 19 test 块（全内联 fixture）；dsl driver =
  suite 已声明 `dsl:xdef` 5 case + `dsl:xdsl` 2 case 契约形投影
  （registry_generated dsl surface 已登记），零触碰 suite.json/
  registry_generated/embed。④README 同步：module README 包布局 WI3 三面 +
  保真降级表 5 新行 + check 包 README WI3 节；`moon info` mbti 再生。
  偏差：`moon.mod` additive 一行 `entropy-cloud/nop-vfs@0.1.0` + check/
  moon.pkg additive `nop-vfs/{path,store,vfs}`/`nop-core/value`（增量②消费
  所需，additive-only）。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-ndsl3-reverifier-1-dff8edbf（ndsl3-reverifier 冷启动独立，零编辑）：DELTA(1)-(4) 逐项对照上游 @5b0e96ca 亲验一致（xschema 投影判别序/错误码逐字面 6 码/get_union_sub_schema 逐字含「命中也先记 unknown」语义/mandatory 默认补位；BASE-NOT-SHADOWED 结构成立+负例冻结 :414；validate 信封+summary 两形态逐字面 :58/:61+unknown-model-file-type 逐字=CoreErrors:382+i18n 双语亲验+混合 OK+FAIL+xwf channel-gap 冻结诚实）；既有面零触碰/suite 零 diff/零 nop-compat import；偏差①-④核实成立；门禁独立复跑全绿（1999/1960=1956+4/1962/2004=2002+2 零失败、member 同数、info 幂等、counts/log-order）；snapshot payload=dff8edbf40650bb8432f42a45964cf74e7817592841d6bcd39700219db2b36a1 base=16264e1——对计划 299d837f 漂移=共享 docs/logs 被 norm2 并发 append +10 行（其余 9 路径零变化），fixed-point 由收口时刻快照裁定
## Closure
- dispatch audit #audit-ndsl3-closure-auditor-1-655d1212 to ndsl3-closure-auditor
- accepted #audit-ndsl3-closure-auditor-1-655d1212: 2026-12-29 WI3 XDef/XDSL 校验兼容 冷启动独立收口审计 pass（ndsl3-closure-auditor 冷启动零编辑，五方互异，HEAD 16264e1）：snapshot 10 声明路径逐位复现 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a base=16264e1（与 coordinator 快照 bit-identical；299d837f/dff8edbf 为执行/复审时点历史值——漂移链归因共享 docs/logs norm2 并发 append 在案，lesson-10 renewal）；实质抽检全 pass（xschema 判别序+错误码常量逐字 xschema.mbt:16-43 含上游行锚；BASE-NOT-SHADOWED 负例冻结 check_wi3_test.mbt:414+双层结构保证 schema_vfs.mbt:6-21；validate 信封 summary 两形态逐字断言 :510,:533,:554,:599+exit 0/1+逐文件 [OK]/[FAIL]；unknown-model-file-type 逐字 validate_channel.mbt:76=CoreErrors.java:382 锚+测试 :612；xwf channel-gap :588 诚实冻结；19 新测试块 36→55 一致）；回执面 pass（8 pass 行语法/落位、proof 行格式合规、复审回执 #reverify-ndsl3-reverifier-1-dff8edbf 含漂移归因、Draft Review canonical #…-b4e19c07、Executor 行、Independence 五方显式零重叠、log WI3 节 :3 双节完整无 race 损伤、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn（全树含 norm2 在途文件——绿）/scoped fmt/age-docs 三检 exit 0、nop-xdefs js 1962/1962；无 findings。roadmap WI3 勾选 post-commit（payload 外）。 payload=655d12125b3b9318ca674f81e10eacddb3ad986c138f2fed9bed44a5a246366a ownership=whole-files



## Deferred But Adjudicated

（真实 classpath 扫描 → 宿主；codegen → 其它 WI；未声明 surface driver → 后续）
