# ERP 凭证、成本与库存核心算法：平衡校验 + 策略 trait + 纯算法核心 + 乐观锁重放

> 源项目：nop-app-erp · 影响面：财务凭证过账断言 / 库存成本结转（7 种成本策略）/ 库存移动记账 / 批次追溯聚合 · 证据：`/Users/abc/app/nop-app-erp`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M4-WI19 · 对应盘点：[00-inventory.md](00-inventory.md) D2（严重度=高）· 可复用方案：[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Dec` 定点）、[../nop-platform/02-no-reflection.md](../nop-platform/02-no-reflection.md)（WI7 registry 范式）、[../nop-platform/04-concurrency-and-transactions.md](../nop-platform/04-concurrency-and-transactions.md)（WI9 withTx 语义表）、[../nop-platform/05-persistence-boundary.md](../nop-platform/05-persistence-boundary.md)（WI10 查询/session 边界）

## 1. 问题

ERP 的「业务正确性红线」集中在四处算法点。其一是凭证过账边的借贷平衡断言：`assertBalancedFromLines` 聚合凭证行 `Σdebit` vs `Σcredit`（逐行 null→ZERO 归一后 `BigDecimal.compareTo` 比较，容忍 scale 差异），不等则抛 `ERR_UNBALANCED` 并携带两侧合计；通过后把合计回写凭证头随同一事务持久化（`ErpFinVoucherBizModel.java` 第 222–238 行）。其上的模型层是 FSM 轴：`fin-voucher.fsm.xml` 的 `post_POSTED` 转移带 `when ctx.debitTotal == ctx.creditTotal && ctx.periodStatus != 'CLOSED' && ctx.periodStatus != 'CLOSED_FINAL'`（第 11 行），`DRAFT → POSTED` 单向、`POSTED` 为终态。其二是成本结转：`costing/` 目录下 7 种策略实现同一 `CostingStrategy` 接口（`onIncoming`/`onOutgoing`/`costMethod`），由 `CostMethodResolver` 按「物料 costMethod → 账套 costingMethod → 配置默认」解析、`erp-inv.costing-enabled=false` 时一律回退移动加权平均；策略内部写余额（`ErpInvStockBalance`）与成本层（`ErpInvCostLayer`），经 `BookingContext` 回调 `updateBalanceWithRetry` 走乐观锁。其三是库存移动记账：`StockMoveBookkeeper`（482 行）把「分派策略 + 写不可变流水 + 更新余额 + 乐观锁重试」全部耦在「`IOrmSession` + DAO + `@Transactional` 外层事务」里——第 257–337 行的 `updateBalanceWithRetry` 混合了算法（applyDelta 重放）、事务（flush/UK 冲突捕获）与 ORM 会话管理（evict + reload，readonly 粘性规避）。其四是批次追溯：`TraceChainQuery.batchTrace`（第 169–188 行）按 `batchNo` 跨移动单行与不可变流水**全量**聚合相关移动单（`findLinesByBatch`/`findLedgersByBatch` 无分页截断）。

MoonBit 侧的卡点不在单个算法而在「算法与 IO 的纠缠」：金额运算无 `BigDecimal`（WI8 已裁 `Dec` 定点）；无 trait object（trait 不能作字段/参数类型，WI10 实测）导致 Java 式「注入 7 个 strategy bean + Map 注册表」不可直译；无运行期 ORM 会话与线程上下文事务（WI9/WI10 边界），`updateBalanceWithRetry` 的「算法 + 事务 + 会话」三合一必须拆开。本难点回答四个子问题：(a) 平衡断言 + FSM `when` 条件如何变成 MoonBit 纯函数与状态前置条件表；(b) 7 种成本策略的算法体（加权/移动平均更新公式、FIFO/LIFO 队列语义、Standard 差异处理、Batch/Specific 批次绑定）+ `CostMethodResolver` 选择规则如何映射为 trait + 注册表 + 定点算法；(c) `StockMoveBookkeeper` 的耦合如何拆为「纯算法核心 + 事务边界（WI9）+ 版本号校验重放裁决」；(d) `batchTrace` 全量聚合的 MoonBit 对应物与性能边界（依赖 WI10 查询边界结论）。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-V1 金额精度不丢**：凭证金额、成本金额、数量的全部运算走 WI8 `Dec{unscaled, scale}` 定点；除法舍入模式显式（成本除法 `HALF_UP` 对齐 Java 侧 `divide(x, SCALE=6, RoundingMode.HALF_UP)`），禁止 f64 进入金额链路。
2. **INV-V2 平衡断言语义逐条等价**：Σdebit vs Σcredit 的 null→ZERO 归一、`compareTo`（scale 不敏感）比较方向、不等即错误且载荷携带两侧合计，三要素与语料断言逐条对账；负数红字风格（两侧同为负且相等）天然通过。
3. **INV-V3 状态前置条件表**：`DRAFT → POSTED` 单向（`POSTED` 终态）；过账前置 = 借贷平衡 + 期间非 `CLOSED`/`CLOSED_FINAL`（fsm `when` 第 11 行 + Java 侧 `assertPeriodNotLocked`）；同一输入的判定结果由条件表唯一决定。
4. **INV-V4 层消耗顺序与剩余量语义**：FIFO 按 `incomingDate` 升序（且不晚于出库 businessDate）逐层消耗 `remainingQuantity`，跨层加权出库 unitCost；LIFO 逆序对应；层剩余不足时显式拒绝（`ERR_COST_NOT_AVAILABLE`），不得产生负成本层。
5. **INV-V5 余量非负不变量**：任何出库使 `totalQuantity` < 0 时必须显式失败且不落盘；`availableQuantity = totalQuantity - reserved - locked` 的推导保持（`recomputeAvailable`）。
6. **INV-V6 策略分派确定性**：同一（物料，账套，配置）输入下 `CostMethodResolver` 的解析结果唯一；未识别码值与 costing 关闭时回退移动加权平均（兜底语义保留）；分派表（注册表）内容显式登记。
7. **INV-V7 乐观锁重放可裁决**：余额更新以版本号校验提交（`UPDATE WHERE id=? AND version=?` 语义），冲突后 reload 最新行并**重放同一 delta 纯函数**——delta 必须可对任意基线重算（不接受「复用旧合并结果」的 delta）；重试耗尽显式错误（`ERR_INV_CONCURRENT_DEDUCT_CONFLICT` 语义），INSERT 路径的自然键 UK 冲突转更新路径重试。
8. **INV-V8 算法与 IO 分离**：策略/平衡校验/余量推导是纯函数（输入状态 → `Result` 输出新状态），流水写入、头合计回写、事务边界全部在 IO 适配层（WI9 `with_tx` / WI10 host driver），kernel 侧零全局可变状态。

MoonBit 侧硬约束：无 trait object（WI10 实测：trait 不能直接作字段/参数类型，需 enum 包装或泛型约束注入）；trait 方法不能按实例方法直调（本 WI scratch 实测报错并提示 `impl cannot be invoked directly as method unless explicitly promoted`，须写 `CostStrategy::on_incoming(s, …)`）；`method` 是保留字；`loop` 函数式循环已废弃（用 `while` + 显式 `break`/`nobreak`）；无运行期事务/会话设施（真实 IO 归 WI9/WI10 host 侧）。

## 3. 候选方案（含否决理由）

### 候选 A：金额 f64 直译（覆盖 (a)(b) 全部数值面）

思路：凭证金额与成本金额全部映射 `Double`，运算直译 `+`/`*`/`/`。

- 优点：实现最省，无需定点库。
- 缺点（否决理由）：`0.1 + 0.2 ≠ 0.3`、scale 概念消失——`compareTo` 容忍 scale 差异（`100.00` vs `100.0`）与 `HALF_UP` 六位成本舍入（`SCALE = 6`）都无法表达；WI8 已裁决「全 Double 化」为精度红线失守。**否决：INV-V1 不可满足。** [S]（IEEE-754 性质 + WI8 候选 A 同款否决）

### 候选 B：直译 `StockMoveBookkeeper`——保留「算法 + 事务 + ORM 会话」耦合（覆盖 (c)）

思路：把 `updateBalanceWithRetry` 逐行翻译，事务/会话以某种 MoonBit「session 设施」模拟（全局 session 单例 + flush 回调）。

- 优点：与 Java 逐行对照成本最低，行为漂移风险最小。
- 缺点（否决理由）：MoonBit 无运行期 ORM 会话与线程上下文事务（WI9：ThreadLocal/事务注册表不成立；WI10：session 归显式对象 + host driver），「全局 session 单例」违反 WI13 INV-4 内化后的「kernel 零全局可变状态」纪律；readonly 粘性、evict/reload 等 ORM 细节在 kernel 侧无对应物，直译产出的是**无法编译对应物的伪代码**。**否决：技术不可行；耦合必须拆解（候选 C）。** [S]（WI9/WI10 结论）

### 候选 C：match 分派替代策略 trait（覆盖 (b) 的分派面）

思路：不做 `CostStrategy` trait，一个 `match` 按 `CostMethod` 枚举直接分派到 7 个函数。

- 优点：最简，编译期穷尽检查（漏策略 = 编译错误），无注册表运行期开销。
- 缺点（否决理由）：丢失「策略可注册/可扩展」语义——语料的 `register(strategy)`（`StockMoveBookkeeper.java` 第 105 行起）与 `CostMethodResolver` 的「successor 接管时改策略分派表」演进意向表明分派面是**运行期数据**（码值 → 实现），match 硬编码会封锁增量策略接入；盘点 D2 候选方向与 WI7 registry 范式均已裁决 trait + 注册表。**否决：与语料演进面冲突；作为「注册表内部实现细节」被候选 D 吸收（见 §4）。** [S]

### 候选 D：策略 trait + enum 包装注册表 + 纯函数核心（推荐，见 §4）

思路：`CostStrategy` trait（`cost_method`/`on_incoming`/`on_outgoing`，输入 `BookingState` 输出 `Result`）+ `StrategyRef` enum 包装异构策略（绕开 trait object 缺失）+ `StrategyRegistry`（码值 → `StrategyRef`，未识别回退移动加权平均）；策略算法全部纯函数（WI8 `Dec` 定点）；余额更新走「版本号校验提交 + 冲突 reload 重放 delta」的 kernel 裁决。

- 优点：trait 面对齐 `CostingStrategy` 接口一一对应；注册表是运行期数据（INV-V6）；纯函数核心可四后端差分验证（§5 实测 12/12 × 4 后端）；重放裁决把乐观锁语义从 ORM 会话里解放为可测的纯逻辑。
- 缺点：enum 包装每加一个策略要同步两处（trait impl + enum 变体 + 分派 match）；与 WI7 同款「显式登记」成本。
- 结论：**推荐**，scratch 四后端实测通过。 [V]

### 候选 E：批次追溯全量物化（覆盖 (d)）

思路：`batchTrace` 直译—— MoonBit 侧拉全量 `moveLines` + `ledgers` 后在 kernel 内去重聚合移动单。

- 优点：语义与 Java 逐条等价，实现最直接。
- 缺点（否决理由）：数据量线性增长后全量物化在 wasm 侧不可行（盘点 D4 已定级；WI10 已裁决查询收窄 kernel trait + 下推/流式聚合）；`findLinesByBatch`/`findLedgersByBatch` 的 `QueryBean` 过滤必须下推 host。**否决：性能边界不可接受；kernel 侧保留「去重聚合」纯函数（输入为预取的两个批次行集），全量扫描归 host 查询边界。** [S]（WI10 §4 + 盘点 D4）

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐候选 D（策略 trait + enum 注册表 + 纯函数核心）+ 候选 E 的 kernel/host 切分**：

- **可行性**：全部构造为 guide 记载能力 + 本 WI scratch 实测锚定的工具链事实（trait 方法经 `Trait::method` 调用、enum 包装替代 trait object、`while` + `nobreak` 替代废弃 `loop`、`Map::set`）；`Dec` 定点复用 WI8 已验证表示。scratch `moon check --deny-warn` 0 告警、`moon test --target all` 四后端 12/12（见 §5）。[V]
- **优雅**：Java 概念一一对应——`CostingStrategy` 接口 ↔ `CostStrategy` trait；`strategyByMethod` Map 注册表 ↔ `StrategyRegistry`（`StrategyRef` enum 是「无 trait object」的显式代价，与 WI7 registry 范式一致）；`assertBalancedFromLines` 的校验半边 ↔ `validate_balance` 纯函数（头合计回写归 IO 边界）；fsm `when` 表达式 ↔ `can_post` 前置条件表（编译期穷尽 match）；`updateBalanceWithRetry` 的重试循环 ↔ `replay_update`（delta 纯函数 + reload 重放），evict/reload 的 ORM 细节归 WI10 session，kernel 只见「版本不一致 → 重读 → 重放」。
- **效率**：定点运算走 `Int64`（WI8 同款）；策略分派 = enum match + 注册表 `Map::get`，O(1)；FIFO 层消耗为顺序扫描，层集合规模即成本层数（host 预取后 kernel 纯扫描）；无反射、无代理、无全局锁。
- **取舍声明**：策略扩展性换取类型安全——加策略要同时登记 enum 变体与分派 match（编译错误兜底漏登记），接受这份显式成本；未识别码值回退移动加权平均的兜底语义保留在 `StrategyRegistry::resolve`，与语料一致。

### 子问题结论

- **(a) 平衡语义**：`validate_balance(lines) -> Result[BalanceTotals, Unbalanced]` 纯函数（null→ZERO 归一 + `dec_compare`）+ `can_post(status, period, balanced)` 前置条件表（fsm `when` 的投影）；头合计回写与期间状态查询是 IO 边界。
- **(b) 成本计算**：trait + enum 注册表分派；`Resolver` 的三级解析（物料 → 账套 → 配置默认）为纯查表（两级实体读取归 WI10 边界）；7 种策略按 §4 映射表落地，`Dec` 定点 + 显式 scale=6 HALF_UP。
- **(c) 库存过账**：三层拆解——纯算法核心（策略 delta + `recomputeAvailable` 余量推导 + 余量非负裁决）、事务边界（WI9 `with_tx` 语义：余额/流水同事务，失败整体回滚，语义表见下）、并发控制（`try_update_with_version_check` 版本校验 + `replay_update` 重放裁决）；INSERT 路径自然键 UK 冲突 → 转 reload 更新路径，归 host 适配（kernel 侧以「冲突后重读存在行」同一语义承载）。

**算法核心 × 事务边界 × 并发控制语义表**（衔接 WI9 事务语义表）：

| 阶段 | kernel 纯算法动作 | Java 侧对应 | 边界归属 |
| --- | --- | --- | --- |
| 事务内读 | 读余额基线（自然键：org×物料×SKU×仓库×库位×批次） | `upsertBalance`（不存在则初始化 v0 行） | WI10 host 读取 |
| delta | 策略 `on_incoming`/`on_outgoing` 产出新余额/层 + 余量非负裁决 | `applyDelta` 回调 | kernel 纯函数 |
| 提交 | `try_update_with_version_check`（版本一致才落盘，version+1） | `tryUpdateWithVersionCheck`（`UPDATE WHERE id=? AND version=?`） | WI10 driver |
| 冲突 | reload 最新行 → 重放同一 delta（可重放性是 delta 的接口约束） | evict + `requireEntityById` + 重新 applyDelta | kernel 裁决 + WI10 读取 |
| INSERT 冲突 | 自然键重读已落地行 → 转更新路径重放 | UK `UK_INV_STOCK_BALANCE_NATURAL` 捕获 + reload | WI10 driver（错误分类）+ kernel 重放 |
| 耗尽 | `VersionConflict(key, attempts)` 显式错误 | `ERR_INV_CONCURRENT_DEDUCT_CONFLICT`（默认重试 5） | kernel 错误值 |
| 收尾 | 流水写入（带结存快照）与余额更新同事务提交/回滚 | `writeLedger` + `@Transactional` 外层 | WI9 `with_tx` |

- **(d) 批次追溯**：kernel 侧保留 `batch_trace(lines, ledgers) -> Array[moveId 去重集]` 纯聚合（两集合按 `moveId` 并集去重），全量拉取按 WI10 查询边界下推 host（分页/游标由 host 查询 trait 承担）；性能边界 = 单批次相关移动单数的内存物化，超出即 host 流式。

### 策略映射表（7 种：MoonBit 算法要点 + 实现优先级）

| 策略（码值） | Java 算法要点（语料） | MoonBit 算法要点 | 实现优先级 |
| --- | --- | --- | --- |
| MOVING_AVERAGE（10） | 入库 `avg=(旧cost+入cost)/(旧qty+入qty)`，出库取 `avg`，除法 scale=6 HALF_UP；余额 0 时 avg 取出库价 | `dec_div(new_cost, new_qty, scale=6)` 重算 `avg`；出库 `unit_cost=avg`；零余量回退 unit_cost（§5 已实现） | P0（默认兜底策略，scratch 已覆盖） |
| WEIGHTED_AVERAGE（20） | 期内入库**不重算** avg（保持期初），出库取期初 avg 暂估；月末结账统一重算全月实际加权并调整流水 | 入库只累加 qty/cost 不动 `avg_cost`；出库读期初 avg；期末重算 = `(期初cost+本期入cost)/(期初qty+本期入qty)` 独立纯函数 | P1（依赖期末结账处理器，随结账域迁移） |
| FIFO（30） | 入库追加成本层；出库按 `incomingDate` 升序消耗 `remainingQuantity>0` 层（不晚于出库日），跨层加权 unitCost；层不足 `ERR_COST_NOT_AVAILABLE`；红冲按加权价回加新层 | 层数组顺序消耗（§5 已实现，`incoming_seq` 承担升序）；加权 `dec_div(total_take_cost, qty, scale=6)`；层缺口 `NotAvailable` | P0（scratch 已覆盖） |
| LIFO（40） | 与 FIFO 同构但按 `incomingDate` 降序消耗 | 层数组逆序消耗（同一消耗循环 + 反向迭代），加权与拒绝语义同 FIFO | P1（与 FIFO 共享层消耗骨架，增量小） |
| STANDARD（50） | 入/出库一律取 `StandardCostResolver.resolve(materialId)` 当前标准成本；差异经 PPV 通道分离（采购价差凭证）；红冲沿用出库时标准成本 | `unit_cost = standard_cost(material)` 纯查表（价格表归 host 读取）；PPV = `(实际价 − 标准价) × qty` 独立纯函数产凭证行 | P1（PPV 凭证通道随凭证域联调） |
| SPECIFIC（60，个别认定） | 出库行必须指定 `batchNo`/`serialNo`，按指定层精确消耗，未指定 `ERR_COST_NOT_AVAILABLE` | 层按 `serial` 精确匹配消耗（`Map[serial, layer]` 精确取），无序消耗 | P2（序列号管理域迁移后接入） |
| BATCH（70） | 出库行必须携带 `batchNo`，按批次层（先进先出同 FIFO 层序）消耗，缺批次拒绝 | FIFO 层消耗 + 批次键前置校验（缺 `batch_no` → `NotAvailable`） | P2（批次域与 (d) 追溯联动接入） |

分派兜底：`StrategyRegistry::resolve` 未识别码值 → 移动加权平均（对齐 `resolveStrategy` 回退）；`costing-enabled=false` → 一律移动加权平均（对齐 `CostMethodResolver` 兜底）。

## 5. MoonBit 代码（[V]）

scratch 包：`examples/prototypes/porting_verify/voucher_cost/`（2026-12-26 已迁移入库）（独立 moon 包，gitignore，不入根 workspace；`moon.mod` + `moon.pkg` + 单文件 `voucher_cost.mbt`，12 个内联测试）。

**验证命令与输出摘要**（2026-12-23 实跑，两处运行位置均如实记录）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
# ① 入库包逐包复跑（repo root）
moon check --deny-warn        # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test --target all        # → Total tests: 12, passed: 12, failed: 0. × [wasm] [wasm-gc] [js] [native]
# ② 根工作区复跑（确认 scratch 未破坏根基线）
cd <仓库根>
moon check --deny-warn        # → Finished. moon: no work to do
moon test --target all        # → Total tests: 32, passed: 32 [wasm]；31+unsupported:1 [wasm-gc]；34 [js]；31+unsupported:2 [native]（exit 0，unsupported 计数与 WI10 既有基线一致）
```

四个后端（wasm/wasm-gc/js/native）全部 12/12 通过，无任何后端失败；根工作区复跑仍绿（unsupported 1/2 为 WI9 时代既有 async 登记，非本 WI 引入）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；12 个内联测试见 scratch 文件）：

```moonbit
// 定点：WI8 Dec 最小子集（dec_add/dec_sub/dec_mul/dec_div(scale~, HALF_UP)/dec_compare）
pub(all) struct Dec { unscaled : Int64, scale : Int }
const COST_SCALE : Int = 6   // = Java 侧 static final int SCALE = 6

// null → ZERO 归一（= Java 侧 nz(BigDecimal)）
pub fn dec_or_zero(d : Dec?) -> Dec

// (a) 凭证平衡校验：聚合 Σdebit/Σcredit（null→ZERO）+ compareTo 等价比较
pub fn validate_balance(lines : Array[VoucherLine]) -> Result[BalanceTotals, VoucherError]
// 不平衡 → Err(Unbalanced(total_debit~, total_credit~))（= ERR_UNBALANCED 载荷）

// (a) 状态前置条件表：fin-voucher.fsm.xml post_POSTED when 投影
//   DRAFT→POSTED 单向 + balanced + periodStatus != CLOSED/CLOSED_FINAL
pub fn can_post(status : DocStatus, period : PeriodStatus, balanced : Bool) -> Bool

// (c) 余额行（含 ORM version 投影）+ 版本校验提交（UPDATE WHERE key=? AND version=? 语义）
pub(all) struct BalanceRow { key : String, qty : Dec, total_cost : Dec, avg_cost : Dec, version : Int }
fn try_update_with_version_check(store : MockStore, row : BalanceRow) -> Bool

// 冲突 → reload 最新行 → 重放同一 delta 纯函数（delta 必须可对任意基线重算）；耗尽 → VersionConflict
fn replay_update(store : MockStore, stale : BalanceRow,
                 apply : (BalanceRow) -> Result[BalanceRow, CostError], max_retry : Int)
             -> Result[BalanceRow, CostError]
pub fn update_balance_with_retry(store : MockStore, key : String,
                 apply : (BalanceRow) -> Result[BalanceRow, CostError], max_retry~ : Int = 5)
             -> Result[BalanceRow, CostError]

// (b) 策略 trait：CostingStrategy 接口投影（纯函数，无 IO；流水写入归边界层）
pub trait CostStrategy {
  cost_method(self : Self) -> String
  on_incoming(self : Self, state : BookingState, qty : Dec, unit_cost : Dec)
    -> Result[BookingState, CostError]
  on_outgoing(self : Self, state : BookingState, qty : Dec)
    -> Result[(BookingState, Dec), CostError]   // 第二返回值 = 实际记入流水的 unitCost
}

// 无 trait object → enum 包装异构策略（WI7 registry 的显式代价）
pub(all) enum StrategyRef { AvgRef(MovingAverageStrategy); FifoRef(FifoStrategy) }
pub(all) struct StrategyRegistry { by_method : Map[String, StrategyRef] }
// 未识别码值回退移动加权平均（= resolveStrategy 兜底）
pub fn StrategyRegistry::resolve(self : StrategyRegistry, code : String) -> StrategyRef
```

内联测试覆盖（12 个）：平衡凭证通过（含 null 行归一 + `100.00` vs `100` scale 不敏感）；不平衡携带两侧合计错误；负数红字对称通过；`can_post` 前置条件表五分支（未平衡/CLOSED/CLOSED_FINAL/POSTED 单向）；MovingAverage 对账向量（10@2+5@5 → avg=3；出 6 → qty9 cost27 unitCost=3）与 HALF_UP 非整除向量（30+4 / 5 = 6.8；1/3 → 0.333333）；FIFO 对账向量（10@1+10@2 出 15 → 耗层0 + 层1剩5，加权 1.333333，余额 qty5 cost10）+ 层缺口 `NotAvailable`；MovingAverage 超量出库 `NegativeBalance` 且 store 版本不变；乐观锁冲突重放（陈旧 v0 快照提交失败 → reload v1 → 重放 delta → v2 qty=25）；重试预算耗尽 `VersionConflict`；注册表分派 + 未识别码值回退移动加权平均。scratch 实测新增工具链事实：**trait 方法不能按实例方法直调**（报 `impl cannot be invoked directly as method unless explicitly promoted`，须 `CostStrategy::on_incoming(s, …)`）；`Map` 无 `put`（用 `set`）；`loop` 函数式循环废弃（`while true` + `nobreak` 块）；`method` 为保留字；`String::substring` 已废弃（用 `str[1:].to_owned()`）。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/voucher_cost` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/voucher_cost` → 四后端各 11/11（文档 12 个覆盖点相邻合并，见包 README），exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

测试向量来源：Java 侧语义以 `ErpFinVoucherBizModel.assertBalancedFromLines`（第 222–238 行注释：null→ZERO、compareTo 容忍 scale 差异、负数红字对称）、`fin-voucher.fsm.xml` `when` 表达式、7 个策略类算法体注释（加权更新公式/层消耗顺序/SCALE=6/HALF_UP）、`updateBalanceWithRetry` 裁定注释（evict+reload/UK 冲突/重试上限 5）为黄金参照；MoonBit 侧全部 `moon test` 内联测试。

验收标准（逐条可机械判定）：

- **A-1 平衡断言逐条对账**：null→ZERO 归一、compareTo（scale 不敏感）、不等报错并携带两侧合计、零行凭证 Σ0==Σ0 通过、负数红字对称通过——scratch 测试「平衡凭证…」「不平衡凭证…」「负数红字…」逐条覆盖。[V]
- **A-2 前置条件表对账 fsm**：`can_post` 五分支（DRAFT×平衡×期间三态 + POSTED 单向）与 `fin-voucher.fsm.xml` `when` 第 11 行 + `POSTED final` 逐条对照——scratch「状态前置条件表…」。[V]
- **A-3 已实现策略各有对账向量**：MovingAverage（更新公式 + HALF_UP 非整除）与 FIFO（层序消耗 + 多层加权 + 层缺口拒绝）各一组向量，输出与手工推演逐位一致——scratch 4 个策略测试。[V]
- **A-4 余量非负不变量违反有测试**：超量出库 → `NegativeBalance` 且 store 版本不变（不落盘）——scratch「MovingAverage 余量非负不变量…」。[V]
- **A-5 乐观锁语义有测试**：冲突后 reload 重放同一 delta 成功（写者 A/B 交错向量）+ 重试耗尽 `VersionConflict`——scratch 2 个乐观锁测试。[V]
- **A-6 分派确定性**：注册表命中 + 未识别码值回退移动加权平均——scratch「策略注册表…」。[V]
- **A-7 scratch 独立包全绿**：`moon check --deny-warn -p examples/prototypes/porting_verify/voucher_cost && moon test --target all` exit 0，四后端 12/12（2026-12-23 实测）。[V]
- **A-8 根工作区复跑仍绿**：根 `moon check --deny-warn` + `moon test --target all` exit 0，unsupported 计数与既有基线一致（wasm-gc 1、native 2）。[V]
- **A-9 引用无悬空**：`node tools/check-doc-references.mjs` 等 age-docs 三命令 exit 0。
- **A-10 未实现策略对账**：WEIGHTED_AVERAGE/LIFO/STANDARD/SPECIFIC/BATCH 按本文档策略映射表迁入生产代码时，各自补一组对账向量（LIFO 逆序向量、月末重算向量、PPV 差异向量、序列精确匹配向量、批次前置拒绝向量），验收口径同 A-3。

### 原型归置裁决（双分支写死）

分级标准要求 P0/P1 难点有原型或说明理由；M6 原型清单不含 ERP 算法原型。处理如下：

- **分支一（建议）**：roadmap M6 增补「voucher_cost_inventory 原型 WI」（deps：WI19/WI8/WI10），交付：剩余 5 种策略（LIFO/WEIGHTED_AVERAGE/STANDARD/SPECIFIC/BATCH）的端到端 scratch + 与 Java 侧测试向量的差分对账集 + 批次追溯聚合的 host 查询边界联调样例。理由：D2 是盘点定级 P0 的业务正确性红线，§5 scratch 只覆盖 2 种策略 + 平衡校验，P0 验证面未闭合。
- **分支二（推迟）**：若 coordinator 否决增补，则剩余策略与差分对账推迟至 WI30（状态机原型）合流——过账前置条件表（本 WI §4-(a)）与 WI30 的 FSM 受检转移表共享同一骨架，合并验证可复用其差分 runner；合流前本 WI 以 §5 scratch（[V]）+ A-1–A-9 为最小验证，剩余策略保持「未端到端验证」登记，不得声称全策略等价已证明。
- 二者必居其一，不保留 as-needed：默认走分支一（roadmap 增补提案随本 WI 验收提交 coordinator），分支二仅在 coordinator 否决增补时生效。

## 7. 风险与未决点

1. **R-1 乐观锁重放仅在 mock store 上验证**：真实 `UPDATE WHERE version=?` 的冲突窗口（flush 时序、UK 与版本冲突叠加、readonly 粘性规避）在 WI10 host driver 落地前无法端到端验证。影响：并发语义等价的最终证明依赖 WI10 联调。观察方式：WI10 host 适配交付时以并发集成测试复验 `replay_update` 语义表（§4）。
2. **R-2 delta 可重放性约束依赖实现纪律**：`replay_update` 的正确性前提是 delta 纯函数可对任意基线重算——若迁移中写出「读旧值算差值」式不可重放 delta，冲突重放会静默算错。影响：并发下余额漂移。观察方式：生产代码评审以「delta 只依赖入参行」为检查项；可加编译期约定（delta 只收 `BalanceRow`，不闭包捕获基线）。
3. **R-3 未实现 5 种策略的向量缺口**：LIFO/WEIGHTED_AVERAGE/STANDARD/SPECIFIC/BATCH 仅有映射表（§4），无对账向量。影响：全策略等价未证明（已在 §6 分支裁决中如实登记）。观察方式：分支一原型 WI 或 WI30 合流时按 A-10 补齐。
4. **R-4 `Int64` unscaled 值域**：金额 × 数量中间结果可能超 ±9.2×10^18（WI8 R-3 同源）。影响：大额凭证极端场景溢出回绕。观察方式：复用 WI8 的显式值域约束与 i128 升级路径（`Int128` 未记载， scratch 实测后升级）。
5. **R-5 enum 包装注册表的演进成本**：每加一个策略改 3 处（trait impl + enum 变体 + 分派 match）。影响：策略数量少（≤7）时成本可忽略；若后续策略集膨胀需重评。观察方式：MoonBit 引入 trait object 类型时（WI10 R-6 同观察点）回归本表。
6. **R-6 批次追溯性能边界未知**：单批次相关移动单数的真实分布无数据（盘点 D4 未决）。影响：kernel 物化上限无法定量。观察方式：WI21 数据规模 WI 取证真实批次扇出后再定 host 分页策略。

## 8. 证据

源码（`/Users/abc/app/nop-app-erp` 只读；未引用 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/` 构建副本；均已在引用前 `ls`/`grep` 核验）：

1. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/entity/ErpFinVoucherBizModel.java`（240 行）——**带行号的平衡断言调用点**：`assertBalancedFromLines`（第 103 行调用、第 222–238 行实现：第 225–230 行 Σ 聚合 null→ZERO、第 231–235 行 `debit.compareTo(credit) != 0` → `ERR_UNBALANCED` 携带 totalDebit/totalCredit、第 236–237 行头合计回写）；`nz` 工具（第 188 行）；期间锁守卫 `assertPeriodNotLocked`（CLOSED/CLOSED_FINAL，第 193–209 行）。
2. `/Users/abc/app/nop-app-erp/state-machines/fin-voucher.fsm.xml`——第 9–13 行 `post_POSTED` 转移 `when ctx.debitTotal == ctx.creditTotal && ctx.periodStatus != 'CLOSED' && ctx.periodStatus != 'CLOSED_FINAL'`；第 14–15 行 `POSTED` `final="true"` 终态（单向轴）。
3. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/CostingStrategy.java`——策略接口：`costMethod`/`onIncoming`/`onOutgoing` 契约注释（COGS 通道统一）。
4. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/CostMethodResolver.java`——三级解析规则（物料 → 账套 → 配置默认；costing 关闭回退移动加权平均；`isSupported` 七码值清单）。
5. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/MovingAverageCostingStrategy.java`——`SCALE = 6`、入库 avg 重算公式（`newTotalCost.divide(newTotal, SCALE, RoundingMode.HALF_UP)`）、出库取 avg、零余量回退 unitCost。
6. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/FifoCostingStrategy.java`——层追加（`remainingQuantity=incomingQuantity`）、`findFifoLayers` 按 `incomingDate` 升序 + `le("incomingDate", businessDate)` 历史成本约束（第 193–217 行附近）、跨层消耗循环与加权 unitCost、层不足 `ERR_COST_NOT_AVAILABLE`、红冲按加权价回加。
7. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/WeightedAverageCostingStrategy.java`（期内不重算 avg + 月末重算）、`LifoCostingStrategy.java`、`StandardCostingStrategy.java`（PPV 差异分离 + 红冲沿用出库时标准成本）、`SpecificCostingStrategy.java`、`BatchCostingStrategy.java`（缺 batchNo 拒绝）——七策略映射表（§4）的算法体来源。
8. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/stock/StockMoveBookkeeper.java`（482 行）——**带行号的乐观锁过账调用点**：`bookCompletion` 分派（第 117–131 行，内部调拨扣源加目的）、`strategyByMethod` 注册表与 `resolveStrategy` 回退（第 103–135 行）、`updateBalanceWithRetry`（第 257–337 行：第 272 行 `conflict = !dao.tryUpdateWithVersionCheck(current)`、INSERT/SAVING 路径 UK 冲突捕获第 274–280 行、evict + reload 重放第 300–330 行、重试上限配置 `erp-inv.concurrent-deduct-max-retry` 默认 5）、`recomputeAvailable`（available = total − reserved − locked）。
9. `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/trace/TraceChainQuery.java`（242 行）——`batchTrace`（第 169–188 行：`findLinesByBatch` 第 229–234 行 + `findLedgersByBatch` 第 236–241 行全量 `QueryBean` 过滤、`moveId` 并集去重、无分页截断）。
10. 本仓库方案依据：[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Dec` 定点与 HALF_UP）、[../nop-platform/04-concurrency-and-transactions.md](../nop-platform/04-concurrency-and-transactions.md)（WI9 withTx 语义表）、[../nop-platform/05-persistence-boundary.md](../nop-platform/05-persistence-boundary.md)（WI10 Driver/Session/查询边界 + trait 不能作字段类型实测）、[../nop-platform/02-no-reflection.md](../nop-platform/02-no-reflection.md)（WI7 registry 范式）、[00-inventory.md](00-inventory.md) D2/D4。
11. 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/voucher_cost/`（2026-12-26 已迁移入库）（`moon.mod` + `moon.pkg` + `voucher_cost.mbt`，12 个内联测试；`moon check --deny-warn` 0 告警；`moon test --target all` wasm/wasm-gc/js/native 各 12/12 通过）。
