---
status: active
mission: nop-data-service
work-item: M1-WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-0900-wi4-nop-dbtool-plan nop-dbtool module（数据库元信息探测、表结构比较/同步、迁移 SQL 文本生成——JDBC 连接属宿主）

> Source: `docs/roadmaps/nop-data-service-roadmap.md` M1-WI4；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.3；Evidence: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`（DBMeta/表结构比较/同步=可移植纯逻辑；JDBC 连接=宿主）
> Related: deps WI1 ✓（nop-dao Driver 面——探测/同步经注入连接面）；复用 nop-orm-model（WI3 ✓）模型/类型映射/ddl 发射与 diff 面；moon.work 第 37 member

## Current Baseline

- moon.work 36 members；nop-dao/nop-query/nop-orm-model 交付。
- 上游只读探针锚（path@commit，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD `05964ca2` 祖先（`git merge-base --is-ancestor` 实测），ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-persistence/nop-dbtool/`。pin 树实测 23 文件（nop-dbtool-core main 10 java=2124 行 + 6 test java + pom/resources；nop-dbtool-web=宿主 CLI/Web 面排除）。core 面=DataBaseMeta（元信息容器，tables 复用 nop-orm-model OrmEntityModel）/TableSchemaMeta（catalog/schema）/JdbcMetaDiscovery（JDBC DatabaseMetaData 探测=宿主边界）/OrmModelDiffer+OrmDbDiffer（比较+DDL 生成）/ColumnRenamePairing 族（rename 配对，fork 增强）/DataBaseUpgrader+initialize（session 绑定=宿主）。**上游无 InMemoryDbMeta/IDbMeta（全仓 grep 零）**——初稿探针名系误记，封闭清单见 Closed Adjudication ①。

## Goals

- 新 module `modules/nop-dbtool/`（moon.mod §4.4，import 按裁决），子包划分（初版——评审后定稿）：
  - `src/meta/`：数据库元信息模型（表/列/类型/约束/索引 struct——对齐 nop-orm-model 面或独立封闭清单=裁决）+ InMemoryDbMeta 投影（内存元信息实现=上游可移植锚）+ 注入连接探测接口（JDBC=宿主）。
  - `src/sync/`：表结构比较（两元信息→diff）+ 同步序列生成（复用/对齐 nop-orm-model diff 面或本包比较器——裁决；方言 SQL 文本生成复用）。
- 发布要件：INV ×2、README ×2 + module README（保真/降级表：JDBC 连接/驱动=宿主（注入 IDbConnection 面）；迁移工具 CLI=宿主；方言覆盖=裁决清单）、`moon info` mbti；moon.work 第 37 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- JDBC/真实连接（注入接口+stub）；迁移 CLI（宿主）；大数据量/在线 DDL 策略（后续）；方言全覆盖（裁决清单外=降级）。

## Task Route

- Type: `implementation`（新 module：元信息模型+比较/同步纯逻辑，复用 WI3 面）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dbtool && moon test --target all` |
| `moon-info` | `cd modules/nop-dbtool && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-data-service/2026-12-29-0900-wi4-nop-dbtool-plan.md` |

## Phase 1 — meta/sync 包 + 全树验证

Targets: `modules/nop-dbtool/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 37 member + 元信息模型（DataBaseMeta 封闭容器复用 WI3 structs——Closed Adjudication ① 关键事实修正：上游无 InMemoryDbMeta/IDbMeta，内存构造即 DataBaseMeta 直接装配）/私有 DbProbe trait + 固定目录 stub（probe_fixed）+ 比较器（compare 复用 WI3 diff_models）/同步序列生成（sync_ddl OrmDbDiffer 档序覆写）+ 错误面 + README/INV + mbti + 测试（meta 4 + sync 8 = 12：容器构造/覆盖/to_orm_model 聚合/归一双方言/probe stub、比较八操作/档序精确序列/无用差矩阵/类型变更+modify 响亮/UK drop+add·删除·空 constraint/索引删除忽略+update drop+add/defaultValue 归一/表名归一匹配）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行 1269/1230=1226+4/1232/1274=1272+2，基线 1257/1218=1214+4/1220/1262=1260+2 均匀 +12）；`node tools/check-test-counts.mjs 1269,1230,1232,1274` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰（upstream 只读 worktree，nop-dbtool 零改动）。

Exit Criteria:

- [x] 两包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游比较/同步算法逐项+门禁复跑）→ 复审回执；计划回执；日志一节。（日志一节已由执行者落；复审回执留 wi4ds-reverifier，不自签）
- [x] Proof: 复审 pass；`plan-check` exit 0。（执行者侧：plan-check exit 0；复审 pass 项留 reverifier 复核）

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。（plan-check 已 exit 0；复审 pass 留 reverifier）

## Verification

（payload 由执行者 `commit-plan --snapshot` 落，hash 位按工具 fixed-point 归一记录）

- pass moon-check exec-wi4ds-1-1 exit=0 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77
- pass moon-check-all exec-wi4ds-1-2 exit=0 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77
- pass moon-fmt exec-wi4ds-1-3 exit=0 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77
- pass moon-test-all exec-wi4ds-1-4 exit=0 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77
- pass moon-test-member exec-wi4ds-1-5 exit=0 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77
- pass moon-info exec-wi4ds-1-6 exit=0 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77
- pass age-docs exec-wi4ds-1-7 exit=0 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77
- pass plan-check exec-wi4ds-1-8 exit=0 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77
- payload e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77 base=c4066ffffaf1eddeef71f68f1b03efc6800e07d0 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-data-service/2026-12-29-0900-wi4-nop-dbtool-plan.md","modules/nop-dbtool/README.mbt.md","modules/nop-dbtool/moon.mod","modules/nop-dbtool/src/meta/README.mbt.md","modules/nop-dbtool/src/meta/meta.mbt","modules/nop-dbtool/src/meta/meta_wbtest.mbt","modules/nop-dbtool/src/meta/moon.pkg","modules/nop-dbtool/src/meta/probe.mbt","modules/nop-dbtool/src/sync/README.mbt.md","modules/nop-dbtool/src/sync/moon.pkg","modules/nop-dbtool/src/sync/sync.mbt","modules/nop-dbtool/src/sync/sync_wbtest.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: wi4ds-plan-reviewer · Executor: wi4ds-executor · 复审: wi4ds-reverifier · Closure audit: wi4ds-closure-auditor（互异、冷启动）

## Closed Adjudication

（评审者亲写封闭裁决 ①-⑦ 入计划，逐项实证于 pin `5b0e96ca`；WI3 闭环先例同形。）

- **① 元信息模型封闭清单（meta 包）**：上游 dbtool 无独立元信息 struct 族——`DataBaseMeta`（141 行）直接以 `Map<String, OrmEntityModel> tables` + `init()→OrmModel` 复用 nop-orm-model 面。裁决：**复用 WI3 已交付 `OrmModel`/`OrmEntityModel`/`ColumnModel`/`UniqueKeyModel`/`IndexModel` struct，不建独立清单**；本包新增封闭容器面：`DataBaseMeta`（productName/productVersion/driverName/driverVersion、schemas=TableSchemaMeta{catalog,schema} 列表、四能力位 supportsFullOuterJoins/supportsStoreProcedures/supportsTransactions/supportsBatchUpdates、tables 按 tableName 键控、init 投影 OrmModel）+ `normalize_table_name`/`normalize_col_name`（方言大小写归一）。InMemoryDbMeta/IDbMeta 上游不存在（grep 零），README 保真表登记：内存构造即 DataBaseMeta 直接装配（探测 stub 测试同形），JDBC 反向发现=宿主。
- **② 比较算法封闭面（上游 OrmModelDiffer.java 逐字对读）**：比较=按方言大小写归一后的字段选择 diff——entity 键 `tableName`（面 tableName/displayName/comment）；column 键 `code`（面 code/name/displayName/stdSqlType/stdDataType/precision/scale/defaultValue/mandatory/comment）；uniqueKey 键 `constraint`（面 name/columns/constraint/comment）；index 键 `name`（面 name/unique/comment + 列 name/desc）。归一细节三条必测：唯一键 columns 属性名→列名（code）投影；index 列名取 columnCode；defaultValue 两边按方言字面量转义后比（函数名默认值按名归一，上游自认无法区分字符串与函数名——README 注记）。无用差过滤（isUselessDiff）：column 的 name/stdDataType 变更不产 DDL；displayName/comment 空优先级互斥消解；UK/Index 的 name/comment/unique 变更不产 DDL。
- **③ 同步生成裁决=复用 WI3 diff 面 + 本包档序组装（非上游 BeanDiffer）**：上游 DDL 发射真源=`DdlSqlCreator`（nop-orm，ISS-0009 范围外）+ 方言模板——不可移植；上游比较器本体是通用 BeanDiffer+FieldSelection（反射面，MoonBit 无对等）——**不可移植复用**。裁决：sync 包以 WI3 `diff_models`（封闭八操作）为比较核 + `apply_diff` 档序为基础，新增本包档序覆写镜像上游 OrmDbDiffer 排序语义：表 add→update→remove；update 表内=add 列 → drop 索引 → drop 唯一键 → drop 列 → 改列 → add 唯一键 → add 索引；**索引删除被上游 diff 显式忽略**（replace 时只处理新增；keyed 只取 add/update）→ 本包同形（README 登记降级行）；UK/Index update=先删后增双语句。**列类型变更（modifyColumn）超 WI3 八操作封闭集**：裁决沿用 WI3 ④ 响亮语义（`EUnsupportedOp` 镜像），不扩 nop-orm-model pub face、不动已交付 module；README 登记与上游 modifyColumn 能力的差异行。
- **④ rename 配对降级**：pin 含 fork 增强 ColumnRenamePairing/RenamePair/ColumnPairingResult（propId 相等门 + 群改名诊断，3 文件）。裁决不移植（WI3 ④ rename 响亮报错语义保持一致，propId 密集重编号门属 fork 特有启发面）；README 保真表逐文件登记降级。同理 fork 「plan 2320」分片展开（IShardSelector/ShardDdlHelper/分片 N 表 diff）不移植——nop-dao 无分片面，README 登记。
- **⑤ 注入连接面 + deps 裁决**：上游探测入口=`JdbcMetaDiscovery.forDataSource/forConnection`（javax DataSource/Connection/DatabaseMetaData，664 行——JDBC 全宿主）；DataBaseUpgrader（IJdbcTemplate/IOrmSessionFactory）与 initialize/=宿主排除。裁决：本包定义私有探测 trait（catalog/schema/table/column/index 读取→①清单 struct，stub 实现即 InMemory 面），宿主后续按 JDBC 适配实现。`nop-dao` Driver trait（begin/commit/rollback/execute(SqlDesc)/events）**不承载元数据探测——零消费**，moon.pkg 不 import，module map §6.3 行 deps cell 按 WI8/WI3 ⑤ 先例登记「声明未消费——预留边，WI13 对账实测登记」。实消费 deps=`nop-orm-model`（①struct+diff 面）、`nop-eql`（Dialect/quote_ident/方言名）、`nop-core`（惯例面，实核后留）。
- **⑥ moon.work/keys/Non-Goals/独立性**：moon.work 实测 36 members（35 modules + "."）→ 第 37 member 表尾显式增补 `modules/nop-dbtool`；四 gate key + moon-test-member（成员级）+ moon-info/age-docs/plan-check 就序；Non-Goals（JDBC/CLI/在线 DDL/方言全覆盖）封闭；Independence Record 五角色互异且本评审为冷启动亲核（pin 祖先性/文件计数/逐文件对读均本评审实测）。
- **⑦ 工作量边界**：只移 core 面（①-③清单≈DataBaseMeta+比较档序+探测 trait+测试），不移 dbtool-web、beans/autoconfig resources、Upgrader/initializer、rename 配对、分片展开——交付面为 `src/meta/`+`src/sync/` 两包，与 Goals 子包划分一致（Goals 中两处「=裁决」即本裁决①③）。

## Draft Review Record

- dispatch review #review-20261229-0900-wi4-nop-dbtool-plan-1-e97a51c8 to wi4ds-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-0900-wi4-nop-dbtool-plan-1-e97a51c8
  （评审者亲写封闭裁决 ①-⑦ 入计划，含**关键事实修正**：上游 pin 树无 InMemoryDbMeta/IDbMeta（repo-wide grep 零——计划探针锚名误记已订正）；真面=DataBaseMeta.java:141L（productName/schemas/4 能力旗/tables=Map<String,OrmEntityModel>/init()→OrmModel/normalize TableName·ColName——**上游复用 nop-orm-model structs**→meta 包裁决=复用 WI3 OrmModel/Entity/Column/UniqueKey/Index+封闭 DataBaseMeta wrapper）+TableSchemaMeta:32L（catalog/schema）+JdbcMetaDiscovery:664L（javax DataSource/Connection→DataBaseMeta，toggles ignoreUnknownType/includeRelations/includeIndexes/includeUniqueKeys——JDBC 侧=宿主）+OrmModelDiffer:151L（BeanDiffer+FieldSelection：entity key=tableName、column key=10 props、UK key=constraint、index key=name+columns、方言大小写归一、defaultValue 字面转义、isUselessDiff 过滤）+OrmDbDiffer:665L（DdlSqlCreator=ISS-0009 范围外不可移植；排序 add-table→update→remove-table，update 内 addCol→dropIdx→dropUK→dropCol→modifyCol→addUK→addIdx；索引删除显式忽略；UK/索引更新=drop+add）。裁决：sync 复用 WI3 diff_models/apply_diff 八算子面为比较核+私有排序覆写；列类型变更（上游 modifyColumn）超 WI3 封闭算子集→保持响亮 EUnsupportedOp 不扩 nop-orm-model pub face（README delta 行）；ColumnRenamePairing 族（fork 增强）与 shard 扩展（nop-dao 无 shard 面）不移植（README 降级行）；DataBaseUpgrader=宿主排除。探测面=nop-dao Driver 无法承载元数据探测→dbtool 私有 probe trait、nop-dao 零消费不 import、§6.3 deps cell「声明未消费」（WI8/WI3⑤ 先例）。deps 实消费=nop-orm-model+nop-eql+nop-core。上游实测：pin=HEAD 05964ca 祖先；nop-dbtool=23 文件（core main 10 java 2124 行+6 测试+web 宿主排除）。单 WI 有界。）

## Execution

- Executor: wi4ds-executor

### 2026-12-28 执行叙述（exec-wi4ds-1，wi4ds-executor）

- 冷启动执行。上游 READ-ONLY 探针锚实测：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` HEAD `05964ca2c902851d985ec2fcc964e6c8c2c7162c`（= 计划 pin 本体，「pin 为 HEAD 祖先」表述成立）；`nop-persistence/nop-dbtool/` 实测 23 文件（core main 10 java 2124 行 + 6 test java + pom/resources；web=宿主排除）；逐文件对读 DataBaseMeta.java（141L）/TableSchemaMeta.java（32L）/JdbcMetaDiscovery.java（664L）/OrmModelDiffer.java（151L）/OrmDbDiffer.java（665L）；全仓 grep 实证无 InMemoryDbMeta/IDbMeta（Closed Adjudication ① 关键事实修正成立）。
- Closed Adjudication 逐项落地：①meta 包复用 WI3 OrmModel/OrmEntityModel/OrmColumnModel/OrmUniqueKeyModel/OrmIndexModel + 封闭 DataBaseMeta wrapper（产品/驱动四文本位、schemas=TableSchemaMeta{catalog,schema}、四能力旗、tables 按 tableName 键控、to_orm_model 聚合=上游 init() 投影）+ normalize_table_name/normalize_col_name（上游 per-dialect 大小写配置面 → 固定小写投影，module README 降级行）；②比较面字段选择/键位/无用差过滤逐句投影（column 键 name 承担上游 code 角色——code/name 拆分不适用，列改名=remove+add DDL 与上游 code 键行为同形，README 登记行）；③sync 复用 WI3 diff_models（compare）+ apply_diff 单操作发射面 + 私有档序覆写（表 add→update→remove；表内 addCol→dropIdx→dropUK→dropCol→modify 响亮→addUK→addIdx；索引删除忽略 INV-SY3；UK/索引 update=drop+add；唯一私有发射=ALTER TABLE … DROP CONSTRAINT）；列类型变更与列 modify（上游 modifyColumn）均响亮 DbToolError::EUnsupportedOp，不扩 nop-orm-model pub face；④rename 配对/分片展开不移植（README 降级表）；⑤deps=nop-core（@vae.Value/value_eq defaultValue 键 INV-SY6）+nop-eql（Dialect/quote_ident）+nop-orm-model 真消费；nop-dao 零消费不 import（module map §6.3 行「声明未消费」注记已落）；⑥moon.work 第 37 member；⑦交付面 src/meta/+src/sync/ 两包。
- 工具链事实（本 WI 新增）：priv trait/trait 实现仅 wbtest 消费时死代码分析不计数（`unused_type_declaration`/`unused_value` 为 deny-warn 错误）→ 私有面收敛为 main 文件内 priv struct + 固定目录探测入口 `probe_fixed`（stub 语义不变）；跨模块 raise 他模块 suberror 需 `pub(all) suberror`（`pub suberror` 只读——nop-postgres PgAdapterError 先例同形）；泛型语法 `fn[T : Trait] f(...)`（`fn f[T]` 解析错）；不可变 struct 字段变更用 `{ ..base, field: val }` 结构更新；嵌套局部 fn 需显式 `raise` 位（内部 try 全捕获时反而不得标 raise——unused_error_type）；MoonBit Map 无 `.put`（`map[k] = v` 形）；`Map::size()`/`StringBuilder::new()` deprecated → `length()`/`StringBuilder()`。
- 验证（runId exec-wi4ds-1，实跑）：`moon check --deny-warn` / `--target all` / `moon fmt --check` / `moon test --target all` 全 exit 0——全树 wasm **1269** / wasm-gc **1230（1226+4 unsupported）** / js **1232** / native **1274（1272+2 unsupported）**（基线 1257/1218=1214+4/1220/1262=1260+2 均匀 **+12** 零回退零失败）；成员级 `cd modules/nop-dbtool && moon test --target all` 四后端全绿；包级 -p meta 4 / sync 8 = **12 新增测试**；`node tools/check-test-counts.mjs 1269,1230,1232,1274` exit 0；`moon info` mbti ×2 重生成二次运行无 diff；age-docs 三检查 exit 0；`check-plan-receipt-format`（docs/plans/nop-data-service）exit 0；`plan-status --check` exit 0（not delivery-ready pending-reverify 符合预期——复审留 wi4ds-reverifier）；`git status` 仅 moon.work +1 行 + module map §6.3 行 + 新增 module/计划/日志——上游 worktree 脏态为执行前既存（本执行仅只读探针，nop-dbtool 零改动）/原型/其它 module 零触碰，未 commit（交付归 coordinator）。偏差：①priv trait stub 探测入口 `probe_fixed` 落 main 文件（工具链死代码分析面，语义=固定目录 stub 不变）；②DbToolError `pub(all)`（跨包 raise 工具链事实）；③列维度 comment-only 变更按上游 isUselessDiff 实语义 = 有用差（仅 name/stdDataType 过滤 + displayName/comment 互斥消解；UK/Index 维度 name/comment/unique 才过滤）——按上游逐句落地并 README 登记，无用差矩阵测试按实语义钉定；④Phase 2 复审不自签——复审回执留 wi4ds-reverifier。


- 2026-12-28：复审 pass #reverify-wi4ds-reverifier-1-3c4d4a14（wi4ds-reverifier 冷启动独立，零编辑）：裁决③重点 scrutiny 亲读 OrmDbDiffer.java:342 isUselessDiff 实语义——列级仅滤 name/stdDataType+displayName/comment 互解→列 comment-only=有用差（上游发 modifyColumn DDL），执行者上游保真实现正确、lead 摘要系 Evidence 简化（仅 UK/Index 级成立）——已授权执行域修正，仅需修摘要非计划正文；裁决①②④-⑦全源对读成立（WI3 复用/DataBaseMeta 封闭 wrapper/diff_models 核/排序覆写/type-change 响亮/私有 probe trait/nop-dao 零 import grep 证实）；偏差①-⑤ sound；实质抽查（精确语句序列断言/useless-diff 矩阵/双方言）全 pass；门禁复跑全 exit 0（1269/1230=1226+4/1232/1274=1272+2、meta 4+sync 8、moon info 零 diff、counts exit 0）；snapshot payload=3c4d4a146e19bd5a4c0646361a1839537b0e92301db16d68abfc791930806756 base=c4066ff… 复算同 hash 无 divergence=闭口固定点
## Closure
- dispatch audit #audit-20261229-0900-wi4-nop-dbtool-plan-1-c094f943 to wi4ds-closure-auditor

- accepted #audit-20261229-0900-wi4-nop-dbtool-plan-1-c094f943: 2026-12-29 cold-start closure audit pass（wi4ds-closure-auditor，非 executor/reviewer/reverifier/lead，HEAD c4066fff）——实质抽检全绿（WI3 struct 复用+DataBaseMeta 封闭 wrapper/priv DbProbe trait+probe_fixed stub/nop-dao 零 import/OrmDbDiffer 档序覆写 sync_ddl/type-change·modify 响亮 EUnsupportedOp/useless-diff 上游保真实语义（reverifier 订正形）/module map §6.3 行同步含 nop-dao 声明未消费注记+计数 12 订正）；回执面 pass（8 pass 行 grammar/复审回执 #reverify-wi4ds-reverifier-1-3c4d4a14 在案/Independence 五方互异/log WI4 节/plan-check exit 0/receipt-format exit 0）；snapshot 复算 payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77 base=c4066fff… paths=[15]——初判 proof 行 3c4d4a14 系 reverifier 散文回执非豁免面移位（lesson 10 形，WI3 先例同构），coordinator 收口同轮重锚后逐位一致；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、js -p entropy-cloud/nop-dbtool/sync 8/8。roadmap WI4 勾选 post-commit（payload 外）。payload=e789e4bb4aa80640325aa3bbba3ed4da09ad0a927d78726163402bd6764a9a77 ownership=whole-files

## Deferred But Adjudicated

（JDBC 连接/驱动 → 注入/宿主；迁移 CLI → 宿主；在线 DDL/大数据量策略 → 后续；方言全覆盖 → 裁决清单外降级；历史版本表 → 后续）
