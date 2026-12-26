# ERP 状态机、审批与权限移植方案：数据驱动状态表 + 谓词注册表 + 显式权限检查点

> 源项目：nop-app-erp · 影响面：fsm 轴（凭证过账/审批链/反审）· xbiz 权限检查点 · SoD 职责分离 · 证据：`/Users/abc/app/nop-app-erp`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M4-WI20 · 对应盘点：[00-inventory.md](00-inventory.md) D3（严重度=中）· 已交付依赖：[02-voucher-cost-inventory.md](02-voucher-cost-inventory.md)（WI19：平衡条件即 fsm when 实例）、[01-domain-model-and-delta.md](01-domain-model-and-delta.md)（WI18 ModelTable 双轨）、[../nop-platform/06-language-frontend.md](../nop-platform/06-language-frontend.md)（XLib/xdef 表达式求值参考）、[../nop-platform/02-no-reflection.md](../nop-platform/02-no-reflection.md)（WI7/WI13 registry + 显式注入范式）

## 1. 问题

ERP 的单据生命周期由两条轴承载：**docStatus 业务生命周期轴**与 **approveStatus 审批轴**。模型层是 `.fsm.xml` 状态机模型（xdef schema `/nop/schema/biz/state-machine.xdef`）：`state-machine` 根带 `initial`/`stateProp`/`stateValueType`，`var` 声明求值作用域变量（`entity` 实体 + `ctx` 上下文），`state` 带 `final` 标记与 `transition` 列表，transition 带 `event`/`target`/`when`（xpl-predicate 谓词）与 `invoke`（迁移前副作用）。语料顶层 4 个 fsm 模型（ct-contract/fin-voucher/inv-move/sal-approval）+ `generated/` 103 个生成 fsm.xml（附 coverage-report.json / proof-report.json）；审批轴全仓 48 列 `approveStatus` 复用 `sal-approval.fsm.xml` 同一模式。运行时是平台侧 `io.nop.fsm.execution.StateMachine` 的模型驱动解释器（`state-machine.xdef` 的 `xdef:bean-package="io.nop.fsm.model"` 直接指向该包），ERP 侧另有「一 Bean 对应一实体一轴」的实体级状态机类（erp-fin-service 12 个、erp-inv-service 6 个）做语义投影与守卫诊断。权限面是 xbiz 动作节点内的 `<auth permissions="Obj:action"/>` 声明 + 平台侧注解/拦截式检查，另有 action-auth.xml 菜单资源把 permission 挂到角色（`roles="财务员"`）与功能点。

MoonBit 侧的卡点有三。其一是**运行时解释器不可直译**：`StateMachine.java` 依赖 xdef 反射模型、`IEvalScope` 变量作用域、`xpl-predicate` 完整表达式前端与 `BeanTool.setComplexProperty` 反射写属性——MoonBit 无运行期反射与 XPL 求值设施（WI7/WI11 结论），fsm 必须退化为「模型即数据」的静态结构 + 纯转移函数。其二是**when 条件的求值边界**：`ctx.debitTotal == ctx.creditTotal && ctx.periodStatus != 'CLOSED'`（fin-voucher）这类条件在生产里走 XPL 全表达式求值，MoonBit 侧不能为状态机单独引入一门表达式语言，需要裁决 when 子集的承载形态（WI16 求值器属 flux 侧，不随迁）。其三是**权限检查的拦截式语义**：Java 侧 `<auth>` 由框架在动作分发链上反射拦截，MoonBit kernel 无注解/代理设施（WI13 INV-4），检查必须显式化为调用点函数。本 WI 回答四个子问题：(a) `.fsm.xml` 模型如何承载为 MoonBit 数据驱动状态表 + 纯转移函数；(b) 多级审批链（submit/approve/reject/withdraw/resubmit 循环 + `reverseApprove` 反审）与 SoD（`approver != createdBy`）如何规范化建模；(c) xbiz 权限配置如何投影为权限表 + 显式检查点；(d) WI19 的平衡断言（算法层谓词）如何被状态机层调用（依赖注入谓词注册表）。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-S1 状态集与转移语义等价**：状态 id、initial、`final` 终态标记、每条 transition 的 `(state, event) → target` 边与语料 fsm.xml 逐条对账；终态无边（`POSTED` 上任何事件 → 非法转移错误），审批轴循环边（REJECTED→resubmit、withdraw 回退）与反审边（APPROVED→reverseApprove→REJECTED）逐一保留。
2. **INV-S2 when 条件求值确定性**：同一 `(state, event, ctx, entity)` 输入下判定结果唯一；when 合取的求值顺序固定（按声明序短路）；条件表达为纯函数，无 IO、无全局可变状态。
3. **INV-S3 权限检查不可绕过**：凡权限表声明了 permission 的转移，转移函数内部强制检查点（先权限后 when）；宿主会话权限集不满足 → 显式 `PermissionDenied`，不得静默放行。
4. **INV-S4 SoD 不变量可单测**：审批人 ≠ 创建人（`ctx.approver != entity.createdBy`）为规范化 when 谓词，独立可测，正反例各一。
5. **INV-S5 状态机与算法谓词解耦**：业务算法谓词（WI19 平衡/期间开放）以谓词注册表注入状态机层，状态表只存谓词名；注册表未命中谓词 → fail-closed（拒绝转移），不得默认放行。
6. **INV-S6 模型即数据**：状态表是运行期数据结构（可由 fsm.xml 离线生成器产出，接 WI18 编译期生成裁决），转移引擎与具体业务状态机零耦合——引擎不 import 业务谓词，业务谓词不 import 引擎。
7. **INV-S7 迁移动作面显式化**：fsm `<invoke>`（如 `audit.submit(entity)`）不在 kernel 求值——投影为转移结果携带的动作标记，副作用归宿主边界执行。

MoonBit 侧硬约束：无运行期反射与注解拦截（WI7/WI13）；无 XPL/xdef 求值设施（WI11/WI16：表达式前端是 flux 侧资产，不随迁 ERP）；无 trait object（异构注入需函数类型别名或 enum 包装）；`Map`/`Set` 构造用 `Map([])`/`Set([])`，`Set` 插入用 `insert`（本 WI scratch 实测）；`Result` 参与相等断言需 `#derive(Eq, Debug)`（本 WI scratch 实测）。

## 3. 候选方案（含否决理由）

### 子问题 (a) 状态机承载

**候选 A：数据驱动状态表 + 解释执行（推荐，见 §4）**
思路：`StateTable`（`Map[stateId, StateSpec{transitions, is_final}]`）+ 纯函数 `transition(table, perms, registry, state, event, ctx, entity, user_permissions) -> Result[state, error]`；表由 fsm.xml 离线生成器产出。
- 优点：模型即数据（INV-S6），引擎业务零耦合；多状态机共享一个引擎；表可校验（悬空 target、终态带边等 lint）。
- 缺点：转移查找为线性扫描边表（状态机边数 ≤10，开销可忽略）；类型层不区分不同状态机的状态词表。
- 结论：**推荐**。[V]（§5 scratch 实测）

**候选 B：每状态机生成 enum + match（编译期穷尽）**
思路：每台 fsm 生成状态 enum 与 `match (state, event)` 转移表，穷尽检查兜底漏边。
- 优点：编译期类型安全，无运行期表。
- 缺点（否决理由）：每台 fsm 生成独立类型与引擎特化代码，跨 105+ 生成物无法共享引擎；语料的 fsm 是**运行期可加载数据**（xdef 模型 + delta 层叠，WI18 已裁编译期离线生成 `.mbt` 产物，但产物形态是数据表而非类型树）；生成 enum 后「状态存数据库字符串列（`stateProp`/`stateValueType="string"`）」还要双向转换，词表漂移风险反而更高。**否决：与「模型即数据」不变量冲突；105+ 生成物共享引擎不可行。** [S]（WI18 生成策略裁决 + xdef `stateValueType`）

**候选 C：混合——enum 词表 + 数据表边**
思路：状态 enum 全局统一词表，边存 enum 对。
- 缺点（否决理由）：ERP 全仓 48 列 `approveStatus` 各实体词表非全集一致，全局统一 enum 会把「未登记词值」推向类型外溢（回退 String 混用）；两套表示并存徒增转换面。**否决：词表治理成本高于收益；保留候选 A 的字符串 id + 表内唯一性校验。** [S]

### 子问题 (b) 审批语义

**候选 A：审批链 = 转移事件序列 + 审批记录投影（推荐）**
思路：submit/approve/reject/withdraw/resubmit 均为普通转移事件，审批链是「事件在状态表上的合法路径」；审批记录（审批人/时间/结论）建模为事件载荷，由宿主持久化；`reverseApprove` 是 APPROVED（非 final 终态）上的唯一出边，与语料「可逆终态」语义一致。
- 结论：**推荐**——审批语义不需要状态机引擎之外的机制，反审就是一条显式边。[V]（§5 scratch 实测反审链）

**候选 B：独立「审批工作流引擎」（多级会签节点树）**
思路：为多级审批引入层级节点/会签模型。
- 缺点（否决理由）：语料 fsm 是**单一状态表示**（xdef 头注释明言「只支持单一状态表示，不支持并行状态和历史状态」），审批层级在语料中由「逐级实体（ErpSalOrder→ErpSalReceipt 各自 approveStatus）」而非节点树承载；引入节点树是无语料对应物的发明。**否决：技术上有语料证据反驳。** [S]（state-machine.xdef 头注释）

**候选 C：SoD 作为引擎内置规则（approver != createdBy 硬编码进引擎）**
思路：引擎内置 SoD 检查分支。
- 缺点（否决理由）：SoD 只是 sal-approval 某条边的一个 when 条件，凭证过账轴并无此规则；内置会把业务策略焊进引擎，违反 INV-S6。**否决：SoD 必须是规范化 when 谓词（注册表项 `sod.approver_not_creator`），不是引擎规则。** [S]

### 子问题 (c) 权限模型

**候选 A：权限表 + 显式检查点函数（推荐）**
思路：`PermissionTable`（event → required permission，xbiz `<auth>` 节点投影）+ `check_permission(table, event, user_permissions)` 显式函数，由转移函数在固定序点调用（先权限后 when）。
- 优点：检查点集中、可测、可审计（INV-S3）；与 WI13 INV-4「显式注入替代拦截」同范式。
- 结论：**推荐**。[V]

**候选 B：生成 guard 代码（每动作生成权限 if 坍缩进业务函数）**
思路：离线生成器把 `<auth>` 展开为动作函数首行 guard。
- 缺点（否决理由）：检查逻辑散布每个生成动作，无法集中审计「哪个入口没设卡」；权限表变更需重新生成代码而非改数据。**否决：审计面与演进面均劣于候选 A；作为候选 A 的生成来源（表由 xbiz 离线生成）被吸收。** [S]

**候选 C：数据权限（data-auth 行级过滤）同期移植**
思路：把 `erp-fin.data-auth.xml` 的行级权限一并建模。
- 缺点（否决理由）：语料该文件为空表（`<objs/>`），无生产规则可对账（§8 证据 5）；行级过滤依赖查询边界（WI10），本 WI 无验证载体。**否决：空语料 + 越界；登记为 WI10 联调时的观察点，不列入本 WI 交付。** [S]

### 子问题 (d) 业务算法集成

**候选 A：谓词注册表依赖注入（推荐，见 §4）**
思路：`PredicateRegistry`（name → 纯函数别名 `PredicateFn = (FsmContext, EntitySnapshot) -> Bool`）注入转移函数；状态表 guards 只存谓词名。WI19 `validate_balance` 即 `fin.balance_ok` 的注册实现。
- 结论：**推荐**。[V]

**候选 B：状态机层直接 import 算法函数**
思路：转移函数内直接调用 `validate_balance`。
- 缺点（否决理由）：引擎反向依赖业务算法，违反 INV-S5/S6；每台新 fsm 需改引擎。**否决。** [S]

**候选 C：guards 存内联表达式串，运行时求值（XPL 直译）**
思路：`when` 表达式串原样存表，运行时接 WI16 求值器。
- 缺点（否决理由）：WI16 求值器是 flux 侧公式资产（JS 语义提升规则），非 XPL——XPL 的变量作用域（`IEvalScope` 的 entity/ctx/audit 注入）与 c:script 生态在 MoonBit 侧无对应物；为状态机单独实现 XPL 前端成本远超收益。**否决：技术不可行（无 XPL 设施）；when 子集改以命名谓词承载（§4 裁决）。** [S]（WI11/WI16 边界 + xdef `when=xpl-predicate`）

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐组合：候选 A × 4——数据驱动状态表 + 纯转移函数 + 审批链即转移路径 + 权限表检查点 + 谓词注册表注入。**

- **可行性**：全部构造为 guide 记载能力 + 本 WI scratch 实测锚定事实（函数类型别名 `type PredicateFn = (Ctx, Entity) -> Bool` 承载异构谓词、`Map([])`/`Set([])` 构造、`Set::insert`、`Result` 断言需 `#derive(Eq, Debug)`、match 分支多条语句包块）；scratch `moon check --deny-warn` 0 告警、`moon test --target all` 四后端 10/10（§5）。[V]
- **优雅**：与 Java 侧概念一一对应——`state-machine`/`state`/`transition` ↔ `StateTable`/`StateSpec`/`Transition`；`when` ↔ `guards` 谓词名合取；`final="true"` ↔ `is_final` + 空 transitions（引擎无双表示）；`<auth permissions>` ↔ `PermissionTable` 项；实体级状态机 Bean 的「非法边直抛领域码」 ↔ `NoTransition(state, event)` 错误载荷；xdef `stateValueType="string"` ↔ 状态 id 直用字符串（无词表转换）。
- **效率**：转移查找 = 当前状态的边表线性扫描（单状态边数 ≤4，语料实测）；谓词求值 = 合取短路（声明序）；权限检查 = `Map::get` + `Set::contains`，O(1)；零反射、零全局状态。
- **取舍声明**：放弃内联表达式求值（候选 C(d)）换取零表达式前端依赖——新增 when 条件须登记谓词实现 + 表内名字两处（显式成本，编译期由 fail-closed 语义兜底漏登记：未注册谓词在运行时第一时间拒绝并携带 `unregistered:` 诊断，而非静默放行）。

### when 表达式子集范围裁决

fsm `when` 在平台侧是 `xpl-predicate`（完整 XPL）。MoonBit 侧裁决为**命名谓词子集**：

- **纳入**：谓词名合取（`guards: Array[String]`），每个谓词是 `(FsmContext, EntitySnapshot) -> Bool` 纯函数。语料 4 个顶层 fsm 的 when 全部可归约为此形态：fin-voucher 第 11 行 = `fin.balance_ok && fin.period_open`（两个纯谓词），sal-approval 第 17 行 = `sod.approver_not_creator`（单谓词）；生成 fsm 的 when 抽样以 105+ 生成物 coverage-report.json 覆盖面登记，未见超出「ctx/entity 字段比较 + 布尔合取」的形态（抽样结论，[S]）。
- **不纳入**：`<invoke>` 副作用（`audit.submit(entity)`）与 `on-entry`/`on-exit` 监听——投影为转移结果动作标记（INV-S7），副作用归宿主；`defaultExpr`（var 默认值 XPL）——归宿主装配 ctx 时求值；并行/历史/复合状态——语料明确不支持（xdef 头注释），无需设计。
- **升级路径**：若后续 fsm 出现命名谓词无法归约的条件（如跨实体聚合），谓词粒度可下沉为「谓词工厂」——注册表项升级为 `(ModelTable, ctx) -> Bool` 的装配产物，表结构不变（WI18 ModelTable 同款演进面）。

### 谓词注册表设计

- 载体：`PredicateRegistry { preds : Map[String, PredicateFn] }`；`PredicateFn` 为函数类型别名（无 trait object 场景下最轻的异构注入）。
- 装配：宿主装载时构造（WI18 编译期生成器可一并产出注册表初值 + 状态表；WI13 INV-4：由宿主显式注入，非全局单例）。
- 语义：fail-closed——`lookup` 未命中即 `GuardRejected("unregistered:<name>")`，与「谓词求值为 false」同型错误通道，调用方无需区分两态即可安全拒绝。
- 与 WI19 的接缝：`fin.balance_ok` 的生产实现即 `validate_balance` 的布尔投影（`Σdebit == Σcredit` 归一后比较），WI8 `Dec` 定点进谓词内部，`FsmContext` 在生产侧携带 `Dec` 字段——scratch 为最小化用 `Int64` 承载等价比较语义（已如实标注）。

### 权限检查点设计

- 载体：`PermissionTable { by_event : Map[event, permission] }`，xbiz `<auth permissions="Obj:action"/>` 逐节点投影（§8 证据 3/4：两组 xbiz 各 5 个动作节点全部带 auth 声明）。
- 检查序：`transition()` 固定为「未知状态 → 无边 → 权限检查点 → when 合取」——权限先于业务谓词（无权限者不得探测业务条件），对齐拦截式检查的「先鉴权后执行」语义。
- 角色挂接（`roles="财务员"`、FNPT 功能点 → permission 映射）归宿主会话装配 `user_permissions` 集，kernel 只见权限集合不产生角色概念（WI13 边界同款）。

## 5. MoonBit 代码（[V]）

scratch 包：`examples/prototypes/porting_verify/state_machine_auth/`（2026-12-26 已迁移入库）（独立 moon 包，gitignore，不入根 workspace；`moon.mod` + `moon.pkg` + 单文件 `state_machine_auth.mbt`，10 个内联测试）。

**验证命令与输出摘要**（2026-12-23 实跑，两处运行位置均如实记录）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
# ① 入库包逐包复跑（repo root）
moon check --deny-warn        # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test --target all        # → Total tests: 10, passed: 10, failed: 0. × [wasm] [wasm-gc] [js] [native]
# ② 根工作区复跑（确认 scratch 未破坏根基线）
cd <仓库根>
moon check --deny-warn        # → Finished. moon: no work to do
moon test --target all        # → Total tests: 32 [wasm]；31+unsupported:1 [wasm-gc]；34 [js]；31+unsupported:2 [native]（exit 0，unsupported 计数与 WI19 A-8 既有基线一致）
```

四个后端（wasm/wasm-gc/js/native）全部 10/10 通过，无任何后端失败；根工作区复跑仍绿。[V]

核心代码（与 scratch 实跑版本一致，节选主干；10 个内联测试见 scratch 文件）：

```moonbit
// 数据驱动状态表：fin-voucher.fsm.xml 投影（DRAFT -post-> POSTED(final)；when = balance_ok && period_open）
pub(all) struct Transition { id : String, event : String, target : String,
                             guards : Array[String] }          // when = 谓词名合取，空数组 = 无条件
pub(all) struct StateSpec   { id : String, is_final : Bool, transitions : Array[Transition] }
pub(all) struct StateTable  { initial : String, states : Map[String, StateSpec] }
pub fn fin_voucher_table() -> StateTable
pub fn sal_approval_table() -> StateTable   // UNSUBMITTED→SUBMITTED→APPROVED/REJECTED 循环 + reverseApprove

// 谓词注册表：算法层谓词依赖注入（WI19 validate_balance 即 fin.balance_ok 的注册实现）
pub type PredicateFn = (FsmContext, EntitySnapshot) -> Bool
pub(all) struct PredicateRegistry { preds : Map[String, PredicateFn] }
pub fn PredicateRegistry::lookup(self, name : String) -> PredicateFn?
pub fn balance_ok(ctx, _entity) -> Bool              // ctx.debitTotal == ctx.creditTotal 投影
pub fn period_open(ctx, _entity) -> Bool             // periodStatus != CLOSED/CLOSED_FINAL
pub fn sod_approver_not_creator(ctx, entity) -> Bool // SoD：ctx.approver != entity.createdBy

// 权限表 + 显式检查点（xbiz <auth permissions=...> 投影；WI13 INV-4 显式注入替代注解拦截）
pub(all) struct PermissionTable { by_event : Map[String, String] }
pub fn check_permission(table, event, user_permissions : Set[String]) -> Result[Unit, PermissionError]

// 纯转移函数：未知状态 → 无边（含终态）→ 权限检查点 → when 合取（fail-closed）
pub fn transition(table : StateTable, perms : PermissionTable, registry : PredicateRegistry,
                  state : String, event : String, ctx : FsmContext, entity : EntitySnapshot,
                  user_permissions : Set[String]) -> Result[String, FsmError]
```

内联测试覆盖（10 个）：fin-voucher 合法过账（平衡 + 期间开放 → POSTED）；when 拒绝两分支（借贷不平衡 / `CLOSED_FINAL`）；权限拒绝（无 `ErpFinVoucher:post`）；终态无边（POSTED 上 post → `NoTransition`）；SoD 违反（审批人 == 创建人 → `GuardRejected`）；SoD 通过 + 反审链（approve→APPROVED→reverseApprove→REJECTED）；审批循环（REJECTED→resubmit→SUBMITTED）；fail-closed（未注册谓词 → `GuardRejected("unregistered:...")`）；初始状态投影（`initState` 写 `stateProp`）。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/state_machine_auth` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/state_machine_auth` → 四后端各 10/10，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

测试向量来源：Java/模型侧语义以 `fin-voucher.fsm.xml` 第 9–14 行（when 第 11 行 + final 第 14 行）、`sal-approval.fsm.xml` 第 8–35 行（审批链 + SoD 第 17 行 + reverseApprove 第 28 行）、`ErpFinExpenseClaim.xbiz` 的 5 个 `<auth>` 节点（第 6/17/28/39/50 行）为黄金参照；MoonBit 侧全部 `moon test` 内联测试（§5 scratch 10/10 × 4 后端已实测通过）。

**验收标准（写成 WI30「业务状态机 + 凭证平衡原型」可直接执行的前置验收项，逐条可机械判定）**：

- **A-1 状态表对账 fsm**：`fin_voucher_table()` 与 `fin-voucher.fsm.xml` 逐要素对账（initial=DRAFT、唯一边 post_POSTED、guards 两谓词、POSTED final）；`sal_approval_table()` 与 `sal-approval.fsm.xml` 逐边对账（6 边含 reverseApprove 与 resubmit 循环）——scratch 10 个测试（2 个表构造/投影 + 8 个转移与检查点路径）已覆盖。[V]
- **A-2 fin-voucher 全部转移有正反例**：post_POSTED 正例（平衡 + 期间开放）+ 三类反例（不平衡/期间关闭/终态无边）各一测试——scratch 4 个测试。[V]
- **A-3 SoD 谓词有正反单测**：`sod_approver_not_creator` 正例（approver≠createdBy → APPROVED）+ 反例（相等 → GuardRejected）——scratch 2 个测试。[V]
- **A-4 权限检查点正反单测**：有权限放行 + 无权限 `PermissionDenied`（携带 event 与 required permission），且权限先于 when 求值（无权限 + 不平衡 ctx → 报权限错而非谓词错）——scratch 已覆盖正反例；「先权限后 when」由检查序保证，WI30 补一条顺序断言测试。
- **A-5 fail-closed 语义有测试**：未注册谓词 → `GuardRejected("unregistered:...")`，不静默放行——scratch 已覆盖。[V]
- **A-6 谓词注册表接入 WI19 平衡谓词**：WI30 落地时 `fin.balance_ok` 的生产实现替换为 WI19 `validate_balance` 的 `Dec` 定点布尔投影，并以 A-2 同款向量复验（金额换 `Dec` 表示，判定结论不变）。
- **A-7 生成 fsm 覆盖面抽样**：WI30 以 /Users/abc/app/nop-app-erp/state-machines/generated/ 目录的 coverage-report.json / proof-report.json 报告为抽样基线，登记「when 均可归约为命名谓词合取」的复核记录；发现不可归约条件时走 §4 升级路径（谓词工厂）并回写本文档 §4。
- **A-8 scratch 独立包全绿**：`moon check --deny-warn -p examples/prototypes/porting_verify/state_machine_auth && moon test --target all` exit 0，四后端 10/10（2026-12-23 实测）。[V]
- **A-9 根工作区复跑仍绿**：根 `moon check --deny-warn` + `moon test --target all` exit 0，unsupported 计数与既有基线一致（wasm-gc 1、native 2）。[V]
- **A-10 引用无悬空**：`node tools/check-doc-references.mjs` 等 age-docs 三命令 exit 0。

### 原型归置裁决

**WI30 即本难点的原型落点，无需另行增补原型 WI。**理由：分级标准要求 P0/P1 难点有原型或说明理由；roadmap M6 清单已存在「WI30 业务状态机 + 凭证平衡原型」，其交付面（状态表 + 转移 + when 求值 + 平衡谓词联调）与本 WI §4 推荐方案完全重合——本 WI §5 scratch（[V]）已验证方案可行性，WI30 只需在原型落点完成 A-1–A-7 的全量对账与 WI19 谓词接入（A-6），不存在「双分支」问题（不同于 WI19 的剩余 5 策略）：无未覆盖的实现面遗留，全部验收项有明确归属，不保留 as-needed 备选。

## 7. 风险与未决点

1. **R-1 生成 fsm 的 when 形态抽样而非全量核验**：103 个生成 fsm.xml 的 when 仅抽样登记（§4），未逐台归约核验。影响：可能出现谓词合取无法表达的形态。观察方式：WI30 按 A-7 以 coverage-report.json/proof-report.json 基线复核；命中升级路径时回写 §4。
2. **R-2 scratch 金额为 Int64 而非 Dec**：最小样例用 `Int64` 分值承载平衡比较，未复用 WI8 定点。影响：不构成语义风险（等价比较结论不变），但 A-6 的生产接入需换 `Dec` 后复验。观察方式：WI30 A-6 复验记录。
3. **R-3 `<invoke>`/entry/exit 副作用面只有投影设计无样例**：sal-approval 的 `audit.submit(entity)` 未在 scratch 求值（INV-S7 投影为动作标记）。影响：宿主边界执行动作的接口面（错误处理、幂等）未验证。观察方式：WI30 原型接宿主动作分发时补一轮端到端样例。
4. **R-4 行级数据权限为空表登记**：`erp-fin.data-auth.xml` 为 `<objs/>` 空表，无生产规则可对账。影响：若 successor 引入行级权限规则，本 WI 结论不覆盖。观察方式：WI10 查询边界联调时复查该文件与 xdef `data-auth.xdef` 演进。
5. **R-5 运行时解释器行为对齐仅到语义级**：`StateMachine.java` 的 `ERR_FSM_STATE_NO_TRANSITION_FOR_EVENT` 等错误分类、`ignoreUnknownTransition` 选项（允许未知事件静默忽略）未逐项对齐——本 WI 裁决为显式 `NoTransition` 错误（fail-loud），若生产需要 `ignoreUnknownTransition` 语义需加开关参数。影响：错误面与平台语义的偏差需在 WI30 对账。观察方式：WI30 错误码对账表。

## 8. 证据

源码（`/Users/abc/app/nop-app-erp` 与 `/Users/abc/app/nop-entropy-r8base` 只读；未引用 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/` 构建副本；均已在引用前 `ls`/`grep`/`wc` 核验）：

1. `/Users/abc/app/nop-app-erp/state-machines/fin-voucher.fsm.xml`——**带行号的转移条件调用点**：第 9–12 行 `post_POSTED` 转移，第 11 行 `when ctx.debitTotal == ctx.creditTotal && ctx.periodStatus != 'CLOSED' && ctx.periodStatus != 'CLOSED_FINAL'`；第 14 行 `POSTED` `final="true"` 终态。
2. `/Users/abc/app/nop-app-erp/state-machines/sal-approval.fsm.xml`——审批链全文（第 8–35 行）：submit（第 9–12 行，带 `<invoke>audit.submit(entity)`）、approve 第 15–18 行（**第 17 行 SoD when `ctx.approver != entity.createdBy`**）、reject/withdraw（第 19–24 行）、reverseApprove 反审边（第 26–30 行，APPROVED 唯一出边）、resubmit 循环（第 32–35 行）。
3. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinExpenseClaim/ErpFinExpenseClaim.xbiz`——xbiz 权限配置组一：5 个动作节点的 `<auth permissions=...>`（第 6 行 mutation、第 17 行 approve、第 28 行 reject、第 39 行 reverseApprove、第 50 行 withdrawApproval）。
4. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinEmployeeAdvance/ErpFinEmployeeAdvance.xbiz`——xbiz 权限配置组二：同款 5 节点 auth 声明（第 6/17/28/39/50 行，mutation/approve/reject/reverseApprove/withdrawApproval），确认投影规则非单例。
5. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/auth/erp-fin.data-auth.xml`——行级数据权限文件实际名（非 plan 中的 `data-auth.xml`），内容为空表 `<objs/>`（§3 候选 C(d) 否决依据）。
6. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-web/src/main/resources/_vfs/erp/fin/auth/erp-fin.action-auth.xml`——角色挂接形态：第 12/16/24/29 行 `roles="财务员"` + 第 25/29 行 `<permissions>ErpFinVoucher:post`/`ErpFinVoucher:reverse`（FNPT 功能点 → permission → 角色三级挂接）。
7. `/Users/abc/app/nop-entropy-r8base/nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/biz/state-machine.xdef`——fsm schema：`xdef:bean-package="io.nop.fsm.model"`、`when` 为 `xpl-predicate`、`invoke` 为 `xpl`、`final="!boolean=false"`、头注释「只支持单一状态表示，不支持并行状态和历史状态」。
8. `/Users/abc/app/nop-entropy-r8base/nop-utils/nop-fsm/src/main/java/io/nop/fsm/execution/StateMachine.java`（244 行）——fsm 运行时解释器：模型驱动（`StateMachineModel` + `initState` 反射写 `stateProp`）+ `ERR_FSM_STATE_NO_TRANSITION_FOR_EVENT` 等错误分类；`IStateMachine`/`IStateActionInvoker` 同目录。
9. `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/statemachine/ErpFinVoucherDocumentStateMachine.java`——实体级状态机 Bean 形态：严格无状态、唯一迁移边 DRAFT→POSTED、非法边直抛 `ERR_FIN_VOUCHER_ILLEGAL_TRANSITION`、CANCELLED 死状态登记、7 生成路径不接线 Bean。
10. 原型：`examples/prototypes/porting_verify/state_machine_auth/`（2026-12-26 已迁移入库）（本仓库；独立 moon 包，`moon.mod` + `moon.pkg` + `state_machine_auth.mbt`，10 内联测试，四后端 10/10）。

### 口径说明（盘点 D3 与 plan 锚点的实测勘误）

- **fsm 计数**：实测顶层 fsm.xml 为 **4 个**（`state-machines/` 下 ct-contract/fin-voucher/inv-move/sal-approval），`generated/` 下 103 个生成 fsm.xml + coverage-report.json + proof-report.json。盘点 D3 的「5 个顶层」为计数漂移，本 WI 起以实数 4 为准（plan Current Baseline 已同步勘误）。
- **statemachine 类计数**：`erp-fin-service` main 侧 statemachine 类 **12 个**；`erp-inv-service` main 侧 **6 个**——盘点 D3 的「6 个」属 inv 模块，fin 侧勿混用（plan Draft Review 已勘误，本文档双口径分列）。
- **xbiz auth 行号**：plan 引用的 `ErpFinExpenseClaim.xbiz` auth 行号 17/30/43/56/69 与实测不符——实测为 **6/17/28/39/50**（该文件共 61 行，5 个动作节点等距排布），本文档以实测行号为准；plan 行号登记为引用漂移。
- **nop-fsm 模块归属**：`nop-app-erp` 语料内**不存在** nop-fsm 模块（plan 提示属实）；fsm 运行时解释器位于平台语料 `nop-entropy-r8base` 的 `nop-utils/nop-fsm/`（xdef `xdef:bean-package` 指向证实），非 ERP 侧依赖。
- **data-auth 文件名**：实测为 `erp-fin.data-auth.xml`（plan 写 `data-auth.xml`），且内容为空表，无生产规则。
