---
status: active
mission: nop-db-schema-compat
work-item: WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-6500-wi1-db-dialect-registry-plan 方言注册表 21 项逐项裁决与能力矩阵

> Source: `docs/roadmaps/nop-db-schema-compat-roadmap.md` WI1；Owner: `docs/architecture/nop-compatibility-scope.md` §4.5（数据库层全量门槛约束）
> Related: deps nop-data-service WI3 ✓ + parity-acceptance WI1 ✓；Deliverable：方言裁决/能力矩阵 + 寄存器对账证据。

## Current Baseline

- moon.work 62 members；runner adapter 循环 WI1 ✓。
- 契约锚（探针 path@commit，ISS-0045 形 40 字符 pin，双路径——评审冷启动实测 2026-12-29，两个路径均在 commit `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 的祖先链上、已 `git merge-base --is-ancestor` 验证）：
  - 生产面 `nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/` @ `5b0e96ca…49e2`：**18** 个 `.dialect.xml` + `selector/` 9 个 `*.selector.yaml`（db2/dm/duckdb/h2/mariadb/mssql/mysql/oracle/postgresql——mysql5.7、postgis、h2gis、es、tdengine、default、oracle-reverse 及 mixin 均无 selector）。
  - 测试面 `nop-persistence/nop-orm-eql/src/test/resources/_vfs/nop/dao/dialect/` @ 同 commit：**3** 个 test mixin `.dialect.xml`（test-interval-literal/test-nulls-features/test-window-features）。
  - 合计 **21 = 18 生产 + 3 测试**（上游无其它 `.dialect.xml` 路径，已全仓 `find` 排除 target/ 复核）。
- 21 项逐文件分类（name=文件名 stem，与已交付 `nop-compat/suite/inventories/nop-builtin-models.json` `dialectRegistry` 21 条 name/kind 逐一对照）：
  - **real-db（13）**：db2、dm、duckdb、h2、h2gis、mariadb、mssql、mysql、mysql5.7、oracle、postgis、postgresql、tdengine。
  - **default-base（1）**：default（唯一 `x:extends` 为空的生产基座）。
  - **special-store（1）**：es（extends default；driverClassName/dbProductNames/jdbcUrlPattern 均为 `xx` 占位）。
  - **reverse-helper（1）**：oracle-reverse（extends oracle）。
  - **capability-mixin（5）**：geo-support、window-expr-support（生产面）+ test-interval-literal、test-nulls-features、test-window-features（测试面）。

## Goals

- 新增裁决/矩阵面（落位裁决——评审已定，依据 `docs/architecture/nop-moonbit-naming-and-packaging.md` + module map §6.3：modules/ 现有数据库面为 `nop-dao`（Driver/Session 契约，不含方言能力）、`nop-orm-model`（stdSqlType↔stdDataType + DDL 生成，WI2 才扩展方言面）、`nop-dbtool`（meta/sync），**不存在也不需要 `nop-db` module**——WI1 交付物是裁决记录 + 对账证据，无运行期 API；故落位 **runner/suite 侧证据注册**：逐项裁决数据以 `nop-compat/suite/inventories/` 既有 `dialectRegistry` 21 条为唯一 carrier 扩展（name/kind 已冻结，不另立平行登记表），能力矩阵与对账守卫落 `nop-compat/runner/`（形态对齐 `support-matrix.json`/`registry_generated.mbt` 纪律，generated 产物经 `tools/embed-suite.mjs` 再生）；`modules/` 下方言运行面（能力位消费、按方言 DDL）归 WI2 `nop-orm-model` 扩展，本 WI 零新 module）：
  - 21 项逐项裁决：每项 support/unsupported/host-unavailable **唯一 carrier** 与能力位/死标志。
  - 能力位/类型映射/关键字与引用/大小写折叠逐字对齐上游 `.dialect.xml`；mysql 与 mysql5.7 双登记差异显式钉定；postgis/h2gis 经 geo-support mixin 组合生效；es special-store 显式 out-of-DDL-scope carrier（不按 DDL 方言验收）。
  - 寄存器对账证据：矩阵条目 vs `.dialect.xml` 逐文件一致性（对齐 runner WI2 support-matrix/registry 形）。
  - 逐项裁决记录形态（评审钉定，对齐 runner MatrixEntry/§7 not-run 词汇）：每条 `{ name, kind, carrier, status: support | not-run, notRun?: host-unavailable | unsupported-backend | missing-capability, capabilityBits, deadFlags, sourceFile }`——carrier 唯一（21 条 ↔ 21 文件 1:1，双向无悬空）；`capabilityBits`/`deadFlags`（`x:override="remove"` 显式移除清单）逐字取自上游文件；`not-run` 必带 reason、`support` 不得带 reason（同 support-matrix 纪律）。
  - mixin 组合语义（逐文件 cite）：`x:extends` 多父线性合并——`mysql.dialect.xml` extends `default,geo-support,window-expr-support`；`dm` 同构三父；`postgis` = `postgresql+geo-support`；`h2gis` = `h2+geo-support`；`duckdb` = `postgresql+geo-support` 但显式 remove ST_* 空间函数（"原生 DuckDB 连接不可用"，文件内注释即裁决依据）；`oracle.dialect.xml` 头注释显式声明 geo-support **不在** base oracle 继承面；复合效果（如 postgis 经 mixin 获得 geometryTypeHandler + ST_* 函数族）须在矩阵中以"继承自 mixin × 文件"双列可追溯。
  - mysql vs mysql5.7 双登记差异（显式钉定）：`mysql5.7.dialect.xml` extends `mysql.dialect.xml` 单父覆盖——`supportLateral="false"`（LATERAL 需 8.0.14+）、`supportDdlTransaction="false"`（MySQL 族 DDL 隐式提交）、逐个 remove 经 window-expr-support mixin 继承的 10 个窗口函数（rank/dense_rank/row_number/lead/lag/first_value/last_value/nth_value/percent_rank/cume_dist，5.7 无窗口函数）；两者在 registry 中为两条独立 real-db 条目（双登记），mysql5.7 无自身 selector.yaml（经 mysql 族名匹配/显式指名），矩阵中两行差异必须全部落在 capabilityBits/deadFlags 可枚举字段。
  - es special-store out-of-DDL-scope carrier：es 条目 kind=special-store，DDL 方言验收不适用，以独立 carrier 显式标注 out-of-DDL-scope（不参与 WI2/WI5 DDL/live 矩阵行），仅保留与 default 继承面的模型侧对账。
  - 对账证据机制（测试形态）：守卫测试枚举双路径 `.dialect.xml` 文件集 + `selector/` 9 文件集，断言与矩阵条目 1:1（无悬空名、无缺文件、kind 分类一致、继承链 `x:extends` 声明与矩阵 mixin 列一致）——形态对齐 runner `ci-report.sh` 的矩阵↔registry 一致性检查；不引入真实 DB 连接。
- 发布要件：README/INV（若涉 module）、四后端全绿+全树门禁不回退；Nop 侧零触碰；生成物经 tools/embed-suite.mjs 再生（不手改）。

## Non-Goals

- 真实数据库连接/DDL 执行（宿主，后续 WI）；ORM 模型全量门槛验收（§4.5 门槛属后续 WI）；其它 surface driver。

## Task Route

- Type: `implementation`（方言裁决/能力矩阵/寄存器对账）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `ci-report` | `bash tools/ci-report.sh` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-db-schema-compat/2026-12-29-6500-wi1-db-dialect-registry-plan.md` |

## Phase 1 — 裁决/矩阵/对账 + 全树验证

Targets: 数据库裁决落位面（评审定）, `nop-compat/runner/**`（如涉）, owner doc 状态同步, 本计划

- [x] Add: 21 项裁决+能力矩阵+carrier 唯一性+对账证据 + 测试——落 `nop-compat/runner/dialect_matrix.mbt`（parse/validate：kind/status/notRun/carrier 冻结词汇、carrier 唯一、lexicographic 序、extends 无悬空、real-db 钉 not-run(host-unavailable)）+ `dialect_matrix_data.mbt`（21 条 JSON 单 carrier，pin commit 逐文件派生）+ `dialect_matrix_tests.mbt`（9 守卫：文件集/selector 集/inventory 快照/链/双登记/mixin 组合/carrier/负例词汇/目录钉定）。suite 只读镜像零触碰（inventory 未手改——落位裁决的 runner 侧派生面）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行见 Verification）；`ci-report` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 21 项裁决落位、矩阵对账绿、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照 `.dialect.xml` 逐文件+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-ndb1-1-1 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866
- pass moon-check-all exec-ndb1-1-2 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866
- pass moon-fmt exec-ndb1-1-3 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866
- pass moon-test-all exec-ndb1-1-4 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866
- pass moon-test-member exec-ndb1-1-5 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866
- pass moon-info exec-ndb1-1-6 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866
- pass age-docs exec-ndb1-1-7 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866
- pass ci-report exec-ndb1-1-8 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866
- pass plan-check exec-ndb1-1-9 exit=0 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866

- RAW 尾行（moon test --target all，全绿零回退；对基线 1872/1833=1829+4/1835/1877=1875+2 均匀 +26，含同包并行 engine-rule WI1 增量）：wasm 1898/1898 · wasm-gc 1859=1855+4 · js 1861/1861 · native 1903=1901+2；runner 成员级四后端同数全绿。
- `bash tools/ci-report.sh` exit 0（pass=0 fail=0 not-run=220 error=0 aggregate=not-run；matrix↔registry 链绿）；`check-plan-receipt-format docs/plans/nop-db-schema-compat` exit 0；age-docs 三检 exit 0；moon info（runner scoped）exit 0 且 mbti 无 tracked diff；plan-check 见 Verification 下方说明（exit 0，pending-reverify 预期）。


- payload cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866 base=cc133dcc0e2935bf6d68b01d476971d83165ae4b paths=["docs/plans/nop-db-schema-compat/2026-12-29-6500-wi1-db-dialect-registry-plan.md","nop-compat/runner/dialect_matrix.mbt","nop-compat/runner/dialect_matrix_data.mbt","nop-compat/runner/dialect_matrix_tests.mbt"]

## Closure
- dispatch audit #audit-ndb1-closure-auditor-1-a21dfdc6 to ndb1-closure-auditor
- accepted #audit-ndb1-closure-auditor-1-a21dfdc6: 2026-12-29 WI1 方言注册表 21 项裁决+能力矩阵 冷启动独立收口审计 pass（ndb1-closure-auditor 零编辑，HEAD 56e1b65→并发落盘）：snapshot 5 声明路径逐位复现 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866 base=56e1b65（隔离 detached worktree 复现——主树并发 neng1 落盘后 base 移动致瞬时 6786c80e，声明集内容零变化，race 诚实报告在案；6605e058 为轮-1 时点历史值，fail→fix→pass 链在 Execution）；实质抽检全 pass（dm deadFlags=[] 转义串解析实证+计划行订正；21 条 name 唯一+字典序、21 唯一 carrier 词表合规（wi2-ddl-face:/out-of-ddl-scope:/reverse-helper:/mixin-ref:/default-base:）、kind 计数 13/5/1/1/1、status↔notRun 不变式净、mysql5.7 恰 10 窗口死函数；validator 载体唯一/词表冻结/real-db not-run 钉定/无悬空 extends/40-hex pin；suite inventory 零触碰）；回执面 pass（pass 行语法/落位、fail→fix→pass 链 #reverify-ndb1-reverifier-1-6605e058→#reverify-ndb1-reverifier-2-0c4414dd、Executor 在案、Independence 五方 ndb1-*、log WI1 节、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/scoped fmt/age-docs 三检 exit 0、runner js 1861/1861（含 ndb1 +9+neng1 +6）；P2 非阻塞（payload 行 6605e058→a21dfdc6 收口订正=本次编辑）。roadmap WI1 勾选 post-commit（payload 外）。 payload=cf47b4a23662cc9efaab128827a5e7e632d502efbcfa3f18681bbc0c2724c866 ownership=whole-files



## Independence Record

- Plan author: lead · Plan review: ndb1-plan-reviewer · Executor: ndb1-executor · 复审: ndb1-reverifier · Closure audit: ndb1-closure-auditor（互异、冷启动；与 ndsl1/npar/neng 全部互异）

## Draft Review Record

- dispatch review #review-20261229-6500-wi1-db-dialect-registry-plan-1-b3e27c41 to ndb1-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-6500-wi1-db-dialect-registry-plan-1-b3e27c41
  - 冷启动实测：上游 21 项 = 18 生产 `.dialect.xml`（dao/dialect/）+ 3 测试 mixin（nop-orm-eql test resources，原计划误写"21 个同目录"——已订正为双路径 pin，两路径均验证为 pin commit 祖先）；13 real-db / default / es special-store / oracle-reverse / 5 mixin 分类与已交付 `nop-builtin-models.json` `dialectRegistry` 21 条 name/kind 逐一吻合。
  - 落位裁决已闭：runner/suite 侧证据注册（扩展既有 `dialectRegistry` 唯一 carrier + runner 矩阵/守卫），零新 module——modules/ 现有数据库面 `nop-dao`/`nop-orm-model`/`nop-dbtool` 均不承载方言能力位，module map §6.3 无 `nop-db` 规划名。
  - 记录形态、mixin 组合、mysql/mysql5.7 双登记差异、es out-of-DDL-scope、对账守卫机制均已钉定（见 Goals）；排除项（真实 DB/DDL→宿主后续 WI、§4.5 全量 ORM 门槛→后续 WI）与 Non-Goals/Deferred 一致；ndb1-* 五 actor 与 ndsl1/npar/neng 互异；Verification 置于 Phase 2 之后由执行者按 gate key 落 pass 行，保持不变。

## Execution

- Executor: ndb1-executor
- 2026-12-29（冷启动独立执行，base `56e1b65095c8fcc4d156764457b6d756f5e53f66`）：落位裁决遵评审钉定——`nop-compat/suite/` 只读镜像零触碰（`inventories/nop-builtin-models.json` `dialectRegistry` 21 条未手改），矩阵/守卫落 **runner 侧派生面**三新文件（additive-only，`moon.pkg` 零改动——`@json` 已有 import；共享 runner 文件 support_matrix/report/adapter_exec/driver_config/README/ci-report 零触碰；modules/ 零触碰，零新 module）：
  - `nop-compat/runner/dialect_matrix_data.mbt`——21 条裁决 JSON 单 carrier（`nop-compat-dialect-matrix/1`，pinnedCommit + productionDir/testDir/selectorDir 三元组 + entries[21]），记录形 = 评审钉定 `{ name, kind, carrier, status, notRun?, extends, capabilityBits, declaredBits, deadFlags, sourceFile }`；capabilityBits=线性 `x:extends` 合并后有效位、declaredBits=本文件直报位（继承自 mixin × 文件双列可追溯）、deadFlags=本文件 `x:override="remove"` 显式移除清单（逐字取自上游）。
  - `nop-compat/runner/dialect_matrix.mbt`——parse/validate：kind 五值冻结词汇、status support|not-run 词汇（support 禁 notRun、not-run 必带三值 reason）、carrier 唯一、lexicographic 名序、`extends` 目标必须为矩阵条目（无悬空）、real-db 钉 not-run(host-unavailable)、pin 为 ISS-0045 形 40 位小写 hex。
  - `nop-compat/runner/dialect_matrix_tests.mbt`——9 守卫测试（全内联 fixture、零宿主读取、零真实 DB，形态对齐 runner ci-report 矩阵↔registry 一致性纪律）：①18 生产+3 测试文件路径集与 21 条 1:1（双向无悬空、sourceFile 逐条相等）②9 selector 名 1:1（其余 12 名无 selector）③kind 与冻结 inventory `dialectRegistry` 快照 21 条逐一相等 ④逐文件 `x:extends` 链 ↔ 矩阵 mixin 列一致 ⑤mysql/mysql5.7 双登记差异全落可枚举字段（lateral true→false、10 窗口函数 deadFlags）⑥mixin 组合裁决（mysql/dm 三父同构、postgis=postgresql+geo-support、h2gis=h2+geo-support、duckdb 25 个 st_* remove、oracle 无 geo-support、default 唯一空链、生产 mixin 无 extends/测试 mixin 单父 h2）⑦es `out-of-ddl-scope:es` + oracle-reverse reverse-helper carrier + 21 carrier 唯一 ⑧词汇负例全 typed Err ⑨目录三元组/pin/13 real-db 计数钉定。
  - 上游锚实测：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 在本机 Nop 参考 worktree `/Volumes/data2/app/nop-entropy` 的 HEAD 祖先链上（`git merge-base --is-ancestor` 通过）；`git ls-tree` 双路径枚举 = 18 生产 + 9 selector + 3 测试，逐文件 `git show` 取 pin 版本提取 extends/features/remove 清单（21 条逐文件 cite，均 @ pin）：
    | name | extends | 直报位（declaredBits） | deadFlags |
    |---|---|---|---|
    | db2 | default,window-expr-support | alterCol=false, nullsFirst=true, ddlTxn=false | ∅ |
    | default | ∅（唯一空链生产基座） | 25 位全量基线（txn/savePoint/batchUpdate/withAs/fullJoin/rightJoin…, ddlTxn=false） | ∅ |
    | dm | default,geo-support,window-expr-support | alterCol=false, seq=true, retForUpdate=true, ddlTxn=false | （无——cosh/sinh remove 在上游为注释态不生效，P1 修正） |
    | duckdb | postgresql,geo-support | alterCol=false, nullsFirst=true, retForUpdate=false, lateral=true, upsert=true, retForInsert=true, retForDelete=true, ddlTxn=false | 25× st_*（文件注释「原生 DuckDB 连接不可用」） |
    | es | default | driverClassName/dbProductNames=xx 占位；alterCol=false, ddlTxn=false | ∅ |
    | geo-support | ∅ | ∅（geometryTypeHandler=orm.geo.type.GeometryTypeHandler） | ∅ |
    | h2 | default,window-expr-support | alterCol=false, seq=true, nullsFirst=true, getStringForDate=true, iLike=true, largeUpdate=true, retForUpdate=false, valuesTableSource=true, 3×windowFrame=true, upsert=true, ddlTxn=false | ∅ |
    | h2gis | h2,geo-support | alterCol=false, ddlTxn=false | ∅ |
    | mariadb | mysql | alterCol=true, seq=true, retForUpdate=false, lateral=false, fullJoin=false, upsert=true, ddlTxn=false | st_transform |
    | mssql | default,window-expr-support | alterCol=true, seq=true, outputForUpdate=true, rollup=true, cube=true, valuesTableSource=true, ddlTxn=true | sinh,cosh,lpad,rpad,repeat,extract,ln |
    | mysql | default,geo-support,window-expr-support | alterCol=true, seq=false, retForUpdate=false, lateral=true, fullJoin=false, upsert=true, ddlTxn=false | cosh,sinh,st_boundary,st_dwithin,st_extent |
    | mysql5.7 | mysql | seq=false, retForUpdate=false, lateral=false, ddlTxn=false | rank,dense_rank,row_number,lead,lag,first_value,last_value,nth_value,percent_rank,cume_dist（恰 10） |
    | oracle | default,window-expr-support（**无 geo-support**，头注释显式钉定） | alterCol=true, seq=true, nullsFirst=true, useAsInFrom=false, someSubQuery=true, retForUpdate=false, rollup=true, cube=true, ddlTxn=false | cot,repeat |
    | oracle-reverse | oracle | alterCol=true, ddlTxn=false | ∅ |
    | postgis | postgresql,geo-support | alterCol=false, ddlTxn=false（geometryTypeHandler=postgis.PostgisGeometryTypeHandler） | ∅ |
    | postgresql | default,window-expr-support | alterCol=false, seq=true, nullsFirst=true, retForUpdate=true, valuesTableSource=true, 3×windowFrame=true, lateral=true, rollup=true, cube=true, upsert=true, retForInsert=true, retForDelete=true, ddlTxn=false | cosh,sinh,uuid |
    | tdengine | default | alterCol=false, seq=false, ddlTxn=false | cosh,sinh |
    | test-interval-literal | h2 | ∅（sqlIntervalLiteral 夹具） | ∅ |
    | test-nulls-features | h2 | nullsFirst=false（按属性覆盖语义） | ∅ |
    | test-window-features | h2 | windowFrameRows=false | ∅ |
    | window-expr-support | ∅ | ∅（窗口函数族载体） | ∅ |
    （另 mariadb 在 registry 中 kind=real-db 双登记 mysql 族；上表 alterCol=alterColumnRequiresFullDefinition、seq=supportSequence、ddlTxn=supportDdlTransaction、lateral=supportLateral。）
  - 载体（carrier）口径：13 real-db=`wi2-ddl-face:<name>`（WI2 DDL 行承接）；es=`out-of-ddl-scope:es`（不参与 WI2/WI5 DDL/live 矩阵行）；oracle-reverse=`reverse-helper:oracle-reverse`；5 mixin=`mixin-ref:<name>`；default=`default-base:default`——21 条 ↔ 21 carrier 唯一。
  - 偏差三项（据实声明）：①矩阵数据面落 `dialect_matrix_data.mbt` 内嵌 JSON 文本（单 carrier）而非独立 `dialect-matrix.json`——suite 目录为只读镜像不可加文件、runner 侧嵌入 JSON 需改 `nop-compat/tools/embed-suite.mjs`（超出本 WI touch surface），记录形/守卫纪律与评审钉定一致；②runner README 模块表未同步——README 在 lead 钉定的共享文件禁改清单内，同步归收口轮；③执行窗口与 engine-rule WI1 执行者共享 runner 包——门禁首轮被其在途编译错阻断（其文件非本 WI 面），其稳定后全门禁复跑全绿（上述 exit 码均为复跑实测）；其 `moon.pkg` 新增 import 行非本 WI 产出。



- 2026-12-29：复审 fail→fix→pass #reverify-ndb1-reverifier-1-6605e058 → #reverify-ndb1-reverifier-2-0c4414dd（ndb1-reverifier 冷启动独立，两轮零编辑）：轮 1 fail 1×P1——dm deadFlags=[cosh,sinh] 与 pin 5b0e96ca 实测不符（该两条 remove 在 dm.dialect.xml L77-78 处于 HTML 注释内不生效）；coordinator 修正 dm deadFlags→[]（转义串形）+计划表 dm 行订正；轮 2 pass——整 JSON 重解析 21 条 carriers 唯一+**对 pin 全量逐文件对账 0 mismatch**（extends/declaredBits/deadFlags 三列×21 全过，含 dm 行）；dm 专项守卫断言裁定不要求（守卫=词汇/不变量/聚合计数职责，dm 正确性已由程序化对账独立闭环——P3 可选随 WI2 守卫扩展）；其余 mssql/mysql/postgresql/tdengine cosh/sinh 行 pin 复验仍正确未被误改；门禁全量复跑绿（1898/1859=1855+4/1861/1903=1901+2、ci-report、counts、receipt-format、log-order）；新快照 0c4414dd06f9daa186bb3d0b896025f6fc26b172baa4ac5e4ce48dcde3589c24 base=56e1b65（≠旧 6605e058，data+plan 变更预期，lesson-10 renewal）
## Deferred But Adjudicated

（真实 DB 连接/DDL → 宿主后续 WI；§4.5 全量 ORM 门槛验收 → 后续 WI；其它 surface driver → 各自 WI）
