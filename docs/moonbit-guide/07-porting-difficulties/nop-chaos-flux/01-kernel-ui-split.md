# Kernel/UI 分层与 wasm 互操作：MoonBit kernel + TS renderer 边界

> 源项目：flux · 影响面：kernel（flux-core / flux-formula / flux-compiler / flux-action-core / flux-runtime）与 UI（flux-react / flux-renderers-*）的分层边界与 wasm ABI · 证据：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证）
> 状态：方案（样例已验证）
> 对应 WI：M3-WI13 · 对应盘点：[00-inventory.md](00-inventory.md) D1（严重度=高，≈P0）· 语言构造依据：[../../03-engineering/ffi-and-backends.md](../../03-engineering/ffi-and-backends.md)、[../../04-porting/ts-react-to-moonbit.md](../../04-porting/ts-react-to-moonbit.md) · Value 建模衔接：[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8）

## 1. 问题

flux 的「编译/运行时内核」与「React 渲染层」在 TS 仓库里靠包依赖方向物理分层：`flux-core` 全目录零 `from 'react'`（盘点 D1 实测 `grep -rln "from 'react'" packages/flux-core/src` 为空 [V]），以类型 + 纯函数导出契约；`flux-react` 经仓内 fork 的 `useSyncExternalStoreWithSelector`（[00-inventory.md](00-inventory.md) D1）订阅 zustand vanilla store 并按 selector 最小化重渲。这套分层在 TS 里是「同语言、编译器兜底」的：契约类型（`RendererRuntime`、`SchemaInput`、`ValidationTrigger` 等）跨包直接 import，漂移由 `capability-contract-drift.ts` 的契约测试与 tsc 共同拦截。

移植到 MoonBit 时若 kernel 编译为 wasm，「同语言编译期检查」的边界变成「跨语言 ABI」：flux-core 的导出面（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/index.ts` 239 行、66 条 `export` 语句 [V]）要收敛成显式函数清单；`RendererComponentProps` 五通道（`props/meta/regions/events/helpers`）里 kernel 供给的部分要变成序列化载荷；渲染器契约漂移检测失去编译器兜底，必须改为 ABI 快照差分。同时消费面巨大：全仓 `from '@nop-chaos/flux-core'` import 语句 2512 处、含测试的 src 文件 1479 个、非测试 src 文件 801 个（§8 统计口径 [V]），ABI 一旦定型极难返工。

要回答四个子问题：(a) 分层切分线——flux-core（及 formula/compiler/action-core/runtime 的纯逻辑部分）里哪些进 MoonBit kernel、渲染订阅哪些留 TS；(b) wasm ABI——导出面用扁平函数 + 序列化边界还是句柄表，字符串/`Value` 如何跨界（接 WI8 `Value` 方案）；(c) TS 侧绑定层——手写还是代码生成，事件上行/状态下行通道怎么设计；(d) 契约测试——kernel 语义等价用什么差分策略证明（衔接 WI17 测试迁移）。

## 2. 约束与不变量

1. **INV-1 渲染语义等价**：同一 schema + 同一事件序列，MoonBit kernel 产出的状态序列与渲染命令序列和现 TS 实现逐项等价（差分可比，命令序列有确定性文本形式）。
2. **INV-2 ABI 稳定性**：kernel 升级（公式语义修复、编译器优化）不得破坏 renderer——导出函数签名与载荷 schema 变更必须被机械检测（§6 A-3），带版本号。
3. **INV-3 跨界拷贝可控**：状态快照/渲染命令跨 ABI 边界一次序列化往返（无逐字段多次跨界调用），热路径（字段输入 → commit → 命令下发）每次交互 O(1) 次跨界调用。
4. **INV-4 无宿主全局可变注册表**：盘点 N2 结论 [V]——TS 侧 scope-store 把跨模块副本共享的写观察者注册表挂在 `globalThis`（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts`（第 16 行 `STORE_WRITE_REGISTRY_KEY = '__NOP_FLUX_STORE_WRITE_REGISTRY__'`，第 19–27 行经 `globalThis` 读写）。wasm kernel 不能依赖宿主全局可变注册表：注册表必须由宿主在 kernel 初始化时**显式注入**（实例级 handle 或回调接口），kernel 侧零全局可变状态；多实例（同页嵌两个 flux 应用）语义由注入的实例归属保证。详细的状态模型归 WI14（`02-state-model.md`，M3-WI14，见 [../index.md](../index.md) §3 映射表）展开，本节只锁定「不可入 wasm kernel、需显式注入」这条边界。
5. **INV-5 契约类型显式化**：schema/renderer 契约的 union/optional/派生类型（`ValidationTrigger`、`SchemaDefRule = Omit<SlotRule,'kind'> & {...}` 等，盘点 D3）在 ABI 载荷层用显式可校验编码（JSON schema 化 + kernel 侧 enum），不依赖 TS structural 兼容。
6. **INV-6 错误与缺失显式跨界**：kernel 侧错误（公式未填充 scope、非法路径）与「缺失」二态经 ABI 返回显式标记（错误码 / `null`+`error` 通道），不隐式 `undefined` 传播（对齐 WI8 INV-7/INV-9 的显式化口径）。
7. **INV-7 四后端语义一致**：kernel 逻辑在 wasm/wasm-gc/js/native 四后端行为一致（`moon test --target all`），ABI 序列化边界以外无后端分支逻辑。
8. **INV-8 渲染订阅留在宿主**：selector 级最小重渲、React 19 `useSyncExternalStore` 语义（盘点 D2）不进 kernel——kernel 只供状态快照与变更通知，订阅/调度由 TS 宿主保留。

## 3. 候选方案（含否决理由）

### 候选 A：全 kernel 化（UI 渲染也进 wasm）

思路：渲染订阅、虚拟 DOM diff、renderer 组件树全部进 MoonBit wasm，TS 侧只剩宿主挂载点。

- 优点：单一语言、单一运行时，语义面全部可差分。
- 缺点（否决理由）：**DOM 交互与 React 生态无法随行**——flux-renderers-* 是 React 19 组件（AGENTS 语料实测：renderer 直接消费 hooks/UI 组件库），把组件树搬进 wasm 等于自建渲染器生态；盘点 D2 的 `useSyncExternalStoreWithSelector` 订阅语义（仓内 fork，`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/use-sync-external-store-with-selector.ts`）依赖 React 调度，无法在 wasm 内复现；工作量为其余 WI 总和的数倍。**否决：技术不可行 + 生态缺失。** [S]

### 候选 B：纯 TS 保留（kernel 不移植）

思路：flux kernel 留 TS，MoonBit 只移植 nop 平台侧，flux 以 wasm 之外的形态长期共存。

- 优点：零移植成本，语义天然等价。
- 缺点（否决理由）：**放弃单语言 kernel 的目标本身**——roadmap 的移植目标（M3-WI13 立项动机）是 kernel 与平台层统一到 MoonBit（与 WI8 `Value`、WI16 公式管线共享一套值模型与错误模型）；纯 TS 保留意味着公式求值（盘点 D4，`evaluateAst` 返回 `unknown`）与平台 EQL 双实现长期漂移。**否决：与移植目标直接冲突；可作为迁移期的对照基线保留（§6 差分测试的 TS 参考实现）。** [S]

### 候选 C：分层 kernel——schema + 公式 + 动作引擎进 MoonBit，渲染订阅留 TS（推荐，见 §4）

思路：flux-core 的契约/编译面与 flux-formula/flux-compiler/flux-action-core 的纯逻辑（schema 编译、公式求值、动作分派、状态变换）移植为 MoonBit kernel；React 订阅、组件渲染、DOM 交互留 TS。kernel 经显式 wasm ABI 供「render 输出描述 + 事件处理」。

- 优点：与盘点 D1 的物理分层（flux-core 零 React 依赖）同构，切分线有现成代码边界背书 [V]；kernel 面是纯函数逻辑，可四后端差分（INV-7）；UI 侧保留 React 生态（候选 A 的否决理由消解）。
- 缺点：契约面大（801 个非测试 src 文件 import flux-core [V]），ABI 收敛与绑定层是实打实的工作量；契约漂移检测要跨语言重建。
- 结论：**推荐**，最小样例四后端实测通过（见 §5）。[V]

### 候选 D：事件溯源式接口——kernel 为纯函数 `render(input) -> commands`

思路：kernel 不持有内部状态，宿主每次传「schema + 全量状态 + 事件批次」，kernel 返回命令序列；状态所有权全在宿主。

- 优点：kernel 无状态 → 无句柄表、无 N2 注册表问题（天然满足 INV-4）、ABI 无生命周期；差分测试最简单（纯函数）。
- 缺点（否决理由）：**全量状态每事件跨界拷贝**，违反 INV-3——表单场景每键入一次传整个 data 快照，大 schema（盘点 D1「渲染层契约面大」）下序列化开销数量级劣化；且 kernel 内部的 commitSeq/summary 增量维护（盘点 D2）本来就需要 kernel 侧状态。
- 结论：**不整体采用，但接口形态被候选 C 吸收**——kernel 对宿主的下行输出统一为「渲染命令描述」（确定性可差分，§4 ABI 表 `kernel_render`），上行统一为「事件批次」；状态留在 kernel 实例内，句柄生命周期由显式 create/free 管理。[S]

### 候选 E：后端通道选择——js 后端直译为过渡通道（并入推荐方案）

思路：kernel 源码单一，先以 js 后端（`moon build --target js`）直接产 JS 模块供 TS 宿主 import（零序列化边界），wasm ABI 作为第二阶段目标。

- 优点：js 后端消除 ABI 序列化边界，过渡期差分最直接；`moon test --target all` 保证 js 与 wasm 语义一致（INV-7），切换不返工源码。
- 缺点：js 后端产物与 MoonBit 运行时耦合（产物体积、宿主加载方式与 wasm 不同）；wasm 的平台无关性（非浏览器宿主复用）推迟。
- 结论：**采纳为迁移路径**（§4 迁移分两步），不作为独立候选否决。[V]（js 后端编译实测见 §5）

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐候选 C（分层 kernel）+ 候选 D 的接口形态 + 候选 E 的迁移路径**：schema 编译/公式求值/动作引擎/状态变换进 MoonBit kernel；React 渲染订阅留 TS；kernel 对宿主只暴露「扁平导出函数 + 句柄表 + JSON 序列化边界」的 ABI；事件上行（`kernel_dispatch`）/状态下行（`kernel_render` 命令描述）单向通道。

- **可行性**：所用构造全部为 guide 记载能力——`#export_name` 导出（ffi-and-backends §5）、句柄表用 `Array` 槽位（§2 外部类型边界）、字符串经序列化边界传 `String`（UTF-16，见 §7 R-2）；本 WI scratch 包 `moon check --deny-warn` 0 告警、`moon test --target all` 四后端全绿（见 §5）。[V] 每条不变量可机械验证（INV-1↔A-1、INV-2↔A-3、INV-3↔A-4、INV-4↔A-5）。
- **优雅**：TS 侧「flux-core 同语言 import」映射为「kernel_handle + 扁平函数」，`getIn/setIn`（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/index.ts` 第 44–50 行导出的 path 工具族 [V]）映射为 `kernel_get/kernel_set`，`commitSeq`（scope-store）映射为 `kernel_dispatch` 返回值——概念一一对应，renderer 侧开发者不需要新模型；kernel 侧零全局可变状态（N2 教训内化，INV-4），句柄表是实例私有 ABI 设施而非宿主全局注册表。
- **效率**：每次交互固定 2 次跨界调用（dispatch + render），载荷一次 JSON 往返（INV-3）；命令序列只含变化字段（kernel 内部 diff），拷贝量与变更量成正比而非状态量；句柄表 `Array` 槽位 O(1)。
- **取舍**：优雅让位于可控性——不做完整类型面 ABI（801 文件的消费面逐符号导出不现实），只冻结最小核心面（下表），长尾类型消费留 TS 侧（WI15 处理契约类型映射）。

### ABI 草案（导出函数清单）

| 导出名 | 签名（序列化边界形态） | 语义 | 对应 TS 面 |
| --- | --- | --- | --- |
| `kernel_new` | `() -> i32` | 建实例，返回句柄 | `createRendererRuntime`（runtime-factory）的最小化 |
| `kernel_load_schema` | `(i32 handle, string json) -> i32` | 注入 schema，返回编译诊断码 | schema-compiler 编译面 |
| `kernel_get` | `(i32, string path) -> string` | 读值（Value 文本编码） | `getIn(scope, path)` |
| `kernel_set` | `(i32, string path, string json) -> i32` | 写值，返回 commitSeq | `setIn` + scope commit |
| `kernel_dispatch` | `(i32, string eventJson) -> i32` | 事件上行，返回 commitSeq | action 分派 + 表单提交 |
| `kernel_render` | `(i32) -> string` | 状态下行：渲染命令描述（JSON） | 渲染器消费的 resolved props |
| `kernel_free` | `(i32) -> ()` | 释放句柄 | runtime dispose |
| `kernel_abi_version` | `() -> i32` | ABI 版本（INV-2 检测锚点） | （TS 侧无对应，新增） |

### 数据编码表（序列化边界）

| 数据类别 | ABI 形态 | kernel 侧表示 | 编码规则 |
| --- | --- | --- | --- |
| 句柄 | `i32` | `KernelState` 槽位索引 | 实例私有表，`kernel_free` 后复用；无效句柄返回 `-1`/`<invalid-handle>` |
| 路径 | `string` | `String`（UTF-16） | 点分路径，与 flux `parsePath` 同语法 |
| 动态值 | `string`（JSON） | WI8 `Value` enum | `null`/`true`/`false`/十进制数（超 2^53 走文本 repr，WI8 INV-5）/字符串；长整型精度规则沿用 WI8 |
| 事件 | `string`（JSON） | `{ path, type, value }` | type ∈ `change/blur/submit/click`（对齐 `ValidationTrigger`，[盘点 D3](00-inventory.md)） |
| 渲染命令 | `string`（JSON 数组） | `Array[RenderCommand]` | `set_text/set_hidden/set_visible` 等确定性标签序列（差分比较对象，INV-1） |
| 错误 | 诊断码 + 载荷内 `error` 字段 | `Result`/`Option` 显式化 | 错误码表随 ABI 版本冻结（INV-2/INV-6） |

### TS 绑定层与迁移路径

- 绑定层**手写**、不做全表面代码生成：801 个非测试消费文件 [V] 里绝大多数只消费类型与少数工具函数（WI15 处理类型映射），真正的 ABI 消费点收敛为一个手写 `flux-kernel-host.ts`（实现与现 TS kernel 相同的 `RendererRuntime` 子集接口），renderer 代码不感知 ABI。代码生成被否决的理由：导出面 66 条 export 语句中类型导出占比过半，生成器要处理 TS→MoonBit 类型翻译本身（WI15 未完成前不可行），收益不抵复杂度。[S]
- 通道设计：**事件上行** = 宿主把 UI 事件序列化为 event JSON 调 `kernel_dispatch`；**状态下行** = kernel 返回 commitSeq（宿主据此触发订阅通知）+ 宿主按需调 `kernel_render` 取命令描述。`globalThis` 写观察者注册表（N2）在绑定层改为宿主持有的 registry 实例，经 kernel 初始化注入（详细归 WI14）。
- 迁移分两步（候选 E）：先 js 后端直译（零序列化边界，差分最直接）→ 语义等价锁定后切 wasm ABI（同一 MoonBit 源，`moon test --target all` 保证两通道一致，INV-7）。

## 5. MoonBit 代码（`[V]`，样例已验证）

最小 kernel 接口样例：`examples/prototypes/porting_verify/kernel_ui/`（2026-12-26 已迁移入库）（独立 moon 包，自有 `moon.mod`/`moon.pkg`，不并入根 workspace；`_tmp/` 为 gitignore 目录，样例不进交付树）。

核心骨架（`kernel.mbt`）：

```moonbit
/// 动态值（对齐 WI8 Value 方案的最小子集）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int)
  VStr(String)
}

/// kernel 内部状态：字段表 + 数据快照 + 事件序号（对应 commitSeq）
pub struct KernelState {
  fields : Array[FieldSchema]
  data : Map[String, Value]
  mut commit_seq : Int
}

/// 事件上行：状态变换 + 提交，返回 commitSeq
pub fn kernel_dispatch(state : KernelState, path : String, value : Value) -> Int

/// 状态下行：按当前状态产出渲染命令描述（差分验证的比较对象）
pub fn kernel_render(state : KernelState) -> Array[RenderCommand]
```

ABI 层（`abi.mbt`，`moon.pkg` 声明 `pkgtype(kind: "foreign_library")`）：扁平导出函数 + 句柄表（`Array` 槽位、实例私有，非宿主全局注册表）：

```moonbit
#export_name("kernel_new")
pub fn abi_kernel_new() -> Int

#export_name("kernel_dispatch")
pub fn abi_kernel_dispatch(handle : Int, path : String, value : String) -> Int

#export_name("kernel_render")
pub fn abi_kernel_render(handle : Int) -> String
```

测试覆盖（`kernel.mbt` 内联 test，4 条）：schema 输入→内部状态→render 命令描述全链路；同一事件序列产出同一命令序列（差分性质，INV-1）；未知路径显式 `VNull`（INV-6）；ABI 句柄表 create→dispatch→render 全链路含无效句柄。

**实测记录** `[V]`（moon 0.1.20261207）：

| 命令 | 结果 |
| --- | --- |
| `moon check --deny-warn -p examples/prototypes/porting_verify/kernel_ui` | exit 0，0 warnings 0 errors |
| `moon test --target all -p examples/prototypes/porting_verify/kernel_ui` | exit 0；wasm 4/4、wasm-gc 4/4、js 4/4、native 4/4，四后端全绿 |

无后端失败；wasm 导出面（`#export_name` + foreign_library）在 wasm/wasm-gc/js/native 四后端均编译通过。

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/kernel_ui` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/kernel_ui` → 四后端各 4/4，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

验收标准逐条可机械判定：

- **A-1 差分等价（INV-1）**：同一输入序列（schema JSON + 事件批次）在 MoonBit kernel 与现 TS 实现（候选 B 保留的对照基线）产生逐项等价的渲染命令描述。执行：WI16 公式向量 + WI17 迁移的 golden 向量驱动双侧 runner，比较 `render_commands_to_str` 输出；命令不一致即 fail。
- **A-2 四后端一致（INV-7）**：`moon test --target all -p examples/prototypes/porting_verify/kernel_ui` exit 0，四后端测试数一致。
- **A-3 ABI 签名变更检测（INV-2）**：ABI 快照测试——`kernel_abi_version` + 导出函数签名清单 golden 文件；任何签名/载荷 schema 变更导致 golden diff，必须在 plan 中登记 ABI 版本升级才可合入。
- **A-4 跨界调用预算（INV-3）**：基准样例（n 字段 × n 次事件）断言跨界调用次数 = 2n + 1（dispatch+render+load），测试内计数桩验证。
- **A-5 无全局可变状态（INV-4）**：kernel 源码 grep 零模块级 `let mut`/可变全局（scratch 已满足）；多实例测试——两个句柄独立 dispatch/render 互不串扰（已含于 §5 测试）。
- **A-6 错误显式化（INV-6）**：无效句柄/未知路径/未填充 scope 三类输入返回显式标记（§5 测试覆盖前两类，第三类随 WI16 公式管线落地补齐）。

### 原型归置裁决（双分支写死）

- **分支一（建议）**：roadmap M6 增补「kernel 差分原型」WI（建议名 `kernel_differential`，deps：WI13/WI16），交付 A-1 的双侧 runner 与首批差分向量——这是 P0 难点（盘点 D1 ≈P0）应有的原型级验证，比 §5 scratch 强一档（真实 TS 对照）。
- **分支二（推迟）**：若 roadmap 不增补，则 A-1 推迟至 WI16（公式差分管线落地时天然提供 TS 对照 runner）与 WI17（测试基线合流时提供 golden 向量）合流执行；本 WI 以 §5 scratch（[V]）+ A-2/A-3/A-4/A-5/A-6 为最小验证，A-1 在两 WI 中任一落地前保持「未验证」登记，不得声称差分已证明。
- 二者必居其一，不保留 as-needed：默认走分支一（roadmap 增补提案随本 WI 验收提交 coordinator），分支二仅在 coordinator 否决增补时生效。

## 7. 风险与未决点

- **R-1 ABI 演进返工**：本 WI ABI 草案基于最小样例，真实 schema 编译面（schema-compiler 数十个模块，盘点 D4）接入后可能需要句柄表加列（编译产物句柄、诊断载荷）。影响：A-3 golden 重录 + 绑定层适配。观察：分支一原型落地时复核导出面。
- **R-2 字符串编码开销**：MoonBit `String` 是 UTF-16，wasm 线性内存边界若走 UTF-8 JSON 载荷则每次往返有一次转码。影响：热路径（INV-3）吞吐。观察：A-4 基准在 wasm 后端实测；js 后端无此开销（候选 E 过渡期规避）。
- **R-3 foreign_library 工具链成熟度**：`#export_name` + `pkgtype(kind: "foreign_library")` 在四后端编译通过 [V]，但宿主侧（浏览器加载 wasm、初始化时序）本样例未覆盖（ffi-and-backends §5 记载 native 产出静态库需 `moonbit_init()`，wasm 侧宿主加载协议无仓内样例 [U]）。观察：分支一原型补宿主加载 spike。
- **R-4 消费面长尾**：801 个非测试 src 文件 import flux-core [V]，其中非 ABI 面消费（类型、工具函数）的迁移量在 WI15 前无法精确统计；若长尾超出预期，绑定期可能需要 flux-core 侧做导出收敛重构。观察：WI15 落地时按符号统计复核。
- **R-5 N2 注册表语义**：显式注入方案（INV-4）只锁定边界，注册表的多实例共享语义（跨 wasm 实例共享 vs 每实例隔离）归 WI14 裁决；若裁决为跨实例共享，注入接口需升级为宿主级单例 registry。观察：WI14 §3 候选对比。

## 8. 证据

统计口径说明：`grep -rn "from '@nop-chaos/flux-core'" packages --include="*.ts" --include="*.tsx"`（排除 `node_modules`、`dist`）——import 语句 2512 处；命中文件（src 下，含测试）1479 个；非测试 src 文件 801 个；测试文件 676 个。review round 1 预估「约 180 文件」为低估，本表以实测统计为准 [V]。语料根：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读；未引用任何 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/` 副本）。

1. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/index.ts` —— kernel 导出面，239 行、`grep -c '^export'` 66 条导出语句（第 1–12 行 `export * from './types.js'` 等桶导出 + 第 44–50 行 `getIn/setIn/parsePath` path 工具族）
2. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/hooks.ts`（第 2–7 行 —— **带行号的 kernel/UI 边界调用点**：UI 层从 flux-core import `RendererRuntime`/`ScopeRef` 类型（第 2–6 行）与 `getIn`/`parsePath` 函数（第 7 行），即 §4 ABI 表 `kernel_get` 的现 TS 消费点
3. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts`（第 16–27 行 —— N2 宿主全局写观察者注册表：第 16 行 `STORE_WRITE_REGISTRY_KEY = '__NOP_FLUX_STORE_WRITE_REGISTRY__'`，第 19 行经 `globalThis` 读写（INV-4 边界依据）
4. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator.ts`（第 496 行 —— `export function evaluateAst(ast, options): unknown`（候选 B 否决理由中「公式求值留 TS 即双实现漂移」的锚点；盘点 D4 主证据）
5. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/schema.ts`（第 40 行 —— `export type ValidationTrigger = 'change' | 'blur' | 'submit'`（ABI event 编码表的对齐锚点，盘点 D3）
6. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/use-sync-external-store-with-selector.ts` —— React 19 订阅 fork（第 28 行 import `useSyncExternalStore`），候选 A 否决理由「订阅语义无法入 wasm」的锚点（INV-8）
7. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-renderers-scheduling/src/barcode-input/utils/prepare-wasm-utils.ts` —— **已核验否定项**：语料中唯一的 wasm 痕迹是 barcode 渲染器按需加载第三方 wasm 资源（经 `RendererEnv.fetcher` 注入的宿主 IO 边界，文件头注释 INV-1），**不存在 kernel wasm 构建，也不存在独立 kernel 包**（`ls packages | grep -i kernel` 零命中、packages/*/src 中无 kernel wasm 目标配置）——「无既有 wasm 构建 / 独立 kernel 包」为 verified negative [V]
8. 本仓库 scratch：`examples/prototypes/porting_verify/kernel_ui/`（2026-12-26 已迁移入库）（`kernel.mbt` kernel 接口 + ABI 导出 + 4 条内联测试；`moon check --deny-warn` exit 0；`moon test --target all` 四后端各 4/4 通过）
9. 本仓库依据文档：[../../03-engineering/ffi-and-backends.md](../../03-engineering/ffi-and-backends.md)（`#export_name`/foreign_library/四后端）、[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Value` enum 与长整型 repr 规则）、[00-inventory.md](00-inventory.md)（D1/D2/D3/D4/N2）
