---
status: active
mission: nop-engine-compat
work-item: WI5
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-9800-wi5-engine-platform-data-compat-plan 平台数据引擎外部兼容

> Source: `docs/roadmaps/nop-engine-compat-roadmap.md` WI5；Owner: `docs/moonbit-guide/05-nop-platform/remaining-modules.md`
> Related: deps 全部已交付（engines-formats WI12/13/14/16/17/18 ✓ + parity WI1 ✓）；Deliverable：平台数据引擎兼容证据 + 宿主降级声明。评审须对账已交付 modules/nop-sys（WI12）/nop-dyn（WI13）/nop-metadata（WI14）/nop-datav（WI16）/nop-file（WI17）/nop-credential（WI18）既有测试块并锚上游实名文件——DELTA 为真实残留缺口。

## Current Baseline

- moon.work 64 members；engines-formats WI12-WI18 ✓（六 module 已交付）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-sys 序列/字典/i18n/Maker-Checker 审批状态/锁；nop-dyn 动态表单/实体；nop-metadata 语义/血缘/质量；nop-datav Dashboard/Screen/AlertRule/ReportTask 配置与快照模型；nop-file 元数据；nop-credential 凭证/授权判定与 OAuth 流程宿主边界。评审者逐 module 逐文件实名锚定并对账既有面（`grep -c '^test '` 计数）。

## Closed Adjudication（评审裁定，cold-start 独立评审 neng6-plan-reviewer，2026-12-29）

上游 pin 复核：`git merge-base --is-ancestor 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 HEAD` → OK（worktree HEAD `b735923c…`），祖先关系成立，契约锚沿用该 pin。

### (a) 逐 module 上游实名文件锚（均实存于 pin @ 5b0e96ca）

| module | 上游锚文件（`nop-entropy` 相对路径） | 语义面 |
| --- | --- | --- |
| nop-sys | `nop-sys/nop-sys-service/src/main/java/io/nop/sys/service/entity/NopSysSequenceBizModel.java`、`NopSysDictBizModel.java`、`NopSysI18nBizModel.java`、`NopSysMakerCheckerRecordBizModel.java`、`NopSysLockBizModel.java` | 序列/字典/i18n/Maker-Checker 审批状态/锁 |
| nop-dyn | `nop-dyn/nop-dyn-service/src/main/java/io/nop/dyn/service/entity/NopDynEntityMetaBizModel.java`、`NopDynDomainBizModel.java`、`NopDynEntityRelationBizModel.java` | 动态实体元模型/域/关系 |
| nop-metadata | `nop-metadata/nop-metadata-service/src/main/java/io/nop/metadata/service/quality/MetaQualityScorer.java`、`quality/QualityRuleJudgment.java`、`entity/NopMetaSemanticTypeBizModel.java`、`entity/NopMetaLineageEdgeBizModel.java` | 语义/血缘/质量 |
| nop-datav | `nop-datav/nop-datav-service/src/main/java/io/nop/datav/service/entity/NopDatavDashboardBizModel.java`、`NopDatavScreenBizModel.java`、`NopDatavAlertRuleBizModel.java`、`NopDatavReportTaskBizModel.java`、`NopDatavDashboardSnapshotBizModel.java`、`alert/AlertEvaluator.java`、`alert/AlertThresholdComparator.java` | Dashboard/Screen/AlertRule/ReportTask 配置与快照模型 |
| nop-file | `nop-file/nop-file-dao/src/main/java/io/nop/file/dao/entity/NopFileRecord.java`、`nop-file/nop-file-api/src/main/java/io/nop/file/api/crud/NopFileRecordApi.java` | 文件元数据 |
| nop-credential | `nop-credential/nop-credential-dao/src/main/java/io/nop/credential/dao/entity/NopCredentialAuth.java`、`nop-credential/nop-credential-service/src/main/java/io/nop/credential/service/oauth/OAuthFlowService.java`、`service/oauth/OAuthTokenClient.java` | 凭证/授权判定；OAuth 流程 = 宿主边界 |

### (b) DELIVERED vs DELTA（`grep -rc '^test ' --include='*.mbt'` 实测，2026-12-29）

| module | DELIVERED test blocks（文件:数） | DELTA 本 WI 限界切片（最高价值语义缺口，≤2 块/module） | 残留 → 载体 |
| --- | --- | --- | --- |
| nop-sys | 32（`src/sysm/sysm_wbtest.mbt`:16、`src/serial/serial_wbtest.mbt`:16） | Maker-Checker 审批状态机迁移语义 + 锁租约边界断言 | sequence/dict/i18n CRUD 重复面 → 零重做（已交付块覆盖）；web 层 → 宿主 |
| nop-dyn | 18（`src/model/model_wbtest.mbt`:6、`src/val/val_wbtest.mbt`:12） | 动态实体元模型域/关系约束投影（对 `NopDynEntityMetaBizModel`/`NopDynEntityRelationBizModel`） | 动态表单页面渲染/文件/SQL/codegen → 宿主或后续 WI |
| nop-metadata | 32（`src/quality/quality_wbtest.mbt`:13、`src/lineage/lineage_wbtest.mbt`:19） | 质量评分与规则判定语义投影（对 `MetaQualityScorer`/`QualityRuleJudgment`） | SQL 血缘抽取（`SqlColumnLineageExtractor`）→ 宿主 SQL 解析依赖；调度/checkpoint → 宿主 |
| nop-datav | 17（`src/model/datav_wbtest.mbt`:17） | AlertRule 评估/阈值比较语义 + 快照投影断言（对 `AlertEvaluator`/`AlertThresholdComparator`/`NopDatavDashboardSnapshotBizModel`） | 调度/通知/导出/stuck 扫描/ChatBI executor → 宿主 |
| nop-file | 12（`src/model/model_wbtest.mbt`:12） | `NopFileRecord` 元数据生命周期状态断言 | 内容字节存取/VFS → 宿主 |
| nop-credential | 22（`src/model/model_wbtest.mbt`:22） | 凭证/授权判定状态模型契约（对 `NopCredentialAuth`/`CredentialCipher` 决策面） | **OAuth 流程全量（`OAuthFlowService`/`OAuthTokenClient`）→ 宿主边界声明行，不落测试**；KMS/vault → 宿主 |

DELTA 总限界：全 WI ≤ 12 个新 test 块（每 module ≤ 2），既有 133 块零重做、零删改。

### (c) 证据形式

- 每 DELTA 切片 ≥1 个契约测试块，注入闭包先例形（闭包注入依赖、断言上游 pin 语义的状态迁移/判定结果），落对应 module 既有 `*_wbtest.mbt` 或新增同名 `*_wbtest.mbt`。
- 宿主降级声明：README fidelity 表逐 module 一行（OAuth/调度/导出/血缘 SQL 抽取/VFS → 宿主）。

### (d) 排除

真实外部系统与网络 OAuth 流程（宿主）；调度/通知/导出/并发扫描；字节级报表导出；ChatBI executor；上游 web/biz CRUD 层重复面。

### (e) 工作量边界

单 work item（WI5）、单计划、两阶段、六 module、DELTA ≤ 12 test 块 + README/INV 更新。不横跨多计划。

## Goals

- 增量落位（评审逐 module 对账后定 DELTA——既有块零重做，残留按价值限界或显式 defer 至宿主/WI 载体）：
  - 六 module 真实语义缺口投影 + 宿主降级声明行（README fidelity 表）。
  - 证据：兼容契约测试族（注入闭包先例形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实外部系统/OAuth 流程（宿主）；其它 surface driver；已交付面重复。

## Task Route

- Type: `implementation`（平台数据引擎契约扩展）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `for m in nop-sys nop-dyn nop-metadata nop-datav nop-file nop-credential; do (cd modules/$m && moon test --target all) || exit 1; done` |
| `moon-info` | `for m in nop-sys nop-dyn nop-metadata nop-datav nop-file nop-credential; do (cd modules/$m && moon info) || exit 1; done` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-29-9800-wi5-engine-platform-data-compat-plan.md` |

## Phase 1 — 契约扩展 + 证据 + 全树验证

Targets: 评审定模块集, owner doc 状态同步, 本计划

- [x] Add: 六 module 语义缺口投影 + 宿主降级声明 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约扩展就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-neng6-1-1 exit=0 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f
- pass moon-check-all exec-neng6-1-2 exit=0 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f
- pass moon-fmt exec-neng6-1-3 exit=0 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f
- pass moon-test-all exec-neng6-1-4 exit=0 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f
- pass moon-test-member exec-neng6-1-5 exit=0 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f
- pass moon-info exec-neng6-1-6 exit=0 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f
- pass age-docs exec-neng6-1-7 exit=0 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f
- pass plan-check exec-neng6-1-8 exit=0 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f
- payload 1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f base=e48ae5a0650a84b3e7dbb85161bcf77023e1f523 paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/remaining-modules.md","docs/plans/nop-engine-compat/2026-12-29-9800-wi5-engine-platform-data-compat-plan.md","modules/nop-credential/README.mbt.md","modules/nop-credential/src/model/model_wbtest.mbt","modules/nop-datav/README.mbt.md","modules/nop-datav/src/model/datav_wbtest.mbt","modules/nop-dyn/README.mbt.md","modules/nop-dyn/src/val/val_wbtest.mbt","modules/nop-file/README.mbt.md","modules/nop-file/src/model/model_wbtest.mbt","modules/nop-metadata/README.mbt.md","modules/nop-metadata/src/quality/quality_wbtest.mbt","modules/nop-sys/README.mbt.md","modules/nop-sys/src/sysm/sysm_wbtest.mbt"]

## Independence Record

- Plan author: lead · Plan review: neng6-plan-reviewer · Executor: neng6-executor · 复审: neng6-reverifier · Closure audit: neng6-closure-auditor（互异、冷启动；与 neng5/norm6/napi1/nmod5/nmod4/nmod3/nmod2/nmod1/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr2/nsr1/ndb4/norm4/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-9800-wi5-engine-platform-data-compat-plan-1-962a716b to neng6-plan-reviewer

- 2026-12-29：iteration 1，共识 pass #review-20261229-9800-wi5-engine-platform-data-compat-plan-1-962a716b
  （cold-start 独立评审：上游 pin 祖先已验 @5b0e96ca；六 module 上游实名锚逐文件核存；DELIVERED 133 块对账（nop-sys 32 / nop-dyn 18 / nop-metadata 32 / nop-datav 17 / nop-file 12 / nop-credential 22），DELTA 限界 ≤12 块/残留显式载体；OAuth 流程判宿主；单 work item、`moon-test-member`/`moon-info` 占位符已裁定为六 module 并跑；判定 pass。）

## Execution

- Executor: neng6-executor

- 2026-12-29：neng6-executor 执行（cold-start 独立执行者）：六 module DELTA 12 块（每 module 2，注入闭包先例形，真实时间/存储/网络=注入闭包）——nop-sys sysm_wbtest（Maker-Checker 状态机走查：注入时钟+批复策略闭包、双终态 ENotPending、REJECTED 回调、version 单调；锁租约边界 now==expireAt 放行/过一 tick ELeaseExpired/旧 version 释放条件删除 0 行面）+ nop-dyn val_wbtest（`project_entity` fail-closed 门序：表名→属性名→默认值→未知类型逐门实名 offender；dynPropMapping 真表普通列投影无别名/EAV）+ nop-metadata quality_wbtest（注入 actualValue 闭包四态走查全字段填充 + Regex/CustomSql 守卫门序）+ nop-datav datav_wbtest（AlertThresholdComparator 边界真值表 v==t/v==t2 逐操作符 + 单点区间 + 错误门序 value/threshold 先于操作符分派）+ nop-file model_wbtest（元数据生命周期：注入时钟/哈希闭包上传填装→delFlag 逻辑删除元数据保留；originFileId 去重键面空 origin 不共享）+ nop-credential model_wbtest（grant 链序缺行>已删>user-scope、NULL delFlag 非删除态；无登录 fail-closed user scope→ENotFound、system/NULL scope 可读；OAuth 流程=宿主声明行不落测试）。README 保真/降级表 additive「WI5 DELTA 残留→载体」行 ×6；owner doc `docs/moonbit-guide/05-nop-platform/remaining-modules.md` 已交付实现行同步；DELIVERED 133 块零重做零删改。全树 `moon test --target all`：wasm 2341/2341 · wasm-gc 2302=2298+4 · js 2304/2304 · native 2346=2344+2（对基线 2329/2290=2286+4/2292/2334=2332+2 均匀 +12 零回退）；`check-test-counts.mjs 2341,2302,2304,2346` exit 0。Phase 2 独立复审归 neng6-reverifier（未自签）。


- 2026-12-29：复审 pass #reverify-neng6-reverifier-1-39cf7b3d（neng6-reverifier 冷启动独立，零编辑）：六 module 裁定面逐项 source-inspect pass（nop-sys decide 仅 PENDING+SoD+双终态 ENotPending+renew 严格小于 now==expireAt 放行+holderId/version 双条件释放；nop-dyn 四门实名 offender 门序+真表普通列投影零别名/EAV；nop-metadata 四态 javadoc「不静默不伪造」一致+守卫门序钉死；nop-datav null 门先于 switch+between 闭区间双端含+单点；nop-file shares_physical_file=origin!=""&&equal（去重键=originFileId 非 fileHash 对上游 TestDaoResourceFileStoreDedupRace_W01）空 origin 永不共享——executor 修正后断言正确；nop-credential 链序缺行>EDeleted>user-scope+NULL delFlag+无登录归一 ENotFound+OAuth 仅宿主声明行）；DELIVERED 133 零重做（diff 全 additive 502/0，DELTA 恰 12 块每 module 2）；门禁复跑全绿 RAW（2341/2302=2298+4/2304/2346=2344+2 逐位、成员循环、info 幂等、counts/age-docs/receipt-format/log-order）；snapshot 零漂移 payload=39cf7b3d329462ad175db70379f628bc6bfb5d6a7424cfa4c148045a085375a4 base=e48ae5a；pin 祖先亲验 OK
## Closure
- dispatch audit #audit-neng6-closure-auditor-1-1c97ee88 to neng6-closure-auditor
- accepted #audit-neng6-closure-auditor-1-1c97ee88: 2026-12-29 WI5 平台数据引擎外部兼容 冷启动独立收口审计 pass（neng6-closure-auditor 冷启动零编辑，五方互异，HEAD e48ae5a）：snapshot 15 声明路径逐位复现 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f base=e48ae5a（与 coordinator 快照 bit-identical；39cf7b3d 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行续期至本定点=本编辑，豁免面不改哈希已由审计者复现确认收敛）；实质抽查六面 pass（Maker-Checker 双终态 ENotPending+SoD INV-M4+version/holder 释放条件 sysm_wbtest:180-291；dyn project_entity 四门 fail-closed 门序实名 offender val_wbtest:398-438；quality Regex 门先于 missing-actual+CustomSql 配置门先于比较门 quality_wbtest:209-220；alert between 闭区间双端含+逆阈值+null 门先于分派 datav_wbtest:134-218；file 空 originFileId 永不共享 model_wbtest:374-385（shares_physical_file 键=originFileId）；credential 链序缺行/deleted/user-scope+NULL delFlag+无登录 ENotFound 归一 model_wbtest:462-478；OAuth 仅宿主声明行 README:23 无测试=裁决形）；回执面 pass（8 pass 行语法/落位全覆盖、proof 行、Executor 行前导 dash、复审回执 #reverify-neng6-reverifier-1-39cf7b3d 在 Execution、Draft pair 962a716b canonical、Independence 五方互异、log WI5 节、check-log-order exit 0、plan-status exit 0、receipt-format 6 plans 0 malformed）；复跑全绿 moon check --deny-warn(247 tasks)/scoped fmt 六模块/age-docs 三检/nop-sys js 2304/2304；roadmap WI5 未勾 post-commit payload 排除面。 payload=1c97ee88898265b29ff0c39a2b8891e81729e795275199f4f159f8a680991f5f ownership=whole-files



## Deferred But Adjudicated

（OAuth/真实外部系统 → 宿主；其它 surface driver → 各自 WI）
