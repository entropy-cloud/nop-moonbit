# 状态模型：zustand stores → 纯 MoonBit 状态变换

> 源项目：flux · 影响面：flux-runtime store 家族（form/page/surface/scope 及配套 11 文件）+ flux-react 订阅层 · 证据：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证）
> 状态：方案（样例已验证）
> 对应 WI：M3-WI14 · 对应盘点：[00-inventory.md](00-inventory.md) D2（严重度=高，≈P0）+ N2 · 前置：[01-kernel-ui-split.md](01-kernel-ui-split.md) INV-4/WI13 R-5 · 语言构造依据：[../../02-language/mutability-views-collections.md](../../02-language/mutability-views-collections.md)、[../../02-language/generics-traits-visibility.md](../../02-language/generics-traits-visibility.md) · Value 建模衔接：[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8）

## 1. 问题

flux 的状态层不是 React context store，而是 zustand vanilla store（`import { createStore } from 'zustand/vanilla'`）+ 仓内 fork 的 `useSyncExternalStoreWithSelector`（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/use-sync-external-store-with-selector.ts`，实存 [V]）订阅。store 家族比盘点 D2 列出的四类更大：`packages/flux-runtime/src/` 下共 11 个 store 相关文件——`form-store.ts` / `form-store-owned.ts` / `form-store-summary.ts` / `form-store-value-diff.ts` / `form-store-commit-diagnostics.ts` / `form-store-diagnostics-bridge.ts` / `page-store.ts` / `surface-store.ts` / `scope-store.ts` / `projected-scope-store.ts` / `store-backed-scope-adapter.ts`（`ls` 核验 [V]）。其中 `form-store-owned.ts` 经 `WeakMap<FormStoreApi, { baseStore, ownerId }>` 为 form store 派生「owner 域内视图」（第 20 行 [V]），`projected-scope-store.ts` 提供只读投影 store（对 `setSnapshot` 直接 `throw`，第 44–46 行 [V]）。

移植到 MoonBit 时三个机制没有对应物：① zustand `set` 的隐式订阅推送（`store.subscribe(listener)` 自动在每次 `setState` 后触发）要改成显式通知；② React 侧 selector 级订阅（`useScopeSelector<T,S>(selector, equalityFn=Object.is, options?)`，`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/hooks.ts` 第 96–99 行 [V]）依赖引用相等短路，MoonBit 侧必须给出等价的粒度语义；③ 写观察者注册表挂在 `globalThis`（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts` 第 16 行 `STORE_WRITE_REGISTRY_KEY = '__NOP_FLUX_STORE_WRITE_REGISTRY__'`，第 19–27 行经 `globalThis` 读写 [V]；注释明言「the observer registry must stay shared」），wasm kernel 无宿主全局可变单例（盘点 N2、[01-kernel-ui-split.md](01-kernel-ui-split.md) INV-4 已锁定「不可入 kernel、需显式注入」，详细设计归本 WI）。

要回答四个子问题：(a) store 拓扑——11 文件家族的职责、相互引用与生命周期 → MoonBit kernel 内状态树是单棵还是分域；(b) 变换语义——`set`/`subscribe`（含 selector 订阅粒度）→ 纯函数状态变换 `state × action → state'` + 显式变更通知；(c) N2/INV-4 落地——写观察者注册表（调试/审计用）→ 宿主显式注入的 observer 接口（per-instance vs 跨实例共享注册表的裁决，即 WI13 §7 R-5 开放问题）；(d) 与 WI13 ABI 的对接——状态下行（render 快照）与事件上行（dispatch）在变换管线中的位置，及 selector 等价性（React 订阅粒度不回退）。

## 2. 约束与不变量

1. **INV-S1 序列确定性**：同一初始 state + 同一 action 序列必得同一最终 state 与同一通知序列（`apply` 无 IO、无全局可变状态、无时间/随机源）。可验证：重放测试（§6 A-1）。
2. **INV-S2 通知粒度等价**：写通知按域（form/page/surface/scope）+ 路径集发出；写相同值（值相等）不发通知、不推进 revision——对齐 TS 侧 `Object.is` 短路（`store-backed-scope-adapter.ts` 第 82–85 行 `if (Object.is(oldValue, value)) return` [V]）与 `surface-store.ts` 第 77–80 行 `setUncontrolledOpen` 的等值守卫 [V]。宿主 selector 订阅粒度不得回退（§6 A-3）。
3. **INV-S3 显式 observer 注入（INV-4 落地）**：kernel 侧零全局可变注册表；写观察者（`StoreWriteObserver`，对齐 `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/stability.ts` 第 15–37 行的 `StoreWriteObserverEvent { runtimeId?, commitId?, scopeId?, revision, snapshot, change { paths, kind, ... } }` [V]）由宿主在实例初始化时注入。观察者只做旁路审计（debug/audit），不参与状态收敛——对齐 TS 侧 `notifyStoreWriteObservers` 在空注册表时直接返回（`scope-store.ts` 第 47–49 行 [V]）。
4. **INV-S4 域隔离**：一个域的写入只推进该域的 revision；跨域不隐式连带。对齐现状：`scope-store.ts` 第 143–154 行 subscribe 以快照引用相等过滤空更新 [V]；四类 store 本就是四个独立 zustand store，生命周期不同（form 挂 form owner、scope 挂 runtime 实例、surface 独立、page 独立）。
5. **INV-S5 提交序号单调**：`commitSeq`/`commitId` 全局单调递增（对齐 `scope-store.ts` 第 25 行 `commitSeq = 0` 初始化、第 59 行 `++registry.commitSeq` [V]）；MoonBit 侧 per-instance 单调，跨实例唯一性由宿主注入的 `runtimeId` 前缀保证（§4 裁决）。
6. **INV-S6 只读投影不可写**：投影/owner 派生 store 的 `setSnapshot` 必须显式报错（对齐 `projected-scope-store.ts` 第 44–46 行 `throw` [V]），变换 API 面上不出现可写旁路。
7. **INV-S7 N1 边界登记（交叉 WI14/WI15/WI16）**：状态树叶子值的类型在 ABI/内核边界处是动态值（TS 侧 `createFormStore(initialValues: Record<string, any>)`、`getSnapshot(): Record<string, any>` 全程 `any/unknown`，盘点 N1）。本 WI 只把叶子值抽象为 `Value` 占位枚举（对齐 WI8 `Value` 最小子集，见 §5）；`unknown/any` 万能值与 `ValueAdapter` 的深度统一建模（统一 `Value` enum 还是保留 adapter 函数族）**归 WI15**（`03-ts-types.md`）裁决，WI16 公式求值返回值随之对齐。本 WI 的状态树结构、变换与通知设计对叶子类型保持参数化，N1 裁决不推翻本方案骨架。

## 3. 候选方案（含否决理由）

统计口径（review 采纳：显式文件范围、可复现）：`cd /Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src && for f in form-store.ts form-store-owned.ts form-store-summary.ts form-store-value-diff.ts form-store-commit-diagnostics.ts form-store-diagnostics-bridge.ts page-store.ts surface-store.ts scope-store.ts projected-scope-store.ts store-backed-scope-adapter.ts; do printf "%s %s\n" "$f" "$(grep -c 'setState(' $f)"; done` → form-store 7、page-store 3、surface-store 7、scope-store 2、其余 7 文件 0，**合计 19 处 `setState` 写入点** [V]；`.subscribe(` 订阅挂接 6 处（form-store/form-store-owned/page-store/surface-store/scope-store/projected-scope-store 各 1）[V]；`notifyStoreWriteObservers` 触发点 3 处（`scope-store.ts` 第 136 行、`store-backed-scope-adapter.ts` 第 47/96 行）[V]。全部写入点走「读旧 state → 构造新分片对象 → `setState` 整片替换」，无一处就地改（zustand vanilla 语义即不可变整片替换）[S]。

### 候选 A：单棵不可变树 + 路径更新（类 redux）

思路：kernel 维护一棵全量状态树（所有域合一），`apply(tree, action)` 按路径写入返回新树；通知由树 diff 产出。

- 优点：单一变换函数、时间旅行/重放天然支持、通知可统一由树 diff 计算。
- 缺点（否决理由）：**MoonBit 无内建持久化数据结构**——`Map` 是可变引用语义（[../../02-language/mutability-views-collections.md](../../02-language/mutability-views-collections.md) §3：`Map[K, V]` 可变，保持插入顺序 [V]），路径更新的结构共享需自实现 HAMT/不可变树，工作量与出错面大；且四个域生命周期不同（INV-S4），单树把 revision/通知粒度压平，要么整树版本号（通知粒度回退，违反 INV-S2），要么每域再挂 revision（等于分域结构套单树壳，纯增复杂度）。**否决：效率 + 优雅性。**[V]（构造依据见 guide；无内建持久化 Map 为 guide 记载事实）

### 候选 B：分域不可变快照 struct + 显式通知（类 zustand 直译升级，推荐，见 §4）

思路：`StateTree` 是含四个域分片（`DomainState { data : Map[String, Value], revision : Int }`）+ `commit_seq` 的不可变 struct；`apply(state, action) -> (state', notifications)` 纯变换；写入点照抄 TS 侧 19 处 `setState` 的「整片替换」语义（构造新 `Map` 副本），通知显式返回并由注入的观察者消费。

- 优点：与 flux 现状同构（四个独立 store ↔ 四个域分片），19 处写入点可逐条机械映射 [V]；不可变 struct + 值语义 `Eq`（`#derive(Eq)`）直接支撑 INV-S1 重放确定性；域内 revision 天然给出 selector 订阅粒度；`Map.copy()`（浅复制写）在域数据规模（单 form/scope 字段量级）下开销可接受。
- 缺点：整片 `Map.copy()` 是 O(n) 复制，大域下劣于持久化结构；`Value` 叶子深比较依赖叶子 `Eq`（接 INV-S7，归 WI15 定型）。
- 结论：**推荐**，最小样例四后端实测通过（§5）。[V]

### 候选 C：事件溯源（action log 重放）为主状态载体

思路：kernel 只存 action log，状态由 `replay(log)` 按需推导；快照即「log 前缀 + 定期 checkpoint」。

- 优点：确定性/审计极强，天然契合差分测试。
- 缺点（否决理由）：**内存无界 + 读取路径全量重放**——flux 的读路径是高频同步订阅（`useScopeSelector` 每次 render 都 `getSnapshot()`，hooks.ts 第 122–125 行 [V]），重放推导不可接受；log 裁剪策略又引入新复杂度。**否决：作为主状态载体效率不可行；但其「同 action 序列同状态」性质被 §5 内联测试采纳为验收机制（INV-S1 的测试形式即重放）。**[S]

### selector 粒度策略（随推荐方案确定）

粒度分两层：kernel 层按「域 revision + 变更路径集」发通知（`Notification { domain, paths, revision, commit_id }`）；宿主层（React/TS，不迁移）保留 fork 的 `useSyncExternalStoreWithSelector`，以「域 revision 变化 → 重算 selector → `equalityFn` 引用/值比较 → 决定重渲」复刻现有粒度。kernel 不做 selector 求值（selector 函数是宿主闭包，无法跨界），等价性判据是「同一 action 序列下，受影响域集合与路径集逐项一致」（§6 A-3）。

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐候选 B：分域不可变快照 + 纯变换 `apply` + 显式通知 + per-instance 注入观察者**，对接 WI13 ABI（`kernel_set`/`kernel_dispatch` 即变换入口，`kernel_render` 即下行快照读取）。

- **可行性**：所用构造全部为 guide 记载能力——不可变 struct + `#derive(Eq, Debug)`（mutability-views-collections §1、generics-traits §4）、`Map` 引用语义 + `copy()` 浅复制写（§3）、`pub(open) trait` + `impl Trait for T with method`（generics-traits §3）、trait 对象 `o as &StoreWriteObserver`（§3）。本 WI scratch 包 `moon check --deny-warn` 0 告警、`moon test --target all` 四后端全绿（§5）。[V] 每条不变量可机械验证（INV-S1↔A-1、INV-S2↔A-3、INV-S3↔A-5）。
- **优雅**：与 flux 概念一一对应——四类 store ↔ 四个域分片、`setIn`（`page-store.ts` 第 23 行 [V]）↔ `Map` 键写入、`revision`/`commitSeq` ↔ `DomainState.revision`/`StateTree.commit_seq`、`notifyStoreWriteObservers` ↔ 注入观察者的 `on_write` 回调；TS 侧 19 处 `setState` 写入点逐条可机械翻译为 `Action` 构造器 + `apply` 调用。
- **效率**：每次写入 O(域大小) 浅复制（`Map.copy()`），无 HAMT 实现成本；通知只在值变化时产生（INV-S2 短路），热路径（每键入一次）通知量与变更量成正比；观察者为空时通知路径近乎零成本（对齐 TS 侧空注册表早退）。
- **取舍**：优雅让位于确定性——放弃 zustand 的「listener 隐式推送」改为「变换返回通知 + 调用方显式分发」，调用方多一层组合（`apply_with_observers`），换来 INV-S1 的可重放性与四后端一致。

### 变换函数签名约定

```moonbit
// 纯变换：state × action → state' + notifications（通知为返回值，不由 kernel 内部推送）
pub fn apply(self : StateTree, action : Action) -> (StateTree, Array[Notification])

// 组合面：变换 + 按注入观察者显式分发（替代 globalThis 注册表的 notifyStoreWriteObservers）
pub fn apply_with_observers(self : StateTree, action : Action, observers : ObserverSet) -> StateTree
```

`Action` 枚举最小面：`SetValue(path, value)` / `RemoveValue(path)` / `Refresh(domain)`（对齐 `page-store.ts` `refresh()` 的 refreshTick 语义 [V]）；域由路径前缀（`form.`/`page.`/`surface.`/`scope.`）推断，与 TS 侧按路径写入（`setIn(state.data, path, value)`）同构。

### Observer 注入接口草案（INV-S3 落地 + WI13 R-5 裁决）

```moonbit
pub(open) trait StoreWriteObserver {
  on_write(Self, Notification) -> Unit   // 对齐 TS StoreWriteObserver.onWrite(event)（stability.ts 第 35-37 行）
}
pub(all) struct ObserverSet { observers : Array[&StoreWriteObserver] }  // 宿主构造、宿主持有
```

**R-5 裁决：per-instance 注入为缺省，跨实例共享降级为宿主组合语义。**kernel 实例只接受初始化时注入的 `ObserverSet`；「同一宿主页面加载多份模块副本必须共享注册表」的 TS 动机（scope-store.ts 第 3–4 行注释 [V]）在 MoonBit 侧改由宿主表达——宿主可以对多个 kernel 实例注入同一个 `ObserverSet` 实例（§5 测试 4 实测），kernel 内无任何全局状态。`commitSeq` per-instance 单调（INV-S5），跨实例唯一性由宿主注入 `runtimeId` 并在 `commit_id`/事件载荷中携带（对齐 TS 侧 `runtimeId` 已在 observer 事件里 [V]）；若未来出现「宿主无法统一注入」的场景，升级路径是宿主级单例 registry 包装（注入接口不变，无返工）。

### 与 WI13 ABI 的对接

- **事件上行**：`kernel_dispatch(handle, eventJson)` 在 kernel 内翻译为 `Action`，走 `apply` 管线；返回 commitSeq（WI13 ABI 草案 [V]）。变换产生的 `notifications` 供 kernel 内部推进订阅计数，`StoreWriteObserver` 旁路审计在 `apply_with_observers` 的分发点触发。
- **状态下行**：`kernel_render(handle)` 读当前 `StateTree` 快照产命令描述；React 订阅层（fork，不迁移）以「域 revision 变化」作为 `getSnapshot()` 重算触发器，粒度不回退（§3 selector 策略）。
- **不变式**：kernel 侧仍零全局可变状态（INV-4），`ObserverSet` 是实例私有注入面，与 WI13 句柄表同级。

## 5. MoonBit 代码（`[V]`，样例已验证）

最小状态模型样例：`examples/prototypes/porting_verify/state_model/`（2026-12-26 已迁移入库）（独立 moon 包，自有 `moon.mod`/空 `moon.pkg`，不并入根 workspace；`_tmp/` 为 gitignore 目录，样例不进交付树）。核心骨架（`state_model.mbt`，完整 253 行以 scratch 为准）：

```moonbit
/// 状态树：分域不可变快照（候选 B）
#derive(Eq, Debug)
pub(all) struct DomainState {
  data : Map[String, Value]   // 不可变纪律：apply 只带新 Map，不就地改
  revision : Int              // 域内修订号（对齐 scope-store revision）
}

#derive(Eq, Debug)
pub(all) struct StateTree {
  form : DomainState
  page : DomainState
  surface : DomainState
  scope : DomainState
  commit_seq : Int            // 对齐 StoreWriteObserverRegistry.commitSeq
}

/// INV-4：写观察者接口——宿主显式注入，kernel 零全局注册表
pub(open) trait StoreWriteObserver {
  on_write(Self, Notification) -> Unit
}

/// 纯状态变换：state × action → state' + notifications
pub fn apply(self : StateTree, action : Action) -> (StateTree, Array[Notification])

/// 组合面：变换 + 按注入观察者显式分发
pub fn apply_with_observers(self : StateTree, action : Action, observers : ObserverSet) -> StateTree
```

`apply` 的关键语义：写相同值（`prev.data.get(path) == Some(v)`）直接返回原 state 与空通知（INV-S2）；写变化值返回「该域新分片（revision+1）+ 单条 Notification（domain/paths/revision/commit_id）」。`Value` 为 WI8 最小子集占位（`VNull/VBool/VInt/VStr`），叶子类型深度建模归 WI15（INV-S7）。

**实测记录**（2026-12-23，moon 0.1.20261207）：

| 命令 | 结果 |
| --- | --- |
| `moon check --deny-warn -p examples/prototypes/porting_verify/state_model` | exit 0，0 warnings 0 errors |
| `moon test --target all -p examples/prototypes/porting_verify/state_model` | exit 0；wasm 4/4、wasm-gc 4/4、js 4/4、native 4/4，四后端全绿 |

内联测试 4 条：① 同一 action 序列两次重放 state 与通知序列全等（INV-S1）；② form 写入不推进 page/scope revision 且只发 1 条 form 域通知（INV-S2/INV-S4）；③ 写相同值零通知、state 恒等（INV-S2 短路）；④ 同一 `ObserverSet` 注入两个独立 `StateTree` 变换，两条通知均到达（INV-S3，per-instance 注入 + 宿主共享组合）。

根工作区复跑：`moon check --deny-warn` 与 `moon test --target all` 均仍绿（见 §6 命令表）。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/state_model` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/state_model` → 四后端各 4/4，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

| # | 验收标准 | 可执行判据 |
| --- | --- | --- |
| A-1 | 序列确定性（INV-S1）：同一 action 序列重放 N 次，最终 state 与通知序列逐项全等 | `(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/state_model && moon test`（测试 ①）已通过；正式移植时同一向量入 kernel 包测试 |
| A-2 | 四后端一致：变换语义在 wasm/wasm-gc/js/native 无分支 | `moon test --target all -p examples/prototypes/porting_verify/state_model` exit 0，四后端测试数一致（当前 4/4 ×4）[V] |
| A-3 | selector 等价粒度（INV-S2）：对现有 store 测试向量，MoonBit 通知的受影响域集合与路径集逐项等价于 TS 侧 `setState` 触发的订阅更新 | 移植期以 `form-store` 相关 Vitest 向量（如 `packages/flux-runtime/src/*.test.ts` 中的 fieldState 更新断言）为 golden，逐向量核对「域 + paths」集合（[V] 现状以 §5 测试 ②③ 为最小等价证据） |
| A-4 | 19 处 `setState` 写入点全量映射：每个写入点有对应 `Action` 构造器与 `apply` 分支，无遗漏 | 移植期 checklist：按 §3 统计口径重跑 grep 计数，与 `Action` 分支表逐行对账 |
| A-5 | observer 注入行为等价（INV-S3）：注入观察者收到的事件序列与 TS 全局注册表（`__NOP_FLUX_STORE_WRITE_REGISTRY__`）语义一致（domain/paths/revision/commit_id/runtimeId 对齐 `StoreWriteObserverEvent`） | §5 测试 ④ [V] 为最小证据；正式移植时以 `stability.ts` 事件字段表为 golden 差分 |
| A-6 | 根工作区不被 scratch 污染 | `cd <worktree-root> && moon check --deny-warn && moon test --target all` exit 0（本次复跑通过）[V] |

### 原型归置裁决（双分支写死）

- **分支一（推荐）**：建议 roadmap M6 增补「状态差分原型 WI」（如 `examples/prototypes/state_diff/`，deps: WI14/WI15）：把 A-3 的 selector 等价对照从「最小通知粒度样例」升级为「全量 TS store 测试向量 → 通知序列 golden 差分」，覆盖 `form-store-owned` 派生视图与 `projected-scope-store` 只读投影两类复合 store。
- **分支二（若不增补）**：状态差分验证推迟至 **WI17 测试基线合流**——WI17 迁移 Vitest 向量进 `moon test` golden 时，把 A-3/A-5 的差分清单并入其验收标准（`05-test-migration.md` §6），本 WI 的 §5 scratch 保持为最小可运行验证；此分支下 A-3 的「全量向量」覆盖自动由 WI17 兜底，不留 as-needed 残留。

## 7. 风险与未决点

- **R-1 N1 叶子值建模交叉（WI14/WI15/WI16）**：状态树叶子当前为 `Value` 最小子集占位（INV-S7）；WI15 若裁决「统一 `Value` enum」则叶子直接换型（结构不变、无返工），若裁决「保留 adapter 函数族」则 `Value` 需扩为携带未适配原始值的变体。影响：`Notification` 载荷不变，仅叶子比较（INV-S2 的 `==`）随叶子 `Eq` 语义调整。观察：WI15 文档 `03-ts-types.md` 落地时复核本节。
- **R-2 `Map.copy()` 复制开销**：候选 B 的写入是 O(域大小) 浅复制；form/scope 域字段数在千级以内可接受，万级（大数组表单）需换持久化结构或分桶。影响：热路径吞吐。观察：分支一原型落地时以 A-4 向量规模做基准。
- **R-3 `Map` 结构相等依赖**：`#derive(Eq)` 对 `Map` 字段依赖 core 的 `Map : Eq` 实例（当前实测可用 [V]）；若上游 core 变更其比较语义（顺序敏感/不敏感），INV-S1 测试结论需复跑。观察：guide/依赖升级后重跑 `moon test --target all`。
- **R-4 订阅调度归宿主**：React 19 批调度（fork 的 `useSyncExternalStoreWithSelector` + `useMemo` 订阅闭包，hooks.ts 第 115–133 行 [V]）不迁移、不建模；kernel 通知粒度若与宿主调度假设错位（如同 tick 多域通知的合并顺序），表现为多余重渲而非状态错误。观察：宿主绑定层（WI13 候选 E js 直译）联调时以 React Profiler 抽查。
- **R-5 跨实例 commitSeq 唯一性**：per-instance 单调已锁定，跨实例唯一依赖宿主注入 `runtimeId` 前缀；宿主不注入时两个实例可产出相同 `commit_id` 字符串。影响：仅审计侧 id 撞名，不影响状态收敛。观察：宿主绑定层初始化 checklist 强制 `runtimeId`（与 TS 侧 `createScopeStore(initialData, { runtimeId })` 同要求 [V]）。

## 8. 证据

语料根：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读；未引用任何 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/` 副本）。

1. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/form-store.ts` —— `import { createStore } from 'zustand/vanilla'`（第 1 行）；带行号变换调用点：**第 332–341 行** `addSummaryDelta(currentState.summary, diffSummaryCounters(existing, next))` 后 `store.setState({ fieldStates: ..., summary: nextSummary })`（summary 增量 + 整片替换的典型变换）；另第 384/393/418/426/433 行共 7 处 `setState` [V]
2. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/page-store.ts` —— 第 23 行 `store.setState({ data: setIn(state.data, path, value) })`（`setIn` 路径写入）、第 27 行 `refreshTick` 递增；`zustand/vanilla` import（第 1 行）[V]
3. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts` —— 第 16 行 `STORE_WRITE_REGISTRY_KEY`、第 19–27 行 `globalThis` 注册表、第 30–43 行 `registerStoreWriteObserver`、第 45–66 行 `notifyStoreWriteObservers`（含 `commitId = c-<++commitSeq>`）、第 130–136 行 `setSnapshot` 后通知、第 143–154 行快照引用相等过滤的 subscribe [V]
4. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/surface-store.ts` —— 7 处 `setState`（第 19/26/32/44/54/63/81 行，push/upsert/remove/setUncontrolledOpen 整片替换）；第 77–80 行等值守卫 [V]
5. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/hooks.ts` —— 第 96–99 行 `useScopeSelector<T, S>(selector, equalityFn = Object.is, options?)`、第 49 行 import fork、第 131–134 行 `useSyncExternalStoreWithSelector(subscribe, getSnapshot, getSnapshot, ...)` [V]
6. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/use-sync-external-store-with-selector.ts` —— 仓内 fork 实存（`ls` 核验），第 96 行 `subscribe: (listener: () => void) => () => void` 订阅契约 [V]
7. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/store-backed-scope-adapter.ts` —— 第 47/96 行 `notifyStoreWriteObservers` 触发点、第 82–85 行 `Object.is` 等值短路 [V]
8. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/projected-scope-store.ts` —— 第 44–46 行只读投影 `setSnapshot` 抛错、第 52–53 行 subscribe 透传 [V]
9. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/stability.ts` —— 第 15–37 行 `StoreWriteObserverEvent`/`StoreWriteObserver` 契约 [V]
10. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/form-store-owned.ts` —— 第 20 行 `WeakMap<FormStoreApi, { baseStore, ownerId }>` owner 派生视图、第 149 行 `createOwnedFormStore` [V]
11. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/form-store-summary.ts` —— 第 24 行 `diffSummaryCounters`、第 40–49 行 `addSummaryDelta`（五计数器增量）[V]
12. 本仓库 scratch：`examples/prototypes/porting_verify/state_model/`（2026-12-26 已迁移入库）（`state_model.mbt` 状态树 + `apply` 纯变换 + `StoreWriteObserver` trait + 4 条内联测试；`moon check --deny-warn` exit 0；`moon test --target all` 四后端各 4/4 通过）
13. 姊妹文档：[01-kernel-ui-split.md](01-kernel-ui-split.md)（INV-4 边界 + WI13 R-5 开放问题）、[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Value`）、[00-inventory.md](00-inventory.md)（D2 + N1 + N2）
