---
status: active
mission: nop-db-schema-compat
work-item: WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-6800-wi2-db-ddl-compat-plan DDL 生成与 schema 语义兼容

> Source: `docs/roadmaps/nop-db-schema-compat-roadmap.md` WI2；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps WI1 ✓（方言矩阵已交付）+ nop-data-service WI3/WI4 ✓；Deliverable：DDL/schema 兼容扩展 + 规范化 schema 对照证据。**严格有界：DDL 生成投影（纯逻辑），真实 DB 执行=宿主后续 WI。**

## Current Baseline

- moon.work 62 members；WI1 ✓（21 条方言矩阵+carrier/守卫：13 real-db=`wi2-ddl-face:<name>`、es=`out-of-ddl-scope:es`、oracle-reverse=`reverse-helper:`、5 mixin=`mixin-ref:`、default=`default-base:`；13 real-db 全部钉 not-run(host-unavailable)）。
- **DELIVERED（WI2 前既有 DDL 面，评审冷启动盘点，本计划为增量基线）**：`modules/nop-orm-model/src/ddl/` 六文件 = `ddl.mbt`（248 行：`create_table`/`drop_table`/`drop_index`，INV-D1~D5 头注，精度后缀 `precision_suffix` 位授检查）、`diff.mbt`（291 行：`diff_models` 封闭八操作 `DiffOp` + `apply_diff` 稳定档序 drop table < create table < 列 < unique/FK < 索引）、`ddl_wbtest.mbt`（645 行，11 test 块）、`README.mbt.md`、`moon.pkg`、`pkg.generated.mbti`（pub face = apply_diff/create_table/diff_models/drop_index/drop_table + DiffOp）。方言矩阵现状 = MySql/Postgres 两方言（复用 `@eql.Dialect::quote_ident`）；无方言 DDL 形态类型（WI9b 两 LOCAL_TIME_ZONE、ARRAY/OTHER/ANY）已响亮 `OrmModelError::EUnsupportedOp`（INV-D2）；表 rename/列类型变更/PK 变更/删唯一键/删外键已响亮（INV-D3）。
- **DELTA（本计划）**：方言面从 2 → 21 条 WI1 矩阵对齐的能力输入投影；类型映射/长度精度/时区/UUID/BOOLEAN/CLOB/JSON/geo 列类型按方言；PK/FK/唯一/非空/默认值/索引/sequence/identity 策略与约束/索引命名按方言；继承/多租户/分表展开；useless-diff 过滤投影与 type-change 响亮保留；per-dialect 期望 DDL 文本向量证据族。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：`nop-persistence/nop-dao`（DDL 生成器/类型映射/命名策略）+ `nop-orm-model`（DDL 模型面）。
- **逐文件上游锚（per-family，path@pin 均实测存在）**：
  - DDL 发射 oracle：`nop-persistence/nop-orm/src/main/java/io/nop/orm/ddl/DdlSqlCreator.java`（473 行；`shardTableName ?? table.tableName` 模板绑定）+ `nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/` 恰 9 个规范方言模板 `ddl_{h2,h2gis,mariadb,mssql,mysql,mysql5.7,oracle,postgresql,duckdb}.xlib`（`_dump/`/`_tmp/` 镜像副本不作锚）。
  - DDL 模型定义：同目录 `ddl/model/Ddl{Table,Column,Index,UniqueKey,ForeignKey,Sequence}Def.java`。
  - 方言/类型映射/精度/关键字命名：`nop-persistence/nop-dao/src/main/java/io/nop/dao/dialect/`：`IDialect.java`（含 `isSupportSequence`/`getCreateSequenceSql`/`getSequenceNextValSql`/`getDropSequenceSql`）、`SQLDataType.java`、`PrecisionScale.java`、`IDataTypeHandler.java`、`SQLKeywords.java`、`impl/{DialectImpl,SqlDataTypeMapping}.java`、`model/SqlDataTypeModel.java`、`loader/DialectModelLoader.java`；能力/类型/关键字/大小写声明源 = 18 个 `.dialect.xml`（WI1 双路径 pin，geo 列类型经 geo-support mixin 组合位）。
  - JSON 列处理：`nop-dao/dialect/json/{Default,H2,MySql,PostgreSql}JsonTypeHandler.java`。
  - 分表展开：`nop-persistence/nop-orm/src/main/java/io/nop/orm/ddl/ShardDdlHelper.java`（57 行，物理表名回退语义）。
  - useless-diff/type-change 语义源：`nop-persistence/nop-dbtool/nop-dbtool-core/src/main/java/io/nop/dbtool/core/diff/OrmDbDiffer.java`（WI2 只做投影过滤与响亮语义；外部输出/CLI 归 WI4）。
  - **能力位消费形状裁决（closed）**：`modules/nop-orm-model` **不得**依赖 `nop-compat/runner`（module→suite runner 为依赖倒置，违 naming/packaging 纪律；runner 矩阵是证据侧单 carrier，非运行期 API）。WI1 能力位以**本地能力输入参数**形态消费：在 `nop-orm-model/src/ddl/` 本地定义能力输入面（方言名 + 能力位/类型映射槽位 struct），沿既有 `create_table(model, entity, dialect)` 参数位接入；测试/调用方以 WI1 矩阵数据派生该输入，runner 侧矩阵↔DDL 输入一致性由守卫测试对账，零运行期 import。方言名词汇与 WI1 carrier 词表（`wi2-ddl-face:<name>`）一一对应。
  - **期望 DDL 向量证据形状裁决（closed）**：向量方言有界集 = **mysql、mysql5.7、postgresql、oracle、h2 + geo 对（postgis、h2gis）共 7**（全部有上游规范 `ddl_*.xlib` oracle 模板）；其余 6 个 real-db（mariadb、mssql、duckdb、db2、dm、tdengine）与 `default` 记 **not-run(host-unavailable)**（对齐 WI1 13 real-db 钉定与 carrier 词表，`wi2-ddl-face:<name>` 行）；`es` = out-of-DDL-scope 不入向量；`oracle-reverse`/5 mixin 不设向量行。向量以规范化期望 DDL 文本对照上游 xlib 模板投影，真实建库对照=宿主后续 WI。
  - **继承/多租户/分表展开边界裁决（closed）**：仅对模型显式声明的继承/租户/分表元素做展开投影，物理表名回退对齐 `ShardDdlHelper` 的 `shardTableName ?? tableName` 语义；超出该语义的形态响亮（fail-closed），不猜测发射（INV-D2 同构）；es special-store 与 mixin-only 名不参与展开。

## Goals

- 扩展 `modules/nop-orm-model/src/ddl/`（不新建 module）：
  - 方言感知 DDL 生成投影（消费 WI1 矩阵能力位）：表/列/类型映射/长度精度/时区/UUID/BOOLEAN/CLOB/JSON；geo/spatial 列类型（postgis/h2gis 经 geo-support 组合）；主键/外键/唯一/非空/默认值/索引/sequence/identity 自增策略按方言；约束/索引命名。
  - 继承/多租户/分表展开投影（边界按 WI1 fail-closed 登记对齐）；唯一约束/索引物化；DDL 顺序/幂等；`useless-diff` 过滤与 type-change 响亮处理。
  - 证据：规范化 schema 对照测试族（per-dialect 期望 DDL 文本向量；真实 DB 执行=not-run(host-unavailable) 对齐 WI1 carrier 词表）。
- 发布要件：README/INV 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 DB 连接/执行（宿主后续 WI）；ORM 模型语义面（WI1 已交付）；§4.5 全量 ORM 门槛验收（后续 WI）。
- mariadb/mssql/duckdb/db2/dm/tdengine/default 的期望 DDL 向量（本计划记 not-run(host-unavailable)，向量扩容随后续 live WI）；`nop-dbtool` 外部 diff/同步输出（WI4）；迁移生成/执行（WI3）。

## Task Route

- Type: `implementation`（扩展既有 module：方言感知 DDL 生成投影）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-orm-model && moon test --target all` |
| `moon-info` | `cd modules/nop-orm-model && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-db-schema-compat/2026-12-29-6800-wi2-db-ddl-compat-plan.md` |

## Phase 1 — DDL 投影 + 证据 + 全树验证

Targets: `modules/nop-orm-model/src/ddl/**`, owner doc 状态同步, 本计划

- [x] Add: 方言感知 DDL 生成投影 + 期望 DDL 向量测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] DDL 投影就位、对照证据绿、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游 DDL 语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0（复审归 ndb2-reverifier，执行者不自签）。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-ndb2-1-1 exit=0 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e
- pass moon-check-all exec-ndb2-1-2 exit=0 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e
- pass moon-fmt exec-ndb2-1-3 exit=0 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e
- pass moon-test-all exec-ndb2-1-4 exit=0 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e
- pass moon-test-member exec-ndb2-1-5 exit=0 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e
- pass moon-info exec-ndb2-1-6 exit=0 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e
- pass age-docs exec-ndb2-1-7 exit=0 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e
- pass plan-check exec-ndb2-1-8 exit=0 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e

RAW 尾行（moon test --target all 实跑）：wasm `Total tests: 1955, passed: 1955, failed: 0.` · wasm-gc `Total tests: 1916, passed: 1912, failed: 0, unsupported: 4.` · js `Total tests: 1918, passed: 1918, failed: 0.` · native `Total tests: 1960, passed: 1958, failed: 0, unsupported: 2.`（对 nsr1/norm1 基线 1928/1889=1885+4/1891/1933=1931+2 均匀 +27 = 本执行者 +13 + 并行 ndsl2 +14，零回退）；`node tools/check-test-counts.mjs 1955,1916,1918,1960` exit 0；`check-log-order`/`check-plan-receipt-format` exit 0（0 malformed）。

- payload bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e base=ba4637c4a1452f5ca517cf2cab45fda5652550a0 paths=["docs/logs/2026/12-29.md","docs/plans/nop-db-schema-compat/2026-12-29-6800-wi2-db-ddl-compat-plan.md","modules/nop-orm-model/README.mbt.md","modules/nop-orm-model/src/ddl/README.mbt.md","modules/nop-orm-model/src/ddl/dialect.mbt","modules/nop-orm-model/src/ddl/dialect_wbtest.mbt","modules/nop-orm-model/src/ddl/ddl_dialect.mbt","modules/nop-orm-model/src/ddl/diff_ext.mbt","modules/nop-orm-model/src/ddl/moon.pkg"]

## Independence Record

- Plan author: lead · Plan review: ndb2-plan-reviewer · Executor: ndb2-executor · 复审: ndb2-reverifier · Closure audit: ndb2-closure-auditor（互异、冷启动；与 ndb1/norm1/nsr1/neng1/ndsl1/npar 全部互异）

## Draft Review Record

- dispatch review #review-20261229-6800-wi2-db-ddl-compat-plan-1-958f350c to ndb2-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-6800-wi2-db-ddl-compat-plan-1-958f350c
  - 冷启动实测：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 经 `git merge-base --is-ancestor` 验为 HEAD 祖先；上游规范 `ddl_*.xlib` 恰 9 个（h2/h2gis/mariadb/mssql/mysql/mysql5.7/oracle/postgresql/duckdb，`_dump/`/`_tmp/` 副本排除）；`DdlSqlCreator.java`(473)/`ShardDdlHelper.java`(57)/`IDialect.java` sequence 位/`json/*JsonTypeHandler`×4/`OrmDbDiffer.java` useless-diff 逐文件在案，原计划误写"ddl.mbt+ddl_wbtest.mbt"已订正为六文件盘点（含 `diff.mbt` 291 行八操作 diff 面）。
  - 裁决已闭：(a) 逐文件锚按 6 语义族落 Current Baseline；(b) DELIVERED（MySql/Postgres 两方言、INV-D1~D5、封闭八操作、响亮位）vs DELTA（方言 2→21 对齐、geo/JSON/精度/时区/命名/sequence-identity/展开/向量证据）分明；(c) 能力位消费=本地能力输入参数（不依赖 runner，零依赖倒置，方言名对齐 `wi2-ddl-face:` 词表，守卫测试对账）；(d) 向量有界集 7（mysql/mysql5.7/postgresql/oracle/h2+postgis/h2gis），其余 real-db+default=not-run(host-unavailable)、es=out-of-ddl-scope、mixin/reverse 不设行；(e) 展开=ShardDdlHelper 回退语义边界内，超界 fail-closed 响亮；(f)/(g) 排除项与单工作项两阶段已符合。
  - Non-Goals 扩补三项边界（向量扩容/nop-dbtool 外部输出/迁移归 WI3/WI4/WI5）；ndb2-* 五 actor 与 ndb1/norm1/nsr1/neng1/ndsl1/npar 互异；Verification 置于 Phase 2 之后由执行者按 gate key 落 pass 行，保持不变。

## Execution

- Executor: ndb2-executor

- 2026-12-29：Phase 1 冷启动执行（iteration 1 一轮绿；上游 READ-ONLY
  `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` pin
  `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 逐文件实测）：
  - **闭项(1) 方言面 2→21**：`dialect.mbt` `DdlDialect` 本地能力输入参数面
    （裁决闭项(c)），21 名封闭词表 + kind 五值词汇 + carrier 派生
    `wi2-ddl-face:<name>`（13 real-db 守卫逐字断言）；`from_eql` 桥接既有
    MySql/Postgres；零 nop-compat/runner import（守卫测试内联词表对账）。
  - **闭项(2) geo**：geo-support 组合位落 real-db 行（postgis/h2gis GEOMETRY
    可发；postgresql 无映射响亮——上游 postgresql.dialect.xml 无 GEOMETRY
    条目、postgis 显式覆盖，逐文件实测）。
  - **闭项(3) JSON**：per-dialect `<sqlDataTypes>` JSON 位发射；4 个
    `*JsonTypeHandler` 语义=值投影位，DDL 文本不变（README 差异登记）。
  - **闭项(4) 精度/时区/UUID/BOOLEAN/CLOB**：`decimal_text`/`precision_suffix`
    复用既有私有位（零重做）；TIMESTAMP/TIME WITH (LOCAL) TIME ZONE 逐方言
    （mysql `TIMESTAMP(6) WITH TIME ZONE`、duckdb `TIMESTAMP WITH TIME ZONE`、
    oracle `TIMESTAMP WITH LOCAL TIME ZONE`，无映射方言响亮）；UUID（pg/h2/
    mssql/duckdb native、mysql 族 CHAR(36)、oracle 等响亮）；BOOLEAN（mssql
    BIT、tdengine BOOL）；CLOB（mysql LONGTEXT、pg TEXT、h2 CLOB 逐字）。
  - **闭项(5) 约束/命名/sequence-identity**：PK_<物理表名> + 唯一键
    CONSTRAINT 名 + FK CONSTRAINT 名（apply_diff_dialect）；IDialect sequence
    API 投影 create/nextval/drop（模板登记位 fail-closed：mysql 位假、duckdb/dm
    位真模板缺均响亮）；identity 子句逐方言 + 显式单整数 PK 路径（模型列无
    autoIncrement 位，绝不猜测）。
  - **闭项(6) 继承/租户/分表展开**：tenant_prop+NOP_TENANT_ID PK 前缀（基座
    useTenantPk 位）；`shard_table_names` 空数组回退逻辑表名
    （ShardDdlHelper `shardTableName ?? tableName` 同构）+ 重复/空物理名响亮
    fail-closed；继承模型位不在 OrmEntityModel 面（README 登记不设行）。
  - **闭项(7) useless-diff/type-change**：`filter_useless_ops`（DDL 构造位逐位
    相等仅备注级差异剔除；操作按物理表名对齐实体）+ `check_column_changes_loud`
    （precision/scale/mandatory/default 四扩展响亮位）+ `diff_models_checked`
    组合入口；既有 diff.mbt 面零变化。
  - **闭项(8) 顺序/幂等**：`create_tables_dialect` 声明序逐表 CREATE+索引、
    not_gen_code 跳过（基座 not-gen 位）、`drop_table_if_exists`（基座
    `{ifExists}` 模板位）。
  - **证据向量（裁决闭项(d)）**：7 方言期望 DDL 文本向量（mysql/mysql5.7/
    postgresql/oracle/h2/postgis/h2gis）规范化投影对照上游 xlib；mariadb/
    mssql/duckdb/db2/dm/tdengine/default=not-run(host-unavailable) 仅词表+
    点位；es=out-of-ddl-scope 发射位响亮；mixin/oracle-reverse 非 DDL face
    响亮，不设向量行。
  - 实现注记：MoonBit 平台内建 `String` 比较长度优先（非字典序，nsr1
    lex_cmp 先例同族）——词表序守卫改期望序列逐位相等；向量首轮 mysql 族
    显式 `NULL` 缺失修正（ddl_mysql.xlib ColNullDef error 1171 位）；oracle
    无 UUID 映射向量夹具去 uid 列（ERR_DIALECT_STD_DATA_TYPE_NOT_SUPPORTED
    响亮位保留）；门禁首轮被并行执行者 ndsl2 在途 `modules/nop-vfs/` 未跟踪
    文件编译红阻断一次，其稳定后复跑全绿（exit 码均为复跑实测）。


- 2026-12-29：复审 pass #reverify-ndb2-reverifier-1-8a53215b（ndb2-reverifier 冷启动独立，零编辑）：21 方言能力输入面 pass（DdlDialect 纯参数 INV-DD4 零 I/O；grep 零 nop-compat/runner import；21 名封闭词表↔wi2-ddl-face 逐字+13 real-db carrier 守卫断言；未知名+es/mixin/reverse require_ddl_face 响亮）；geo（postgresql 实测无 GEOMETRY 条目/postgis:12 显式覆盖——实现注释逐字吻合）；JSON 裁决形（4 handler 实测存在=值投影位 DDL 文本不变 README 登记）；mysql NULL=error1171 逐字（xlib:36-41）+CURRENT_TIMESTAMP(3) prepend（xlib:49）；PK_ 命名+shard `??` 注释逐字；sequence 模板缺响亮（duckdb/dm 实测无 createSequenceSql）；既有 diff.mbt/ddl.mbt 零改动+mbti 逐字节未变（additivity 实证）；mysql5.7 x:extends=ddl_mysql 实证（差异仅 RenameColumn 阻断位非建表面）；7 向量+7 not-run+es/mixin 边界逐条过；偏差①-③成立；门禁全复跑 exit 0（1955/1916=1912+4/1918/1960=1958+2 与计划逐位、counts/log-order）；snapshot 零漂移 payload=8a53215b5e06def674f12630c4cce7be4354444a591bf1e439fdee10ac03c0b2 base=ba4637c4a1452f5ca517cf2cab45fda5652550a0
## Closure
- dispatch audit #audit-ndb2-closure-auditor-1-bab74418 to ndb2-closure-auditor
- accepted #audit-ndb2-closure-auditor-1-bab74418: 2026-12-29 WI2 DDL 生成与 schema 语义兼容 冷启动独立收口审计 pass（ndb2-closure-auditor 冷启动零编辑，五方互异，HEAD ba4637c）：snapshot 9 声明路径逐位复现 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e base=ba4637c4（与 coordinator 快照 bit-identical；并发 ndsl2 在途文件在 9-path 集外零影响；共享 log 两节均完整复现）；实质抽检全 pass（DdlDialect 21 名封闭词表 dialect.mbt:52-57 恰 21；mysql NULL=error1171 位 ddl_dialect.mbt:33,58；CURRENT_TIMESTAMP(3) prepend :75；shard ?? 回退 :6,13,20,147,197；sequence_nextval_sql 模板缺响亮+identity 空/非整型响亮；零 runtime nop-compat/runner import；git diff ba4637c4 -- diff.mbt ddl.mbt ddl_wbtest.mbt pkg.generated.mbti 空=零触碰实证；7 向量测试块 :85,115,153,181+9 守卫块=13）；回执面 pass（pass 行语法/落位、Draft Review canonical、reverifier 回执 #reverify-ndb2-reverifier-1-8a53215b :160、Executor 行、Independence 五方、log WI2 节、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(231 tasks)/fmt（nop-orm-model）/age-docs 三检 exit 0、orm-model js 1918/1918；诚实项：执行/复审 payload 行仍载 8a53215b（lesson-10 renewal 语义——历史记录，coordinator 收口定点=本 payload）。roadmap WI2 勾选 post-commit（payload 外）。 payload=bab744180ba5b959108c332bc8db31efaffeb8f6525d87e7a88a112efe234a6e ownership=whole-files



## Deferred But Adjudicated

（真实 DB 执行 → 宿主后续 WI；§4.5 全量门槛验收 → 后续 WI）
