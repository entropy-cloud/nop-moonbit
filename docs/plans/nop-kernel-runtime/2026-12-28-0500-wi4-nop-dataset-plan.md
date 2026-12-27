---
status: active
mission: nop-kernel-runtime
work-item: M1-WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-0500-wi4-nop-dataset-plan nop-dataset module（DataSet/DataTable 行列类型、聚合、排序与数据集模型）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M1-WI4；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1 表行 `nop-dataset`；Evidence: `docs/moonbit-guide/05-nop-platform/platform-landscape.md`（基础内核行，评级高，**无专用深挖文档**——设计依据以共享 Nop worktree 上游源码只读探针为准：`nop-kernel/nop-dataset` 65 个 Java 文件，IDataSet/IDataSetMeta/Row 契约面）
> Related: deps nop-first-batch WI4（nop-core Value）；WI1/WI2/WI3 先例（moon.work 增补/suberror/INV/README/mbti/moon.work 13 members 现状——本期增补第 14）

## Current Baseline

- `modules/nop-core`（Value 动态值域——nop-cache WI3 已确立 [String, Value] 单态化先例）、nop-serialization/nop-vfs/nop-cache 三 module 交付；moon.work 13 members。
- 上游只读探针：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-kernel/nop-dataset/`（IDataSet/IDataSetMeta/Row 与 impl 族：LimitDataSet/TransformedDataSet/DataSetCacheData/SingleColumnRow/ProjectDataSetMeta 等 + binder/record 子面——binder/record 属 JPA/record-mapping 交互面，本期只取核心数据集模型）。
- Evidence 薄：platform-landscape 仅表行提及（复杂度高）——本 WI 设计依据 = 上游源码契约探针 + module map 行职责（行列类型/聚合/排序/数据集模型），探针出处逐项记入 README/INV。

## Goals

- 新 module `modules/nop-dataset/`（moon.mod §4.4 + import nop-core），子包划分（初版，按上游核心面裁剪）：
  - `src/meta/`：`DataSetMeta`/`FieldMeta`（列名/列序/类型标签——类型标签用 `String` 名对齐上游 getType 名空间，不做 Java Class 映射）+ rename/project 变换（对齐 ProjectDataSetMeta/RenameDataFieldMeta）。
  - `src/row/`：`Row` 契约（按列序/列名取值，Value 域）+ `SingleColumnRow`/数组行实现（对齐 SingleColumnRow）。
  - `src/dataset/`：`DataSet` trait（meta + 行迭代/按索引取行/聚合/排序）+ 内存实现（`ArrayDataSet`）+ 变换算子（limit/transform/cache-to-array，对齐 LimitDataSet/TransformedDataSet/DataSetCacheData）。
  - `src/agg/`：聚合算子（count/sum/min/max/avg/groupBy——Value 域数值语义沿用 nop-core Dec/Int 谱系）+ 排序（多列 asc/desc 比较器，Value 可比较子集：同型 Int/Dec/Str，跨型显式错误）。
- 契约保真/降级表（module README）：binder（DataParameterBinder 族）= JDBC 交互面宿主降级；record input/output（record-mapping 交互）= 留 nop-record-mapping 对接 WI；游标/懒加载 = 内存实现 eager（上游 lazy 流式为宿主面降级声明）。
- 发布要件：INV ×4、README ×4 + module README、`moon info` mbti；`moon.work` 第 14 member；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰。

## Non-Goals

- binder/record-mapping 交互面（后续对接 WI）；JDBC/游标懒加载（宿主）；xplat 数据源（Excel/CSV 解析属格式族）；分组聚合的 SQL 方言面。

## Task Route

- Type: `implementation`（新 module：上游契约探针驱动的纯实现）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dataset && moon test --target all` |
| `moon-info` | `cd modules/nop-dataset && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-0500-wi4-nop-dataset-plan.md` |

## Phase 1 — meta/row 包

Targets: `modules/nop-dataset/{moon.mod, README.mbt.md, src/meta/*, src/row/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 14 member + meta（meta/field + rename/project）+ row（契约 + SingleColumnRow/数组行）+ 测试（探针出处注记）。
- pass moon-test-member exec-wi4kr-1-1 exit=0
- [x] Proof: 成员级四后端绿；mbti 重生成。
  - pass moon-info exec-wi4kr-1-2 exit=0

Exit Criteria:

- [x] meta/row 绿；要件就位。
  - pass moon-check exec-wi4kr-1-3 exit=0

## Phase 2 — dataset/agg 包 + 全树验证

Targets: `src/dataset/*, src/agg/*`, owner doc 状态同步, 本计划

- [x] Add: DataSet trait + ArrayDataSet + limit/transform/cache 变换 + agg（count/sum/min/max/avg/groupBy）+ 多列排序；端到端测试（建表→投影→过滤式变换→聚合→排序断言）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。
  - pass moon-test-all exec-wi4kr-1-4 exit=0
  - pass moon-check-all exec-wi4kr-1-5 exit=0
  - pass moon-fmt exec-wi4kr-1-6 exit=0
  - pass age-docs exec-wi4kr-1-7 exit=0
  - pass plan-check exec-wi4kr-1-8 exit=0

Exit Criteria:

- [x] 四包就位、全树四后端绿、发布要件齐。
  - 成员级包计数 meta 13 / row 7 / dataset 7 / agg 14 = 41 新增测试（各后端一致）。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游契约探针逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi4kr-1-1 exit=0 payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b
- pass moon-check-all exec-wi4kr-1-2 exit=0 payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b
- pass moon-fmt exec-wi4kr-1-3 exit=0 payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b
- pass moon-test-all exec-wi4kr-1-4 exit=0 payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b
- pass moon-test-member exec-wi4kr-1-5 exit=0 payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b
- pass moon-info exec-wi4kr-1-6 exit=0 payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b
- pass age-docs exec-wi4kr-1-7 exit=0 payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b
- pass plan-check exec-wi4kr-1-8 exit=0 payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b
- payload 892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b base=3acba8f24d7d231d6c8d96bb16b82776b60e8feb paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-0500-wi4-nop-dataset-plan.md","modules/nop-dataset/moon.mod","modules/nop-dataset/README.mbt.md","modules/nop-dataset/src/agg/agg_test.mbt","modules/nop-dataset/src/agg/agg.mbt","modules/nop-dataset/src/agg/moon.pkg","modules/nop-dataset/src/agg/README.mbt.md","modules/nop-dataset/src/dataset/dataset_test.mbt","modules/nop-dataset/src/dataset/dataset.mbt","modules/nop-dataset/src/dataset/moon.pkg","modules/nop-dataset/src/dataset/README.mbt.md","modules/nop-dataset/src/meta/meta_test.mbt","modules/nop-dataset/src/meta/meta.mbt","modules/nop-dataset/src/meta/moon.pkg","modules/nop-dataset/src/meta/README.mbt.md","modules/nop-dataset/src/row/moon.pkg","modules/nop-dataset/src/row/README.mbt.md","modules/nop-dataset/src/row/row_test.mbt","modules/nop-dataset/src/row/row.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: wi4kr-plan-reviewer · Executor: wi4kr-executor · 复审: wi4kr-reverifier · Closure audit: wi4kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-0500-wi4-nop-dataset-plan-1-d94b6f12 to wi4kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-0500-wi4-nop-dataset-plan-1-d94b6f12
  （4 项必需修正后通过：①REQUIRED——聚合/排序出处声明为 MoonBit 侧扩展非上游保真（上游 65 文件 grep 零聚合/排序契约；上游实态=流式 JDBC ResultSet 包装 IRecordInput 族）+ 执行者必读 12 文件清单；②REQUIRED——meta 类型标签钉 StdDataType 名空间（值域子集 boolean/int/long/double/decimal/string，其余显式降级）+ 大小写不敏感名索引裁决（首注册胜）；③REQUIRED——补契约面：isCaseInsensitive/getFieldIndex/hasField、detach 语义=eager 全 detached 降级声明、IComplexDataSet+rowmapper 子族入 Deferred；④REQUIRED——agg 陷阱钉定：混合 Int/Dec 经 promote/to_dec 升 Dec、VNull 跳过/avg 分母非空/空组 None、avg 恒 dec_div 固定 scale、groupBy value_eq 跨型归组注记、排序跨型=IncomparableColumnsError。评审确认：4 包划分忠实、Value 域算子（value_add/value_compare/promote/to_dec/dec_div）支撑充分、moon.work 14 members 算术正确、phases/keys/Non-Goals/independence 合规。）

## Execution

- Executor: wi4kr-executor
- Executed: 2026-12-28（冷启动独立执行）

- **Phase 1 脚手架 + meta/row 包**：新 module `modules/nop-dataset/`（moon.mod §4.4：`entropy-cloud/nop-dataset@0.1.0`、`source = "src"`、`repository = ""`、`license = "MIT"`、`preferred_target = "wasm"`、显式 `import { "entropy-cloud/nop-core@0.1.0" }`）+ module README.mbt.md（保真/降级表：binder=host、record input/output=Deferred、流式/懒加载=eager 全 detached 降级、IComplexDataSet+rowmapper=Deferred；扩展 vs 上游保真声明——agg/sort 为 MoonBit 侧扩展非上游保真，裁决①）+ `moon.work` 第 14 member。`src/meta/`：`StdType` 类型标签（StdDataType 名空间子集 boolean/int/long/double/decimal/string，其余标签 `FieldMeta::from_tag` 构造即 `UnsupportedFieldType` 显式降级——裁决②）+ `FieldMeta`/`DataSetMeta`（列名/列序/类型标签；大小写不敏感名索引**首注册胜**，对齐探针 BaseDataSetMeta putIfAbsent；`field_index` 未知列 raise `UnknownColumn` 对齐上游抛错面）+ `project`（投影内下标 + hasField 不委托源 meta，探针 ProjectDataSetMeta 裁决面）+ `rename`（**MoonBit 侧扩展本地裁决**：源序原位改名 + `Array[(String,String)]` 传参——上游 LinkedHashMap 宿主 Map 迭代序不可移植，README 声明非上游保真）+ `DataSetError` 域 suberror（UnknownColumn/UnsupportedFieldType/IncomparableColumns/NonNumericAggregate）。13 test。`src/row/`：`Row` trait（`pub(open)`；按列序取值 → nop-core `Value`、列数、值数组、detached）+ `get_by_name`/`to_map` 自由函数（trait 对象面——本工具链 trait 名不可作扩展方法接收者命名空间，`fn Row::m(self : &Row,…)` parse 拒，落自由函数）+ `ArrayRow`（越界 → VNull 本地裁决）+ `SingleColumnRow`（探针 impl/SingleColumnRow.java：fieldCount=1、index≠0 → VNull、detached=true、不可变即只读；写面 = binder 宿主降级，无静默写）。7 test。
- **Phase 2 dataset/agg 包 + 全树验证**：`src/dataset/`：`DataSet` trait（`pub(open)`；meta + 行数 + 按索引取行 = IDataSet + IRecordInput eager 投影）+ `ArrayDataSet`（行即建即 detached——**裁决③ eager 全 detached 降级**）+ `limit`/`LimitDataSet::limit`（探针 LimitDataSet maxCount 上限 + 单调收窄折叠）+ `transform`/`TransformedDataSet`（探针 TransformedDataSet 行级变换 + 可换 meta）+ `cache_to_array`（探针 DataSetCacheData meta+records 物化——sql/range = JDBC 宿主面降级）+ `to_arrays`。7 test。`src/agg/`（**MoonBit 侧扩展，非上游保真**——裁决①）：`count`（非空计数）/`sum`（VNull 跳过；全 Int → VInt；混合 Int/Dec 经 promote/to_dec 升 VDec；空集 None；非数值非空显式 `NonNumericAggregate`）/`min`/`max`（VNull 跳过、同型 value_compare、空集 None、跨型 raise `IncomparableColumns`）/`avg`（分母=非空计数、恒 dec_div 固定 `AVG_SCALE=4` HALF_UP、Int 列同走 to_dec、空组 None）/`group_by`（键 `value_eq` 数值感知——VInt(1) 与 VDec(1.0) 同组跨型归组注记；组序=首现序本地裁决）/`sort_rows`（多列 asc/desc `SortSpec`；同型可比 Int/Dec/Str、跨型含 Int vs Dec 显式 `IncomparableColumnsError`——裁决④；VNull 位序 asc 首位/desc 末位本地裁决；插入排序稳定）。14 test（含端到端：建表→投影→过滤式变换→limit→cache 物化→聚合→排序断言）。owner doc：module map §6.1 `nop-dataset` 行 →「已提升为正式 module」。
- **发布要件**：四包 INV 注释头（INV-M1/INV-R1/INV-D1/INV-A1，探针出处逐项在案）+ README.mbt.md ×4 + module README（保真/降级表 + 扩展 vs 保真声明 + 本地设计决策族）+ `moon info` 四包 mbti 重生成（pkg.generated.mbti 为 gitignored 生成面，不入 payload）。
- **验证记录（实跑，2026-12-28）**：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0、`moon test --target all` exit 0——全树 wasm **677** / wasm-gc **638（634+4 unsupported）** / js **640** / native **682（680+2 unsupported）**（基线 wasm 636/wasm-gc 593+4/js 599/native 639+2 零回退零失败，各后端 +41）。成员级 `cd modules/nop-dataset && moon test --target all` 四后端全绿；包级 meta 13 / row 7 / dataset 7 / agg 14 = **41 新增测试**（各后端一致）。`moon info` 无源面漂移；age-docs 三检查 exit 0；`check-plan-receipt-format` exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`git diff examples/ src/ nop-compat/` 为空——原型/Nop 侧未动；nop-serialization/nop-vfs/nop-cache 零触碰。
- **偏差注记**：①trait 对象面函数化：`pub fn Row::m(self : &Row, …)` 扩展方法形本工具链 parse 拒（「Row is a trait, not a type」实测）→ `get_by_name`/`to_map` 落自由函数（nop-vfs `ResourceStore::read` 限定调用先例同源）；②工具链事实族延续 WI3：`try?` 已移除（受检错误捕获以本地 Att 枚举/`Option[Error]` catch 承载，绕开 `result_error_return` lint 的 API 形态）、黑盒测试包 `@pkg.` 限定 + `import {...} for "test"`、`Map::new()` deprecated → `Map::from_array`、顶层泛型函数 `fn[T] name`、测试块内不可声明本地类型（提升至文件顶层）；③rename 列序钉定源序 + `Array[(String,String)]` 传参（上游宿主 Map 迭代序不可移植——README 本地裁决在案）；④ArrayRow 越界返回 VNull（上游 SingleColumnRow 越界面语义推广，README 在案）。


- 2026-12-28：复审 pass #reverify-wi4kr-reverifier-1-b2ccdd70（wi4kr-reverifier 冷启动独立复审，零编辑）：裁决①②③④逐项 pass（agg/sort 扩展声明无上游保真标签、StdType 子集+首注册胜索引、eager 全 detached+IComplexDataSet/rowmapper Deferred、④钉定语义测试全在 meta_test/agg_test）；上游 5+ 文件保真抽查 pass（SingleColumnRow index≠0→VNull、LimitDataSet 单调折叠、ProjectDataSetMeta、putIfAbsent 首注册胜）；门禁复跑全 exit 0（wasm 677/wasm-gc 634+4/js 640/native 680+2、包计数 13+7+7+14=41、moon info 无漂移、age-docs/receipt-format/plan-status）；快照重算 payload=b2ccdd70c1bebe5024d1b4a502f18895311adf5c49335152f5db065a35dfeacf base=3acba8f2 与回执零分歧；零 P0/P1
## Closure
- dispatch audit #audit-20261228-2026-12-28-0500-wi4-nop-dataset-plan-1-4e77c0d5 to wi4kr-closure-auditor
- accepted #audit-20261228-2026-12-28-0500-wi4-nop-dataset-plan-1-4e77c0d5: 2026-12-28 closure audit PASS（wi4kr-closure-auditor 冷启动独立收口审计，异于 executor/plan-reviewer/reverifier，零编辑）：实质抽查 pass（meta StdType 子集 + UnsupportedFieldType 显式降级 + case-insensitive 首注册胜测试；agg 钉定语义测试全在案——混合 Int/Dec 升 VDec、VNull 跳过、avg 恒 dec_div AVG_SCALE=4 HALF_UP、空组 None、group_by value_eq 跨型归组、排序跨型 IncomparableColumnsError；eager 全 detached 降级 README+INV-D1 在案；INV ×4 探针出处 + README ×4 [agg 为声明扩展、引用 grep-zero 裁决①]）。回执语法 + payload 复算零分歧：commit-plan --snapshot 22 dirty paths → payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b base=3acba8f2 与 Verification proof 行逐字匹配。门禁复跑 exit 0：moon check --deny-warn / moon fmt --check / moon test --target js agg 14/14 + meta 13/13 / age-docs 三检查 / plan-status --check / check-plan-receipt-format。roadmap WI4 未勾选（payload-excluded，coordinator 验收后置勾）。注记：reverifier 回执文本内引 payload=b2ccdd70 为陈旧值（其复审后计划面又经补录编辑），实态复算以 bb6096c6 为准，不影响完整性。payload=892c9114fd18380df4dae9b4403e64d52d86fce3294d95dd7aeb4dbe3f91de8b ownership=whole-files



## Deferred But Adjudicated

（binder/record-mapping 交互面 → 对接 WI；JDBC/游标懒加载 → 宿主；Excel/CSV 数据源 → 格式族；SQL 方言聚合 → 查询族）
