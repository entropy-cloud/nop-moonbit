---
status: active
mission: nop-data-service
work-item: M1-WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-0700-wi2-nop-query-plan nop-query module（QueryBean 结构化查询、主子表维度对齐、内存合并执行——纯逻辑面）

> Source: `docs/roadmaps/nop-data-service-roadmap.md` M1-WI2；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.4；Evidence: `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md` §2/§3（QueryBean 模型 fields/joins + QueryFieldBean{name,owner,aggFunc,alias,label}；DQL 核心算法=MdxQuerySplitter.split() 主查询+N 子查询→内存 Hash Join 按 dimFields 对齐；**owner doc 全坑清单**：主查询属性透传清单 11 项/groupBy 复制不透传/结果字段名唯一（重复抛 query-duplicate-field-label）/expression·formula·aggregates 不支持即抛 query-unsupported-field-attr/分页优化（主表先分页+子表 IN 分片默认 1000+空主表跳过）/维度字段自动推断三规则/existsByQuery 只判主查询）
> Related: deps nop-first-batch WI4（nop-core ✓）/WI5（nop-eql ✓——SQL 文本生成复用 gen_sql 面）；moon.work 第 35 member

## Current Baseline

- moon.work 34 members；nop-dao（WI1）/nop-eql（SQL 生成面）交付。
- 上游只读探针锚（path@commit，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD `43705cac` 祖先（已验 `merge-base --is-ancestor`），ISS-0045 形）：MdxQuerySplitter=`nop-persistence/nop-orm/src/main/java/io/nop/orm/mdx/MdxQuerySplitter.java`、MdxQueryExecutor=`.../mdx/MdxQueryExecutor.java`（同目录）；QueryBean/QueryFieldBean/QuerySourceBean=`nop-kernel/nop-api-core/src/main/java/io/nop/api/core/beans/query/*.java`。上游 `nop-query` 直挂包不存在（Evidence 锚=dql-query.md owner doc）。

## Goals

- 新 module `modules/nop-query/`（moon.mod §4.4，import nop-core + nop-eql），子包划分（初版——评审后定稿）：
  - `src/model/`：QueryBean/QueryFieldBean/QuerySourceBean 结构化查询模型（Evidence §2 字段面）+ 透传清单封闭常量（11 项）+ 不支持属性校验（expression/formula/aggregates → 错误）+ 字段名唯一校验（重复→错误）+ 维度自动推断三规则。
  - `src/exec/`：split（主查询+N 子查询划分，groupBy 复制语义）+ 内存 Hash Join 合并（dimFields 对齐、null 保留、IN 分片默认 1000、空主表跳过子查询）——SQL 执行=注入 QueryRunner 接口（测试 stub 返回行集）；SQL 文本生成复用 nop-eql gen_sql 面（评审核定，见 Closed Adjudication ⑤）。
- 发布要件：INV ×2、README ×2 + module README（保真/降级表：JDBC 执行=宿主/注入；ORM 关联配置取子查询源=注入关联解析接口；GraphQL/REST 通道=宿主；sql-lib.xml `<query>` 标签解析=后续或降级）、`moon info` mbti；moon.work 第 35 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- JDBC/真实执行（注入接口+stub）；ORM 关联配置真实解析（注入接口）；GraphQL/REST 通道（宿主）；sql-lib.xml 解析（裁决）；existsByQuery 面（后续）。

## Task Route

- Type: `implementation`（新 module：结构化查询模型+对齐合并纯逻辑）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-query && moon test --target all` |
| `moon-info` | `cd modules/nop-query && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-data-service/2026-12-29-0700-wi2-nop-query-plan.md` |

## Phase 1 — model/exec 包 + 全树验证

Targets: `modules/nop-query/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 35 member + 查询模型/透传清单/校验/维度推断 + split/Hash Join 合并（注入 runner）+ 错误面 + README/INV + mbti + 测试（透传清单矩阵、校验错误、推断三规则、split 划分、合并对齐矩阵：null 保留/IN 分片/空主表跳过/字段冲突错误）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 两包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照 Evidence 坑清单逐项+门禁复跑）→ 复审回执；计划回执；日志一节。（Phase 2 复审不自签——复审回执留 wi2ds-reverifier；日志一节已由执行者落）
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi2ds-1-1 exit=0 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29
- pass moon-check-all exec-wi2ds-1-2 exit=0 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29
- pass moon-fmt exec-wi2ds-1-3 exit=0 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29
- pass moon-test-all exec-wi2ds-1-4 exit=0 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29
- pass moon-test-member exec-wi2ds-1-5 exit=0 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29
- pass moon-info exec-wi2ds-1-6 exit=0 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29
- pass age-docs exec-wi2ds-1-7 exit=0 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29
- pass plan-check exec-wi2ds-1-8 exit=0 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29
- payload 1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29 base=33df66ad3cef04016629fd6207a666a567b1263c paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-data-service/2026-12-29-0700-wi2-nop-query-plan.md","modules/nop-query/README.mbt.md","modules/nop-query/moon.mod","modules/nop-query/src/exec/README.mbt.md","modules/nop-query/src/exec/exec.mbt","modules/nop-query/src/exec/exec_wbtest.mbt","modules/nop-query/src/exec/moon.pkg","modules/nop-query/src/exec/split.mbt","modules/nop-query/src/model/README.mbt.md","modules/nop-query/src/model/model.mbt","modules/nop-query/src/model/model_wbtest.mbt","modules/nop-query/src/model/moon.pkg","moon.work"]

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

## Independence Record

- Plan author: lead · Plan review: wi2ds-plan-reviewer · Executor: wi2ds-executor · 复审: wi2ds-reverifier · Closure audit: wi2ds-closure-auditor（互异、冷启动）

## Draft Review Record

### 2026-12-29 冷启动独立评审（wi2ds-plan-reviewer）——裁决：通过（评审者已将闭环裁决写入上方 `Closed Adjudication` 节）

逐项核对 @5b0e96ca（HEAD `43705cac` 祖先已验）：透传清单 11 项逐字一致（`MdxQuerySplitter.getMainQuery`）；维度推断三规则、合并算法（hash-join by dimFields/null 保留/IN 1000 分片/空主表跳过/existsByQuery 只判主查询）与源一致，Evidence 简化处（label 派生规则、dimValue 字符串归一、多维度 OR-of-AND 不走 IN 分片、子表过滤仅优化）已在裁决④补钉。SQL 生成裁决⑤：gen_sql 面实核 `modules/nop-eql/src/pkg.generated.mbti`，非聚合路径可复用、聚合路径 nop-query 内合成、不扩 nop-eql pub face。QueryRunner 接口形状⑥、sql-lib.xml 关闭裁决⑦、探针 path@commit 钉定（Baseline）、moon.work 34→35、deps 真实、keys/Non-Goals/independence/effort 有界——全部就位。无 REQUIRED 修正项；执行者按 Closed Adjudication ①–⑧ 执行。

- dispatch review #review-20261229-0700-wi2-nop-query-plan-1-a40dbc4f to wi2ds-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-0700-wi2-nop-query-plan-1-a40dbc4f

## Execution

- Executor: wi2ds-executor
- Executed: 2026-12-29（冷启动独立执行）

- **探针复核**：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 对 worktree HEAD `43705cac` `merge-base --is-ancestor` 实测通过。逐文件全文读毕：`MdxQuerySplitter.java`（getMainQuery 透传 11 项逐字/getSubQuery 两族/splitFields 校验序/addDimFields/resolveSubDimFields 三源/dimFieldsMatch 计数）、`MdxQueryExecutor.java`（findList 驱动/mainMapper dimIndex/buildDimFilter 单维 IN 分片+isNull、多维 OR-of-AND/buildDimValue toString+NULL 保留）、beans/query 五 bean（字段逐字）。
- **model 包（裁决①②⑤③模型侧）**：QueryBean/QueryFieldBean/QuerySourceBean/OrderFieldBean/GroupFieldBean 结构投影 + `PASS_THROUGH_FIELDS` 11 项逐字函数常量（Array 非法 const，WI8 先例）+ `validate_query` 校验序封闭（aggregates → 逐字段 expression → formula → label 唯一）+ `label()` 派生（alias ?? aggFunc(name) ?? name）+ `infer_main_dims` 三规则（显式 → groupBy → 非聚合回退主键 → 全聚合 global_agg 空维度）+ `QueryModelError` suberror 六变体。偏差登记（README 保真/降级表）：`expression`/`aggregates` 存在性 Bool 承载（validate 即报错，无载荷语义，上游 checkFieldAttr/split 同判）；`filter` 以 nop-eql `Cond` 承载（⑥裁决）；`alias` 为工具链保留字 → `alias_name`/`join_alias`/`owner_alias` 改名（JSON 键面不变）。
- **exec 包（裁决②③④⑥⑦）**：`ModelResolver` pub(open) trait（primary_entity_name/pk_columns/relation——ORM 关联配置=注入接口）+ `split`（透传 11 项复制、groupBy 深复制、timeout 无字段位；join 别名未消费跳过、关系推导子查询按主表维度下标定位、固定值 join 条件转等值过滤、未覆盖维度退化 `refProp.<dim>`、dims 计数不匹配 EDimFieldsMismatch、子表字段声明而主查询无维度 ENoDimFields）+ `execute` 驱动（主查询先分页→dimIndex→子查询回填；dimValue toString 归一 NULL 保留 VNull；单维 IN 分片 `IN_CHUNK_MAX=1000` + isNull 分支；多维 OR-of-AND(eq/isNull) 不走 IN；空主表跳过全部子查询；正确性=dimIndex 精确匹配、未命中子行忽略；filterSub=分页或带过滤仅优化）+ `QueryRunner` pub(open) trait（非 raising，stub 行集，宿主降级 INV 先例 nop-dao Driver）+ SQL 分派：非聚合/子查询走 nop-eql `Select`/`Cond` 面（含 Postgres FETCH FIRST 分页形态实测），聚合主查询本包私有合成（agg 列直出+GROUP BY+私有 Cond 发射面，不扩 nop-eql pub face——grep 实核 nop-eql mbti 零变化）。
- **测试 28 块（model 12 / exec 16）**：透传清单逐字矩阵 + groupBy 深复制断言 + timeout 不透传（含/不含 SQL 逐字相等）；校验序四向 + 重复 label + 干净通过；label 三态；推断规则一/二/三/四；split 划分计数四向；主键回退下标/internal 追加；子查询维度解析三源 + 全聚合 ENoDimFields；合并对齐（同维度值多行回填/internal 列排除结果标签）；null 维度保留 + IS NULL 分支；1500 维度值 → 2 个 IN 分片；多维度 OR-of-AND 无 IN；空主表跳过（runner 仅 1 次调用）；子表过滤仅优化 + 精确匹配忽略；聚合合成形态（sum("amount")/GROUP BY）+ 显式维度并入 GROUP BY + 全聚合+子表字段失败路径；失败路径三向（dup/mismatch/unknown-rel）；DISTINCT/ORDER BY/分页形态。
- **发布要件**：moon.work 第 35 member（`modules/nop-query`，HEAD 单行 diff 实核）；module README（derivation + 保真/降级表 10 行）+ 包 README ×2 + INV 头注（model INV-QM1~QM5 / exec INV-QX1~QX4+QE1~QE4+QS1）+ `moon info` mbti ×2（gitignored 生成面，二次运行 no work to do）；module map §6.4 `nop-query` 行 →「已提升为正式 module」。
- **验证记录（实跑，2026-12-29）**：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0（fmt 归一后零 diff）、`moon test --target all` exit 0——全树 wasm **1237** / wasm-gc **1198（1194+4 unsupported）** / js **1200** / native **1242（1240+2 unsupported）**。基线对照：dispatch 记录基线 1209/1170=1166+4/1172/1214=1212+2；执行者冷启动复测（nop-query 移出 moon.work 实测）真实 HEAD 基线为 1209/1170=1166+4/1172/1214=1212+2（WI2 复审订正：执行者复测跑丢 nop-dao 12 测——1197 为错误值；WI1 三方回执互证 dispatch 基线正确）（dispatch 数字含 -12/后端漂移，如实登记）；本 WI +28（model 12 + exec 16）uniform，四后端零回退零失败。成员级 `cd modules/nop-query && moon test --target all` 四后端全绿（workspace 全量口径）；包级 -p model 12 / exec 16。`node tools/check-test-counts.mjs 1237,1198,1200,1242` exit 0；age-docs 三检查 exit 0；`check-plan-receipt-format`（docs/plans/nop-data-service）exit 0（0 malformed）；`plan-status --check` exit 0（pending-reverify 符合预期）；`git status` 仅 moon.work +1 行 + module map 1 行 + 新增 module/计划/日志；上游 worktree `ai-dev/*` 为执行前置脏态（非本执行触碰，本执行仅只读 git/cat 探针）。不 commit（executor 授权边界）。
- **偏差注记**：①dispatch 基线数字 -12/后端漂移（实测 1209/1170=1166+4/1172/1214=1212+2（WI2 复审订正：执行者复测跑丢 nop-dao 12 测——1197 为错误值；WI1 三方回执互证 dispatch 基线正确） 为 HEAD `33df66a` 真实基线，本 WI 实增 +28 uniform——新基线 1237/1198=1194+4/1200/1242=1240+2 已由 check-test-counts pin）；②`expression`/`aggregates` 存在性承载、`alias` 保留字改名、`filter`→Cond、QuerySourceBean alias/source_name 必填 String 编码（均 README 保真/降级表登记）；③子查询 SQL 不分页（findAll 语义，上游同形）；④维度键编码采用无歧义长度前缀字符串（上游复合 List 键的字符串编码投影，NULL 用独立标记 `n`）；⑤Phase 2 复审不自签——复审回执留 wi2ds-reverifier。


- 2026-12-28：复审 pass #reverify-wi2ds-reverifier-1-eb43316a（wi2ds-reverifier 冷启动独立，零编辑）：基线分歧裁决=执行者 −12 主张错误（dispatch 基线 1209/1170=1166+4/1172/1214=1212+2 正确——WI1 三方回执互证+HEAD docs-only+实测 1237=基线+28 逐位吻合；执行者 1197→1237 delta=+40 自相矛盾，其复测跑丢 nop-dao 12 测；非 ISS-0044 家族；P2×1：计划偏差注记① 基线句已闭口前订正 grep-verified）；binding ①–⑧ 全实核（透传 11 项逐行对读/校验序/label 派生/合并细节全组/SQL 分派/nop-eql diff=0/traits/sql-lib 降级）+ 偏差三项 sound；门禁复跑全 exit 0（1237/1198=1194+4/1200/1242=1240+2 RAW、包级 model 12+exec 16（注意裸 -p 前缀陷阱已记录）、moon info 零 diff、counts 正向 exit 0+负向 exit 1 实证）；snapshot payload=eb43316a… base=33df66ad… 与回执一致=闭口 fixed point 无 divergence
## Closure
- dispatch audit #audit-20261229-0700-wi2-nop-query-plan-1-7f2c8b19 to wi2ds-closure-auditor
- accepted #audit-20261229-0700-wi2-nop-query-plan-1-7f2c8b19: 2026-12-29 cold-start closure audit pass（wi2ds-closure-auditor，非 executor/reviewer/reverifier/lead，HEAD 33df66ad）——substance 抽检全绿（11 项透传/校验序/label 派生/合并细节 IN 分片+OR-of-AND+空主表跳过/traits/nop-eql pub face 零扩/module map §6.4 行同步/P2 基线句订正落地）；回执面 pass（reverifier 回执 #reverify-wi2ds-reverifier-1-eb43316a 在案/Independence 五方互异/log WI2 节/plan-check exit 0/receipt-format exit 0）；snapshot 复算 payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29 base=33df66ad… paths=[15] 与 proof 行逐字节一致（P2 修后 receipt 重打戳=digest-stable 规范化）；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、js -p exec 16/16。roadmap WI2 勾选 post-commit（payload 外）。payload=1d8ee5ef175a2ef4ade4b629ee1a930d417d1a826dbc204ba79673343e7cdb29 ownership=whole-files



## Deferred But Adjudicated

（JDBC 执行 → 注入/宿主；ORM 关联配置真实解析 → 注入接口；GraphQL/REST 通道 → 宿主；sql-lib.xml `<query>` 解析 → 裁决处置；existsByQuery → 后续；分布式/游标分页深语义 → 后续）
