---
id: ISS-0058
title: EQL 残余语法缺口九子项无落点——roadmap WI6 行宣称面超载（三件零实现零延期登记 + 四件延期环形无落点 + 可检索加密 WI8 零提及），冻结计划正文不回改，唯一登记面 = 本 issue
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/audits/2026/2026-12-31-orm-compat-wi10-deep-audit.md
  captured_at: 2026-12-31T08:00:00+08:00
observed: 深度审核 F-1（P1）实证：orm roadmap WI6 行（已勾选）语法面清单超出已交付 + 已登记延期范围——`modules/nop-eql/src` 全六文件 grep `time.zone|timezone`/`cast|collate|uuid`/`dead` 零命中（零实现零延期登记三件）；WI6 计划 Deferred 四件延期「→orm WI7」，WI7 计划 Deferred verbatim「EQL 语法 → WI6」弹回形成无落点环；可搜索加密延期「→WI8」，WI8 计划 grep `可搜索加密|searchable|加密` 计数 0。已交付面 = 九查询语义族（`modules/nop-eql/README.mbt.md` L40 权威口径，代码面与 README 一致，诚实）。
expected: 已勾选工作项行的范围宣称面 ⊆ 交付面 ∪ 已登记延期/缺口面；每一未实现或延期子项有唯一已登记 carrier 与重开条件，不得以环形或零提及短语维持表面可达性。
evidence: |
  WI11 executor 独立复核（worktree branch nop-orm-compat，main @ 2f2f4f9）：
  - 零实现零登记：`modules/nop-eql/src` grep `time.zone|timezone` = 0、`cast|collate|uuid` = 0、`dead` = 0；WI6 计划（2026-12-29-9700）(c) DELTA 九族与 Deferred L74 均不含 AT TIME ZONE / CAST-UUID-collate 拒绝 / 方言死标志。
  - 环形：WI6 计划 L74 Deferred「ROLLUP/CUBE/GROUPING、upsert/returning、DML 别名归一、FOR UPDATE 变体、sql-lib 路径→orm WI7」；WI7 计划（2026-12-29-a000）Deferred verbatim「真实 DB → 宿主；传输层 → api；EQL 语法 → WI6」——环 WI6→WI7→WI6 无落点；两计划正文与 `modules/nop-query/src` 同族 grep 均 0。
  - 零提及：WI8 计划（2026-12-31-a700）grep `可搜索加密|searchable|加密` = 0。
  - 注销确认：sql-lib 路径→WI7 已交付、表达式求值→dsl WI6 已交付，两 carrier 有效不计入。
links:
  - docs/audits/2026/2026-12-31-orm-compat-wi10-deep-audit.md
  - docs/roadmaps/nop-orm-compat-roadmap.md
  - docs/plans/nop-orm-compat/2026-12-29-9700-wi6-orm-eql-compat-plan.md
  - docs/plans/nop-orm-compat/2026-12-29-a000-wi7-orm-querybean-compat-plan.md
  - docs/plans/nop-orm-compat/2026-12-31-a700-wi8-orm-extensions-compat-plan.md
---

## 处置与重开条件

唯一 carrier = 本 issue（ISS-0058 九子项逐节登记；冻结计划 WI6/WI7/WI8 正文零字节改动，环形 carrier 以 roadmap WI6 行勘误锚 + 本 issue 注销）；roadmap 范围宣称权威面 = 九族交付 ∪ 本 issue 登记。零 ISS-0054 channel-gap 行。

### (a) 零实现零延期登记 ×3

1. **`AT TIME ZONE`**（时区转换表达式）：上游语义 = datetime 值按指定 zone 规则换算的投影表达式（Nop EQL 语法面支持）。当前 MoonBit 侧零实现、WI6 计划 DELTA/Deferred 均未登记。
   重开条件：后续 WI / 深度审核 / parity 要求任一需要 `AT TIME ZONE` 语法面交付（含前端解析 + 方言投影），另立 WI/计划承载。
2. **CAST / UUID / collate 拒绝**（显式类型转换、UUID 字面量与排序规则子句的显式拒绝面）：上游在 EQL 层对 `CAST`/UUID 字面量/`COLLATE` 有明确拒绝（或受限支持）语义。当前零实现（解析层无对应门禁）、零延期登记。
   重开条件：parity 语料或兼容测试出现 CAST/UUID/collate 输入需精确错误投影或受支持语义时，另立 WI 承载。
3. **方言死标志**（dead-flag 语法投影）：上游方言 XML 的死标志相关 EQL 投影。当前 MoonBit 方言面无对应死标志消费、零延期登记。
   **WI13 OA-4 勘误收窄**：本子项原表述「方言能力位与死标志」中能力位半件已随 nop-eql `semantic.mbt` L43-74 `Capability` 三方言位（`supports_fetch`/`rownum_paging`/`supports_nulls_order` + `values_form`，离线注入零 DB 探测）交付——能力位半件移出本登记（交付锚语义见 `modules/nop-eql/src/semantic.mbt`）；仅方言死标志单件保留登记。roadmap WI6 行与 Deep Audit Record erratum 行同源收窄。
   重开条件：方言矩阵扩展（新 backend 方言落地）或 parity 要求死标志驱动的 SQL 投影差异时，另立 WI 承载。

### (b) 环形延期 ×4（原 WI6→WI7→WI6 环已随 WI6 行勘误锚注销）

4. **`ROLLUP`/`CUBE`/`GROUPING` 族**（分组集合聚合语法）：上游 EQL 支持 `ROLLUP`/`CUBE`/`GROUPING` 分组扩展投影。原延期「→orm WI7」被 WI7 Deferred「EQL 语法 → WI6」弹回，环已注销。
   重开条件：聚合分组扩展进入 parity 验收面或 active cases 出现对应语法时，另立 WI 承载（含方言支持矩阵核对）。
5. **`upsert` / `returning`**（写路径 upsert 与 DML returning 子句）：上游 DML 面 upsert/returning 语义。原延期「→orm WI7」环形无落点，已注销。
   重开条件：写路径 parity 面覆盖 upsert/returning（含方言差异：pg RETURNING / MySQL ON DUPLICATE）时，另立 WI 承载。
6. **DML 别名归一化**（UPDATE/DELETE 语句实体别名归一投影）：上游 DML 别名归一规则。原延期「→orm WI7」环形无落点，已注销。
   重开条件：updateByQuery/deleteByQuery parity 语料出现别名归一差异断言时，另立 WI 承载。
7. **`FOR UPDATE NOWAIT` / `SKIP LOCKED` 变体**（锁定子句变体投影）：上游 SELECT 锁定子句 NOWAIT/SKIP LOCKED 方言变体。原延期「→orm WI7」环形无落点，已注销。
   重开条件：真实 DB 宿主锁定语义进入验收（nop-db-schema-compat 面）或 parity 出现锁定变体 case 时，另立 WI 承载。

### (c) 可搜索加密改写（WI8 零提及，carrier 注销）

8. **可检索加密改写**（searchable-encryption AST 改写）：上游 ORM 扩展面的可搜索加密查询改写管线（加密列查询条件 → 可检索形式改写）。原延期「→WI8」，WI8 计划全文零提及，carrier 注销。
   重开条件：加密实体查询语义进入 ORM 扩展 parity 验收面时，另立 WI 承载（含密钥宿主边界登记）。
