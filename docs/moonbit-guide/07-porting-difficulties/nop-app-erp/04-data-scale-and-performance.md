# ERP 数据规模与性能：分页双语义映射 + 参数化批量 SqlDesc + 聚合下推边界 + 结构性验收

> 源项目：nop-app-erp · 影响面：查询分页/过滤/排序语义 / 批量写入 / 批次追溯全量聚合 / FIFO 层扫描 / 性能验收 · 证据：`/Users/abc/app/nop-app-erp`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M4-WI21 · 对应盘点：[00-inventory.md](00-inventory.md) D4（严重度=中）· 可复用方案：[../nop-platform/05-persistence-boundary.md](../nop-platform/05-persistence-boundary.md)（WI10 `SqlDesc`/方言表/W-1～W-4）、[../nop-platform/04-concurrency-and-transactions.md](../nop-platform/04-concurrency-and-transactions.md)（WI9 事务语义表）、[02-voucher-cost-inventory.md](02-voucher-cost-inventory.md)（WI19 `batchTrace` 裁决）、[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Value`）

## 1. 问题

ERP 语料的查询面是「`QueryBean` 过滤 + `IEntityDao` 读取」的单 API 面：主代码中 `findAllByQuery` 出现 754 处、`findPageByQuery` 仅 2 处、`setLimit` 273 处（多数为 `setLimit(1)` 存在性探测），且无任何 `setOffset` 调用（`grep -rn "setOffset" module-*/erp-*-service/src/main` 为空）——语料的分页实态是「limit 截断保护」而非「页码翻页」：作业扫描用 `SCAN_LIMIT = 200` + `q.setLimit(SCAN_LIMIT)`（`module-b2b/erp-b2b-service/src/main/java/app/erp/b2b/service/job/ErpB2bOnboardingMonitorJob.java` 第 69-70、137 行），候选查询用 `q.setLimit(limit)` + 截断告警显式化（`module-finance/erp-fin-service/src/main/java/app/erp/fin/service/classify/ErpFinApDocRuleClassifier.java` 第 129-142 行，注释明言「`findAllByQuery` 忽略 `QueryBean.limit`，`setLimit(2000)` 实为无界加载」的 P2-6 修复史）。平台侧分页语义是两族 handler（Limit/Offset 与 Offset/Fetch，`IDialect.getPaginationHandler`，见 [../nop-platform/05-persistence-boundary.md](../nop-platform/05-persistence-boundary.md) INV-S6），MoonBit 侧必须把「页码/页大小」与「offset/limit」双语义都映射进 `SqlDesc`，且深分页 offset 线性放大无界。

批量面：语料没有平台 `JdbcBatcher` 式批量 API 的业务消费方——批量写入实态是「逐条循环 + 单一外层事务」：期末结账逐行 `deleteEntity` + `findAllByQuery` 全量拉取（`module-finance/erp-fin-service/src/main/java/app/erp/fin/service/processor/ErpFinAccountingPeriodProcessor.java` 第 339-341 行）、折旧冲销逐条 `reverseDepreciation`（同文件第 257-258 行）、`updateBalanceWithRetry` 乐观锁循环重放（`module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/stock/StockMoveBookkeeper.java` 第 265-283 行）。MoonBit 侧无 JDBC `addBatch`/`executeBatch`，批量必须显式建模为「参数化多值 `SqlDesc` + 批大小切片」，且切片边界（空/单行/整除/非整除/非法批大小）可测。

聚合面：`TraceChainQuery.batchTrace`（`module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/trace/TraceChainQuery.java` 第 169-188 行）按 `batchNo` 跨移动单行与不可变流水全量聚合（`findLinesByBatch` 第 229-234 行、`findLedgersByBatch` 第 236-241 行，`findAllByQuery` 无分页截断），而两个实体的索引声明里**都没有 `batchNo` 索引**（`module-inventory/erp-inv-dao/src/main/resources/_vfs/erp/inv/orm/_app.orm.xml`：`ErpInvStockMoveLine` 实体起于第 275 行、索引第 329 行起；`ErpInvStockLedger` 实体起于第 397 行、索引第 470 行起，均为 moveId/materialId/warehouseId 等）——`eq(batchNo)` 过滤随流水表线性增长退化为全表扫描。FIFO 层扫描按 `orgId+materialId+warehouseId+batchNo+acctSchemaId` 过滤成本层（`module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/FifoCostingStrategy.java` 第 97、180-193 行），层表有单列索引（warehouseId/acctSchemaId 等，同 orm 文件第 891 行实体起）但无组合索引，层量随业务线性增长。

MoonBit 侧无数据库能力（WI10 已裁决真实驱动在 host）、无线程池与运行期 ORM 会话、无 `BigDecimal`；性能等价因此不能靠「照搬」，只能靠：查询语义收窄为 kernel 查询描述 + host 下推、批量显式建模、聚合拆 kernel 纯函数 + host 预取，以及**无真实负载下的结构性验收**（查询描述正确性 + 聚合复杂度断言）。本难点回答四个子问题：(a) 分页/过滤/排序语义如何映射；(b) 批量写入/更新点如何建模；(c) `batchTrace` 聚合边界如何落地 WI19 裁决；(d) 容量假设、索引依赖与可测验收。

## 2. 约束与不变量

1. **INV-D1 分页双语义等价**：页码语义（`page_no` 从 1 起）与 offset 语义必须映射到同一 `(offset, limit)` 归一函数，同窗口两语义产出同一绑定值组；非法输入（`page_no < 1`、`page_size < 1`、`offset < 0`、`limit < 1`）显式报错不静默钳制。
2. **INV-D2 方言确定性**：同一逻辑查询在某方言生成的分页尾由方言表唯一决定（两族：`LIMIT ? OFFSET ?` 与 `OFFSET ? ROWS FETCH NEXT ? ROWS ONLY`，绑定值次序随方言尾变化，对齐 WI10 INV-S6）。
3. **INV-D3 参数化不可退化**：批量多值 INSERT 的值全部走 `?` 占位符 + `Array[Value]` 绑定，值文本永不拼接进 SQL 文本（WI10 INV-S3 复用）。
4. **INV-D4 批量切片确定性**：给定行集与批大小，切片序列唯一确定（`ceil(n/batch_size)` 条描述，末片可短）；`batch_size < 1` 与行宽不匹配显式报错，不静默退化逐条。
5. **INV-D5 聚合复杂度有上界**：kernel 侧 `batch_trace` 对预取行集是单遍扫描，访问计数器上界 `visited == lines.length + ledgers.length`（O(n)，无嵌套扫描）；全量拉取/过滤归 host（WI19 裁决），kernel 不做二次查询（Java 侧 `batchTrace` 对每个 moveId 逐个 `findActiveMove` 的 N 次往返不进入 kernel 面）。
6. **INV-D6 事务边界不变**：批量切片的多条 `SqlDesc` 在同一 WI9 `with_tx` 作用域内执行，失败整体回滚（期末结账「清旧试算表 + 写新」同事务语义，[../nop-platform/04-concurrency-and-transactions.md](../nop-platform/04-concurrency-and-transactions.md) 语义表）。
7. **INV-D7 乐观锁重试边界显式化**：`tryUpdateWithVersionCheck` 的冲突 reload-重放循环（`StockMoveBookkeeper.java` 第 265-283 行）保持 WI19 INV-V7 语义——重试在事务作用域内显式建模，批处理不掩盖单条冲突。
8. **INV-D8 容量假设显式声明**：每类查询模式的容量假设（文档量/行量）写入 §4 表格，索引依赖逐条声明；无真实负载，性能验收只能是结构性断言（INV-D5 的计数器断言 + 查询描述逐字断言），不声称吞吐等价。

## 3. 候选方案（含否决理由）

### (a) 分页语义

- **候选 A：仅 offset 语义**（Java `QueryBean.limit` 的直译，页码语义丢弃）。优点：面最小。缺点（否决理由）：丢掉平台方言两族 handler 的页码语义（`IDialect.getPaginationHandler` 消费方语义），WI27 EQL 生成页码查询时无归一处；页码→offset 是纯函数，丢弃是无谓的信息损失。**否决：INV-D1 不可满足。** [S]（WI10 方言面）
- **候选 B：仅页码语义 + 约定页大小**。优点：对 UI 分页友好。缺点（否决理由）：语料实态是 limit 截断保护（`SCAN_LIMIT = 200`、`setLimit(1)` 存在性探测共 273 处），页码语义覆盖不了「前 N 条截断」主用法；且 offset 语义是方言 handler 的原始输出层。**否决：与语料主用法冲突。** [V]（语料 grep 实测）
- **候选 C：双语义归一函数 + 方言尾映射（推荐）**：`PageSpec::ByPage/ByOffset` → `to_offset_limit` 归一 → 方言表产出两族分页尾的参数化 `SqlDesc`；深分页（页码 × 页大小 → offset 线性放大）由容量假设显式声明（§4）而非语言层钳制。keyset（游标）分页作为 host 侧下推选项保留（W-2 方言表扩展位），不进入本 WI kernel 面。优点：双语义各一测试、方言逐格可差分、与 WI10/W-2 无缝衔接。缺点：深分页 offset 大仍是数据库层成本，靠容量假设与「大偏移走 keyset」的 host 侧建议覆盖。[V]（§5 实测 9/9 × 4 后端）
- **否决记录（keyset 为主轴）**：keyset 需要稳定排序键 + 每查询游标列建模，语料排序键散布（`addOrderField` 122 处、无统一排序键约定），且 `doFindPage` 页码语义已在平台 handler 固化；作为本 WI 主轴会把 WI27 EQL 原型的分页语义提前固化。**否决：归入 WI27 EQL 原型的方言表扩展（W-2），不阻塞本 WI。** [S]

### (b) 批量写入

- **候选 A：逐条循环直译**（Java 实态：`for` 循环 + 单事务逐条 `deleteEntity`/`reverseDepreciation`）。优点：语义与语料逐条一致、冲突处理逐条可裁决。缺点（否决理由）：n 条 = n 次 host 往返，批量面无改进，仅是「照搬不优化」；作为批量 API 等价物不成立。**否决：批量面无收益；保留为 INV-D7 单条乐观锁冲突重试的内核语义。** [V]（语料调用点实测）
- **候选 B：每行一条 SqlDesc + driver 循环 execute**。优点：切片简单、复用 WI10 `Session::flush` 逐条形态。缺点（否决理由）：往返次数同候选 A，只是把循环从业务层挪到 driver 层；多值 INSERT 的网络/解析摊销收益丢失。**否决：性能面等价于直译；作为批大小=1 的退化形态被候选 C 吸收。** [S]
- **候选 C：参数化多值批量 SqlDesc + 批大小切片（推荐）**：`batch_insert_descs(table, cols, rows, batch_size)` 把行集切为 `ceil(n/batch_size)` 条多值参数化 `SqlDesc`（默认批大小 500，对齐平台 `isSupportBatchUpdate` 能力开关的消费语义，WI10 §8 证据 7）；批大小可按方言能力开关注入；事务内执行接 WI9 语义表（INV-D6）。优点：往返次数 O(⌈n/500⌉)、参数化不变量保持、切片边界四类（空/单行/整除/非整除）+ 两类非法输入全可测。缺点：多值 INSERT 的方言上限（`max_allowed_packet` 类）属 host 侧约束，kernel 以批大小参数显式化而非内置探测。[V]（§5 实测）

### (c) 聚合与追溯

- **候选 A：kernel 全量拉取直译**（`batchTrace` 逐字翻译）。优点：语义最贴近。缺点（否决理由）：流水表线性增长后全量物化在 wasm 线性内存不可行（盘点 D4 定级 + WI10 §4 已裁决）；`findLinesByBatch`/`findLedgersByBatch` 的 `QueryBean` 过滤必须下推。**否决：性能边界不可接受。** [S]（WI10 §4 + 盘点 D4）
- **候选 B：聚合全部下推 host（kernel 零聚合）**。优点：kernel 最薄。缺点（否决理由）：`moveId` 并集去重是纯集合逻辑，全下推把可四后端差分验证的 kernel 逻辑让渡给不可测的 host 层，丢失 WI19 已裁决的「kernel 纯聚合可测面」。**否决：违背 WI19 裁决方向。** [S]（WI19 §3-D4 候选 B）
- **候选 C：分段混合（每 moveId 一段下推）**：把 Java 侧 `batchTrace` 对每个 moveId 逐个 `findActiveMove`（第 176-183 行 N+1 往返）细化为按段下推。优点：内存峰值最低。缺点（否决理由）：段间依赖（先聚合 moveId 才能查移动单）仍保留 N 次往返形态，只是粒度变粗；把调度复杂度引入 kernel。**否决：N+1 形态未消除；移动单集合获取归 host 单次 `IN (moveIds)` 下推（§4 查询模式表），kernel 不做段调度。** [S]（Java 源码调用结构）
- **候选 D：kernel 纯函数聚合 + host 下推预取（推荐，承袭 WI19 裁决细化）**：host 负责 `eq(batchNo)` 两查询（下推为两条参数化查询描述）+ `IN (moveIds)` 移动单集合查询 + 过滤 `delVersion = 0`；kernel 只见两个预取行集 + 预取移动单集合，`batch_trace(lines, ledgers, stats)` 单遍 O(n) 并集去重（访问计数器为复杂度断言载体），移动单排序/装配在 kernel 对预取集合进行。落地细化点（相对 WI19 §4-(d) 结论）：输入契约显式为 `Array[TraceRow]`（`batch_no` + `move_id?` 最小投影）+ `AggStats` 计数器；性能边界 = 单批次相关移动单数，超出即 host 流式/分段预取，kernel 合同不变。优点：聚合逻辑可四后端差分；复杂度可机械断言。缺点：host 预取质量（索引可用性，见 §4 索引依赖）决定实际下界，kernel 断言不覆盖 host 扫描成本。[V]（§5 实测 9/9 × 4 后端）

### (d) 性能预算与验收形态

- **候选 A：真实负载压测**。优点：唯一端到端证据。缺点（否决理由）：无运行环境（Non-Goals 明确排除）；ERP 语料不可执行。**否决：客观不可行。** [S]（plan Non-Goals）
- **候选 B：微基准计时（moon bench）**。优点：可给出 kernel 侧相对数。缺点（否决理由）：无真实负载下计时数无外推效力，且跨后端（wasm/js/native）计时不可比；易被误读为性能等价证据。**否决：结构性验收不接受计时数；记录为 §7 观察项。** [U]
- **候选 C：结构性断言验收（推荐）**：查询描述正确性（双语义/方言两族逐字断言）+ 聚合复杂度断言（计数器上界）+ 批量切片边界测试 + 容量假设表与索引依赖声明（§4）。每条验收标准对应一个可运行测试名（§6）。优点：全可机械判定、可 CI 复跑。缺点：不覆盖 host 下推执行成本，需 §7 如实登记。[V]（§5 实测）

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐：候选 C-(a) 双语义分页归一 + 方言尾映射 × 候选 C-(b) 参数化多值批量 SqlDesc + 批大小切片 × 候选 D-(c) kernel 纯聚合 + host 下推 × 候选 C-(d) 结构性断言验收。**

- **可行性**：全部构造为 guide 已记载形态——enum + struct（`#derive(Eq, Debug)`）、`raise` 受检错误（`suberror`）、泛型驱动 trait（WI10 `Driver`）、`Map`/`Array` 核心集合（[moonbit-guide 语言基础章]）。未引入未记载构造；scratch 实测额外确认的工具链事实见 §5（`try?` 已移除、`f!` 后缀应用已移除、`suberror` 是受检错误的合法形态）。
- **优雅**：查询面/批量面/聚合面三个 Java 概念各有一个对齐结构：`QueryBean` 分页 + `IDialect.getPaginationHandler` ↔ `PageSpec::to_offset_limit` + `paginate(dialect)`；`JdbcBatcher` 能力开关 ↔ `batch_insert_descs(batch_size)` 参数；`batchTrace` 三层耦合（过滤+聚合+逐单回查）↔ host 下推（查询描述）+ kernel 纯聚合（`batch_trace`）+ host 集合预取。分页归一与切片都是纯函数，四后端差分零成本。
- **效率**：kernel 侧新增开销仅为切片的数组拷贝与聚合的单遍哈希去重（O(n)）；往返次数从 O(n) 降到 O(⌈n/500⌉)（批量）与 O(3)（追溯：两批次查询 + 一次 `IN` 集合查询，替代原 N+1）；真实执行成本由 host 驱动与索引决定，kernel 无额外间接层。三个维度无冲突。

### 容量假设表（INV-D8）

| 模式 | 数据面 | 容量假设（单租户/账套） | 增长性 | 索引依赖声明 |
| --- | --- | --- | --- | --- |
| 作业扫描截断查询（`SCAN_LIMIT`） | 各类待办/监控单 | 单次扫描 ≤ 200 行 | 有界（截断保护） | 状态/时间组合索引由各实体既有索引覆盖；limit 截断不依赖全量 |
| 页码/offset 翻页查询 | 业务单据主表 | 单据 ≤ 10⁵–10⁶ 行 | 线性 | 排序列需索引；深分页 offset > 10⁴ 时建议 host 侧改 keyset（W-2 扩展位） |
| 批量写入（多值 INSERT） | 移动单行/流水/试算表 | 单事务批量 ≤ 10³–10⁴ 行 | 线性 | 写入为主，索引数量直接影响写放大（流水表 9 个单列索引是主要写放大源） |
| `batchTrace` 批次聚合 | 移动单行 + 不可变流水 | 单批次相关行 ≤ 10³；流水总量 ≤ 10⁷ | 流水**无界线性** | **`batchNo` 无索引（两实体均未声明）→ host 下推过滤当前必然全表扫描；必须补 `IDX_*_BATCH_NO` 或以 `(orgId, batchNo)` 组合索引下推** |
| FIFO 层扫描 | 成本层表 | 单物料×仓库层深 ≤ 10³ | 线性 | 单列索引（warehouseId/acctSchemaId）已有；组合过滤键（orgId+materialId+warehouseId+batchNo+acctSchemaId）无组合索引，层深大时依赖过滤选择性 |
| 余额乐观锁更新 | 库存余额表 | 单物料×仓库×批次 1 行 | 有界（自然键 UK：`UK_INV_STOCK_BALANCE_NATURAL` 含 `batchNo`，orm 第 696 行） | UK 即索引；冲突率随并发度，重试上限显式（WI19 INV-V7） |

### 查询模式 → SqlDesc 形态映射

| 查询模式（语料调用点） | Java 形态 | MoonBit SqlDesc 形态 |
| --- | --- | --- |
| 页码翻页（平台 handler 语义） | `findPageByQuery` + `PaginationHandler` | `paginate(sql, ByPage(no, size), dialect)` → 两族分页尾参数化描述 |
| 截断保护扫描 | `q.setLimit(SCAN_LIMIT)` + `findPageByQuery`（注意 `findAllByQuery` 忽略 limit 的坑，`ErpFinApDocRuleClassifier.java` 第 131-132 行） | `paginate(sql, ByOffset(0, limit), dialect)`（`ByPage(1, limit)` 同窗等价） |
| 排序 + 过滤 | `addFilter` + `addOrderField(id asc)`（确定性排序，`ErpFinApDocRuleClassifier.java` 第 128 行注释） | `SqlDesc { sql: "... WHERE ? ORDER BY id ASC LIMIT ? OFFSET ?", values }`——排序键进描述文本，过滤值进绑定 |
| 存在性探测 | `q.setLimit(1)`（273 处主用） | `paginate(sql, ByOffset(0, 1), dialect)`，host 判空 |
| 批量 INSERT | `for` 循环逐条 save（`ErpFinAccountingPeriodProcessor.java` 第 339-341 行形态） | `batch_insert_descs(table, cols, rows, 500)` → ⌈n/500⌉ 条多值描述，`with_tx` 内执行 |
| 批量更新/删除 | 逐条 `deleteEntity`/`reverseDepreciation` | 同批大小切片（UPDATE/DELETE 按主键 IN 分片）；乐观锁单条冲突走 WI19 INV-V7 重放（INV-D7） |
| 批次聚合 | `batchTrace`：两条全量 `eq(batchNo)` + N 次 `findActiveMove` | host：两条 `WHERE batch_no = ?` 下推 + 一条 `WHERE id IN (?)` 集合下推；kernel：`batch_trace(lines, ledgers, stats)` O(n) 去重 + 对预取集合装配 |

**验收形态结论（(d)）**：无真实负载下，性能验收 = 查询描述逐字正确（分页双语义 × 方言两族）+ 批量切片边界可测 + 聚合复杂度计数器断言 + 容量/索引假设显式声明（上表）。host 侧下推执行成本与真实吞吐是显式未决项（§7），不由本 WI 声称。

## 5. MoonBit 代码（[V] 可编译样例）

**原型归置说明**：本 WI 的 §5 scratch 是最小可运行验证，不是生产原型。查询面验收（EQL 子集 → 分页 `SqlDesc`）天然依赖 WI27 EQL 原型落地，原型归置见 §6 双分支裁决。

**验证命令与输出摘要**（2026-12-23 实跑）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/data_scale
moon check --deny-warn        # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test --target all        # → Total tests: 9, passed: 9, failed: 0. [wasm] [wasm-gc] [js] [native]（四后端全绿，无 unsupported）
```

四后端（wasm/wasm-gc/js/native）全部 9/9 通过——本样例为纯同步 kernel 逻辑，无 WI9 的 wasm-gc async unsupported 差异。[V]

根目录复验（worktree 根，scratch 后）：`moon check --deny-warn` → Finished（0 error 0 warning）；`moon test --target all` → wasm 32/32、wasm-gc 31/32（unsupported 1）、js 34/34、native 31/33（unsupported 2）——unsupported 为 WI9/WI10 既有基线（wasm-gc async、native 2 项），非本 WI 引入；scratch 独立包不并入根 workspace（`_tmp/` gitignore）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；9 个内联测试见 `examples/prototypes/porting_verify/data_scale/data-scale.mbt`）：

```moonbit
// 绑定值：WI8 Value 最小投影
#derive(Eq, Debug)
pub(all) enum Value { VNull; VInt(Int64); VStr(String) }

// 参数化 SQL 描述（WI10 契约，INV-D3）
#derive(Eq, Debug)
pub struct SqlDesc { sql : String, values : Array[Value] }

// 受检错误：suberror 是本工具链的合法错误形态（普通 enum raise 不通过）
pub suberror ScaleError {
  InvalidPageSpec(msg~ : String)
  InvalidBatch(msg~ : String)
}

// (a) 分页双语义 + 方言两族
#derive(Eq, Debug)
pub(all) enum Dialect { LimitOffset; OffsetFetch }
#derive(Eq, Debug)
pub(all) enum PageSpec {
  ByPage(Int, Int)   // (page_no 从 1 起, page_size)
  ByOffset(Int, Int) // (offset, limit)
}

// 双语义归一（INV-D1：非法输入显式报错）
pub fn PageSpec::to_offset_limit(self : PageSpec) -> (Int, Int) raise ScaleError { /* 见 scratch */ }

// 方言分页映射（INV-D2：绑定值次序随方言尾变化）
pub fn paginate(base_sql : String, spec : PageSpec, dialect : Dialect) -> SqlDesc raise ScaleError {
  // LimitOffset → "... LIMIT ? OFFSET ?"  values=[VInt(limit), VInt(offset)]
  // OffsetFetch → "... OFFSET ? ROWS FETCH NEXT ? ROWS ONLY"  values=[VInt(offset), VInt(limit)]
  ...
}

// (b) 批量写入（INV-D3/D4）：行集 → ⌈n/batch_size⌉ 条多值参数化描述
pub fn default_batch_size() -> Int { 500 }
pub fn batch_insert_descs(
  table : String, cols : Array[String],
  rows : Array[Array[Value]], batch_size : Int,
) -> Array[SqlDesc] raise ScaleError { /* batch_size<1 或行宽不匹配显式报错；切片序唯一 */ }

// (c) kernel 纯聚合（INV-D5，WI19 裁决落地）
#derive(Eq, Debug)
pub(all) struct TraceRow { batch_no : String, move_id : String? }
#derive(Eq, Debug)
pub(all) struct AggStats { mut visited : Int }
pub fn batch_trace(lines : Array[TraceRow], ledgers : Array[TraceRow], stats : AggStats) -> Array[String] {
  // 单遍扫描两行集，moveId 并集去重；visited 上界 == 两行集总行数（复杂度断言载体）
  ...
}
```

内联测试覆盖（9 个）：双分页语义归一同窗（`ByPage(1,50)/(3,50)` vs `ByOffset(100,50)` 等价）；方言两族 SQL 文本与绑定值逐字断言；深分页 offset 线性放大（第 10001 页 → offset 500000）；非法分页输入显式报错（page_no=0 / offset=-1 / limit=0）；批量空行集产出空序列；批大小=1 逐行一条；非整除切片 7÷4 → 4+3 与默认批大小整除 1000÷500 → 2；非法批大小/行宽不匹配报错 + 「值不进 SQL 文本」断言（INV-D3）；聚合 moveId 并集去重 + null 跳过；聚合复杂度计数器断言（n=10000 双行集，`visited == 20000` 单遍上界）。

scratch 实测获得的工具链事实（2026-12-23，moonc v1.0.0-rc2+ca74ebe6d）：`f!` 后缀应用已被移除（`inspect!`/`assert!` 编译失败，改 `inspect`/`assert_eq`）；`try?` 已移除（改 `try Ok(expr) catch { e => Err(e) }`）；受检 `raise` 要求 `suberror`（普通 `enum` + `raise` 报「not an error type」）；`StringBuilder::new()`/`Map::new()` 已废弃（改 `StringBuilder()`/`Map([])`）；`Map` 写入方法名为 `set`；`Bool` 无 `not()` 方法；`Result::unwrap` 对 raising 函数调用无效（错误直接传播）。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/data_scale` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/data_scale` → 四后端各 10/10，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

测试向量来源：Java 侧语义以 `TraceChainQuery.batchTrace`（第 169-188 行）、`ErpFinApDocRuleClassifier` 的 limit/排序/截断告警（第 128-142 行）、`ErpFinAccountingPeriodProcessor` 逐条循环（第 339-341 行）与 `StockMoveBookkeeper` 乐观锁循环（第 265-283 行）为黄金参照；MoonBit 侧全部 `moon test` 内联测试；方言两族参照 WI10 §8 证据 5（`LimitOffsetPaginationHandler`/`OffsetFetchPaginationHandler`）。

验收标准（逐条可机械判定）：

- **A-1** 分页双语义各有测试且同窗等价——scratch 测试 `dual pagination: ByPage 与 ByOffset 归一同窗`。[V]
- **A-2** 方言两族（Limit/Offset 与 Offset/Fetch）SQL 文本 + 绑定值次序逐字断言——scratch `pagination: 方言两族映射`。[V]
- **A-3** 非法分页输入显式报错不静默钳制——scratch `pagination: 非法输入显式报错`。[V]
- **A-4** 批量切片边界（空/1/N 整除/非整除）各有测试——scratch `batch slicing: 空行集…`、`batch_size=1 逐行一条`、`N 整除与非整除`（7÷4 → 4+3）。[V]
- **A-5** 非法批大小与行宽不匹配显式报错；参数化不变量（值不进 SQL 文本）有断言——scratch `batch slicing: 非法批大小…`。[V]
- **A-6** 聚合复杂度断言存在且为计数器上界（O(n) 单遍）——scratch `aggregation complexity: O(n) 上界以计数器断言`（`visited == 20000`）。[V]
- **A-7** 聚合语义（moveId 并集去重 + null 跳过）有测试——scratch `aggregation: moveId 并集去重`。[V]
- **A-8** 全部验证命令 exit 0：scratch 与根目录各跑 `moon check --deny-warn` + `moon test --target all`（记录见 §5）；`node tools/check-doc-references.mjs` 等三机械门通过。[V]

### 原型归置裁决（双分支写死，无 as-needed 残留）

- **分支一（默认，已随本 WI 验收提交 coordinator 裁决）**：roadmap 增补一条 ERP 性能原型 WI（建议 `examples/prototypes/erp_data_scale/`，M6 批次），内容 = 本 §5 scratch 的生产化——分页方言差分向量组（每方言 × 两族）+ 批量写入 `with_tx` 集成（接 WI10 mock driver 执行序列断言）+ `batchTrace` host 下推 mock 差分（Java 输出 vs kernel 输出）。**在 coordinator 明确裁决前不创建任何原型目录；若 coordinator 接受分支一，原型 WI 立项时以本节为输入。**
- **分支二（仅在 coordinator 明确否决分支一时激活）**：不增补原型 WI，原型论证推迟至 WI27 EQL 原型合流——查询面验收（分页双语义 → EQL → 方言 `SqlDesc`）天然依赖 EQL 子集落地（W-1～W-4 已预置衔接），届时在 `eql_subset` 原型的 SQL emit 测试组中补分页差分向量；批量与聚合部分已由本 §5 scratch [V] 覆盖，不二次立项。
- 本 WI 交付以 §5 scratch [V] 满足分级标准「P0/P1 难点有原型或说明理由」；无论哪一分支胜出，均不产生「按需再议」残留。

## 7. 风险与未决点

1. **R-1 `batchNo` 无索引**：`ErpInvStockMoveLine`/`ErpInvStockLedger` 均未声明 `batchNo` 索引（orm 第 275/397 行实体起，索引列表无 BATCH_NO），`batchTrace` 下推过滤当前必然全表扫描，且流水表无界线性增长。影响：host 下推下界随总量劣化。观察方式：原型 WI 或 WI27 合流时在容量假设表复核索引 DDL；host 适配层接入真实库时用 `EXPLAIN` 复核。
2. **R-2 深分页 offset 成本**：`ByPage` 大页码 offset 线性放大（§5 实测第 10001 页 → 500000）。影响：数据库层扫描成本不可由 kernel 断言覆盖。观察方式：keyset 分页归 W-2 方言表扩展位，WI27 EQL 原型裁决。
3. **R-3 多值 INSERT 方言上限**：`max_allowed_packet` 类宿主约束未建模。影响：批大小 500 在真实驱动上可能超限。观察方式：host 适配层按方言能力开关注入批大小（kernel 以参数显式化，已留口）。
4. **R-4 计时类性能证据缺失**：微基准被候选 B-(d) 否决，结构性验收不覆盖 host 执行成本与真实吞吐。影响：性能等价只能声明到「kernel 逻辑复杂度有界」层。观察方式：真实运行环境就绪后补压测（Deferred But Adjudicated 层，不阻塞本 WI）。
5. **R-5 上游 MoonBit 工具链语义变动**：本 scratch 实测确认 `f!` 后缀应用与 `try?` 已移除（§5 工具链事实），相对既有 sibling scratch（persistence 等）的语法基线发生变动。影响：后续 WI 复制旧 scratch 模板会编译失败。观察方式：新 scratch 一律以本 §5 工具链事实清单为基线；guide 语言章若未记载 `f!` 移除，属 guide 待补项。
6. **R-6 缓存语义未移植**：语料 46 个文件含 cache 引用、7 个服务主代码用进程内 `ConcurrentHashMap` 缓存（如 `ErpFinGlMappingResolver.java` 第 61 行：eager load + TTL + mutation 全量失效），MoonBit 单任务作用域下缓存退化为普通 `Map`（WI10 已声明），但「mutation 主动失效」的横切语义无 kernel 承载物。影响：不阻塞 (a)–(d) 结论，但 host 适配层需要缓存失效协议。观察方式：平台侧 WI10 session 缓存一节已覆盖 identity 级；业务级失效协议留待 host 适配层设计时登记（§8 已记录证据，不静默丢弃）。

## 8. 证据

1. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/trace/TraceChainQuery.java`（242 行）——`batchTrace` 第 169-188 行（全量聚合、逐 moveId `findActiveMove` N+1、无分页截断）；`findLinesByBatch` 第 229-234 行、`findLedgersByBatch` 第 236-241 行（`findAllByQuery` 全量）。
2. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/classify/ErpFinApDocRuleClassifier.java`——第 128-142 行：`addOrderField("id", false)` 确定性排序 + `q.setLimit(limit)` 截断 + **`findPageByQuery` 而非 `findAllByQuery`（第 131-132 行，P2-6：后者忽略 `QueryBean.limit`）** + 截断告警显式化。带行号的分页调用点锚。
3. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/processor/ErpFinAccountingPeriodProcessor.java`——第 339-341 行试算表逐条 `deleteEntity` 循环、第 257-258 行折旧逐条冲销、第 196 行 `executeBatchDepreciation`（批量写入/更新点盘点锚）。
4. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/stock/StockMoveBookkeeper.java`（482 行）——第 265-283 行 `tryUpdateWithVersionCheck` 乐观锁冲突 reload-重放循环（INV-D7 锚）。
5. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-dao/src/main/resources/_vfs/erp/inv/orm/_app.orm.xml`——`ErpInvStockMoveLine` 实体第 275 行起（索引第 329 行起：moveId/materialId/skuId/uoMId/currencyId/sourceLocationId…**无 batchNo**）；`ErpInvStockLedger` 实体第 397 行起（索引第 470 行起 9 个单列索引，**无 batchNo**）；`ErpInvCostLayer` 实体第 891 行起（单列索引、无组合索引）；`UK_INV_STOCK_BALANCE_NATURAL` 第 696 行（含 `batchNo`）。
6. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/FifoCostingStrategy.java`——第 97 行层扫描调用、第 180-193 行 `findFifoLayers` 过滤键（orgId/materialId/warehouseId/costMethod/remainingQuantity/batchNo/acctSchemaId）。
7. `/Users/abc/app/nop-app-erp/module-b2b/erp-b2b-service/src/main/java/app/erp/b2b/service/job/ErpB2bOnboardingMonitorJob.java`——第 69-70、137 行 `SCAN_LIMIT = 200` + `q.setLimit(SCAN_LIMIT)`（截断保护主用法的锚）。
8. `/Users/abc/app/nop-app-erp/module-projects/erp-prj-service/src/main/java/app/erp/prj/service/cost/ProjectCostAggregator.java`——第 127-135 行：`findList(q, null, ctx)` 等价 `findAllByQuery` 与 `findPage`/`doFindPageByQueryDirectly` 短路语义（selection 缺 total/items 字段返回空 PageBean）的修正注记（分页语义坑的证据）。
9. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/posting/ErpFinGlMappingResolver.java`——第 32-64 行进程内 `ConcurrentHashMap` 缓存（eager load + 配置开关 + TTL + mutation 全量失效，R-6 锚；语料同类模式 7 处主代码 / 46 文件含 cache 引用）。
10. 语料 grep 计数（2026-12-23 实测）：主代码 `findAllByQuery` 754 处、`findPageByQuery` 2 处、`setLimit` 273 处、`setOffset` 0 处、`addOrderField` 类 122 处；**`CompletableFuture` 在语料全量 `grep -rln` 为 0 命中**（任务输入所称「部分 CompletableFuture 用法」未复现，如实登记为未证实；异步批量面在语料中不存在，不进入候选方案）。[V]
11. 原型：`/Volumes/data2/app/worktrees/nop-moonbit-porting-difficulties/examples/prototypes/porting_verify/data_scale/`（`data-scale.mbt`，9 内联测试，四后端 9/9 实测通过，命令与输出见 §5）。[V]
12. 平台契约复用：`/Volumes/data2/app/worktrees/nop-moonbit-porting-difficulties/docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`（`SqlDesc` §5、方言表与分页两族 §2-INV-S6、W-1～W-4 §7）、[04-concurrency-and-transactions.md](../nop-platform/04-concurrency-and-transactions.md)（`with_tx` 语义表）、[02-voucher-cost-inventory.md](02-voucher-cost-inventory.md)（WI19 §4-(d) 裁决与 §3-D4 候选 B）。
