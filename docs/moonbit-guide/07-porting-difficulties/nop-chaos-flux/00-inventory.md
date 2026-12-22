# nop-chaos-flux 移植难点盘点（证据 + 严重度）

> 源项目：flux · 影响面：低代码渲染器全栈（flux-core / flux-formula / flux-compiler / flux-runtime / flux-react / flux-renderers-*） · 证据：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证） · 状态：调研
> 对应 WI：M1-WI3 · 日期：2026-12-23

## 1. 问题

本文盘点把 nop-chaos-flux（TS + React 19 + Zustand 的 AMIS 式低代码渲染器，pnpm workspace 分层 `flux-core → flux-formula → flux-compiler → flux-action-core → flux-runtime → flux-react → flux-renderers-*`）移植到 MoonBit 时遇到的难点。每个难点给出：难点描述 · 源码证据（绝对路径 + 关键文件/导出名）· 严重度（高=阻塞语义等价 / 中=需要适配层 / 低=机械替换）· 对应 WI（WI13–WI17 或「待立项」）· 候选方向一句话。严重度分级与 roadmap「分级标准」的 P0/P1/P2 映射为：高≈P0、中≈P1、低≈P2（沿用 [../nop-platform/00-inventory.md](../nop-platform/00-inventory.md) 的口径，为 WI34 交叉审计预留一致性）。所有证据路径在引用前已用 `ls`/`grep` 核验存在（见 §6 抽查记录）；证据只取自 flux 语料仓库实际源码树，不引用任何 `_tmp/`、`tests/e2e/artifacts/`、`dist/` 或 `node_modules/` 副本。

**范围说明**：本文是盘点（inventory），不是方案文档——只回答「难在哪、证据是什么、有多严重、归哪个 WI」，不给出候选方案对比与推荐方案。因此按 [`../template.md`](../template.md) 八节结构填写时**省略「5. MoonBit 代码」节**（盘点阶段无任何 MoonBit 原型代码；方案选型留给 WI13–WI17 各自的难点文档），其余各节的职能并入下文的统一表格 + 分难点小节。与 WI2 盘点（nop-platform，Java 侧）的交叉点（动态值、错误传播、测试向量差分）在对应小节注明，但证据均独立取自 flux 仓库。

### 难点总表

| # | 难点 | 严重度 | 理由 | 对应 WI |
| --- | --- | --- | --- | --- |
| D1 | kernel/UI 分层与 wasm 互操作边界 | 高 | flux-core 是无 React 依赖的纯 TS kernel，渲染层契约面大，拆分面决定整体移植形状 | WI13 |
| D2 | 状态模型：zustand vanilla store + 细粒度订阅 | 高 | 响应式订阅语义（selector 级更新、commit 序列、跨副本共享注册表）无法机械映射 | WI14 |
| D3 | TS 类型系统 → MoonBit：union/optional/structural/generics 重度使用 | 高 | schema/renderer 契约类型是全包编译契约，映射偏差会系统性破坏类型安全 | WI15 |
| D4 | 表达式/公式编译器移植与差分测试 | 高 | lexer/parser/compile/evaluate 管线语义等价必须靠既有测试向量差分证明 | WI16 |
| D5 | 测试迁移：Vitest 982 文件 + 259 个 e2e spec → `moon test` golden | 中 | 单测向量可迁移，但真实 Chrome e2e（flux-test-server）无法随行迁移，需裁剪策略 | WI17 |
| N1 | 动态值 `unknown`/`any` 万能值与 `ValueAdapter`（新发现） | 中 | 与 WI2 D3（Object 万能值）同构，flux 侧证据独立成立 | 待立项 |
| N2 | `globalThis` 宿主全局注册表与模块级单例（新发现） | 中 | MoonBit/wasm 无等价的宿主全局可变注册表，需显式注入 | 待立项 |

## 2. 约束与不变量

1. kernel（`flux-core`/`flux-formula`/`flux-compiler`/`flux-action-core`/`flux-runtime`）与 UI（`flux-react`/renderers）的职责边界必须保持：编译产物、scope/action 语义不得泄漏进渲染层实现细节。
2. 渲染器契约（`RendererComponentProps` 的 `props/meta/regions/events/helpers` 五通道）在 MoonBit kernel + 宿主渲染层的互操作面上必须语义等价。
3. zustand store 的订阅语义（按 selector 的最小重渲、commit 诊断、summary 计数器）在 MoonBit 状态模型中必须有等价物或明确裁剪决定。
4. schema 类型契约（`BaseSchema`/`SlotRule`/renderer props 的 union 与 optional 语义）编译期校验行为必须等价保留或显式降级。
5. 公式语言（`tokenizeFormula → parseFormula → compile → evaluateAst`）的求值语义（闭包、模板、危险成员键拦截、未填充 scope 报错）必须逐向量差分等价。
6. 既有测试向量（Vitest 单测 + `flux-spec` e2e 断言）作为移植正确性基线，golden 差分必须可机械执行。

## 3. 候选方向（一句话级，详案留给 WI13–WI17）

- D1：把 kernel 编译为 MoonBit wasm 模块，TS 渲染层经显式 ABI（编译计划 + handle 表）调用；renderer 契约在 ABI 层冻结（见 WI13）。
- D2：zustand vanilla store 改为 MoonBit 不可变快照 + 订阅者列表的纯状态变换，selector 语义在 kernel 侧实现、宿主侧只做通知（见 WI14）。
- D3：schema 类型改 MoonBit `enum` + struct + 可选字段建模，契约校验下沉到编译期函数；跨 ABI 边界用 schema 校验器兜底（见 WI15）。
- D4：formula 管线逐段移植（lexer/parser/AST/编译/求值），以 flux 既有 Vitest 向量做 golden 差分（见 WI16）。
- D5：单测向量机械迁移为 `moon test` + golden；e2e 只保留「kernel 语义」子集迁入单测，UI 交互测试留给宿主侧（见 WI17）。

## 4. 难点详情（证据 + 严重度 + WI 映射）

### D1 kernel/UI 分层与 wasm 互操作边界（WI13，高）

- **描述**：flux 把「编译/运行时内核」与「React 渲染层」物理分成两类包：`flux-core` 全目录无一行 `from 'react'`（`grep -rl "from 'react'" packages/flux-core/src` 为空），仅以类型与纯函数导出契约；`flux-react` 通过 `useSyncExternalStoreWithSelector` 的仓内 fork 订阅 store 并按 selector 最小化重渲。移植时若 kernel 走 MoonBit→wasm，则「renderer 定义/槽位契约/编译计划」这一整层类型与调用面（`renderer-definition-builder.ts`、`renderer-prop-contracts.ts`、`capability-contract-drift.ts`）都要变成显式 ABI；契约漂移检测（`capability-contract-drift.test.ts` 等契约测试）也要跨语言重建。边界划得不准，kernel 会泄漏渲染细节或渲染层重复实现语义。
- **证据**：
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/index.ts`（239 行的 kernel 导出面；`grep -rln "from 'react'" packages/flux-core/src` 零命中，证明 kernel 无 React 依赖）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/renderer-definition-builder.ts`、`renderer-prop-contracts.ts`、`capability-contract-drift.ts`（渲染器契约与漂移检测，互操作面核心）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/use-sync-external-store-with-selector.ts`（React 19 `useSyncExternalStore` 的仓内 fork，UI↔store 边界）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/docs/architecture/renderer-runtime.md`（渲染层契约 owner 文档：render 期无副作用、per-node 刷新契约）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/docs/architecture/flux-runtime-module-boundaries.md`（`runtime-factory.ts` 组装层 vs 薄入口的边界规则）
- **严重度：高**——分层边界是所有后续难点的承载面；wasm ABI 一旦定型难以返工，且契约漂移检测从「同语言编译期检查」变为「跨语言」后失去编译器兜底。≈P0。
- **WI 映射**：WI13（`01-kernel-ui-split.md`）
- **候选方向**：kernel→wasm + 冻结 ABI（编译计划/handle 表），契约测试改为 ABI 快照差分。

### D2 状态模型：zustand vanilla store + 细粒度订阅（WI14，高）

- **描述**：状态层是 zustand vanilla store（非 React context store）：`form-store.ts`/`page-store.ts`/`scope-store.ts`/`surface-store.ts` 均以 `createStore` from `zustand/vanilla` 建立，React 侧经 `use-sync-external-store-with-selector.ts` 订阅。语义要点：值以不可变 patch 更新（`setIn`/`mergeFieldStatePatch`）、summary 计数器增量维护（`addSummaryDelta`/`diffSummaryCounters`）、commit 诊断（changed paths/kinds、`commitSeq`）、以及 scope-store 里挂在 `globalThis` 的跨模块副本共享写观察者注册表。MoonBit 侧无 zustand、无 `useSyncExternalStore`——订阅模型要改为纯状态变换 + 显式通知，且 React Compiler 安全的 selector memo 语义（identity 变化即重算）需要等价设计。
- **证据**：
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/form-store.ts`（`import { createStore } from 'zustand/vanilla'`；`createFormStore`、summary/diagnostics 增量）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/page-store.ts`（`createPageStore`：`data` + `refreshTick` 不可变更新）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts`（`__NOP_FLUX_STORE_WRITE_REGISTRY__` 宿主全局写观察者注册表 + `commitSeq`）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/hooks.ts`（`useScopeSelector<T,S>`、`useCurrentFormState` 等订阅面）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/package.json`（`zustand: ^5.0.12`）
- **严重度：高**——store 是表单/页面/作用域全部状态的载体；订阅粒度与更新语义错了直接表现为渲染错误或性能塌方，且跨副本注册表依赖宿主全局可变性（与 N2 联动）。≈P0。
- **WI 映射**：WI14（`02-state-model.md`）
- **候选方向**：不可变快照 + 订阅者列表的纯函数状态机；`globalThis` 注册表改为显式注入的 registry 实例。

### D3 TS 类型系统 → MoonBit：union/optional/structural/generics（WI15，高）

- **描述**：schema 与 renderer 契约大量使用 TS 特有类型手法：字符串字面量 union（`ValidationTrigger = 'change' | 'blur' | 'submit'`）、组合 union（`SlotRuleKind = SlotKind | 'literal' | 'action'`）、`Omit`/`Exclude` 派生（`SchemaDefRule = Omit<SlotRule, 'kind'> & { kind: SchemaDefRuleKind }`）、递归结构（`SchemaInput = BaseSchema | BaseSchema[]`、`ResponsiveSchema extends BaseSchema`）。`types/` 目录 33 个文件中 `actions.ts` 50 处、`schema.ts` 45 处 union 竖线。MoonBit 是 nominal + enum 的静态类型系统：structural 兼容、交叉/派生类型、字符串字面量联合都没有直接对应物，需要 enum + 显式建模，且这些类型是跨包编译契约，映射偏差会被 ABI 边界放大。
- **证据**：
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/schema.ts`（`ValidationTrigger`/`SlotKind`/`SchemaDefRule = Omit<...> & {...}`/`SchemaInput` 等）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/actions.ts`（50 处 union 的 action 契约）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/`（33 个契约类型文件，`ls` 核验）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/renderer-definition-types.ts`（renderer 定义泛型/union 契约）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/docs/references/quick-reference.md`（`useScopeSelector<T,S>(selector, eqFn?, options?)` 等 renderer 侧泛型 hook 面）
- **严重度：高**——这些类型就是包间契约本身；结构性类型/派生类型没有机械映射，逐个改写工作量大且映射决策会约束 D1 的 ABI 形状，属全局地基。≈P0。
- **WI 映射**：WI15（`03-ts-types.md`）
- **候选方向**：union→`enum`、optional→`Option[T]`、structural→显式接口 trait + 编译期契约校验函数；派生类型改为手写展开并加契约测试钉住。

### D4 表达式/公式编译器移植与差分测试（WI16，高）

- **描述**：`flux-formula` 是自研表达式语言全管线：`lexer.ts`（`tokenizeFormula`）→ `parser.ts`（`parseFormula`，592 行处导出）→ `compile/`（`formula-compiler.ts`、`compile-node.ts`、`dependency-projection.ts`、`static-eval.ts`）→ `evaluator.ts`（`evaluateAst` 返回 `unknown`，含闭包重建计数、`DANGEROUS_MEMBER_KEYS` 安全拦截、`UnpopulatedScopeAccessError`）；`flux-compiler` 在其上做 schema 编译（`schema-compiler/` 数十个模块 + action/reaction compiler）。语义等价（闭包捕获、作用域未填充报错、模板插值、危险成员拦截）无法靠类型对齐证明，必须靠既有测试向量差分：`flux-formula` 单包即有 16 个 `*.test.ts`（含 `evaluator-characterisation.test.ts` 特征化测试），上层 `flux-compiler` 有大量契约/诊断测试。与 WI2 D3/D6 同为「动态值 + 语言前端」问题，但 flux 侧语法与求值规则独立成套。
- **证据**：
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/lexer.ts`（`tokenizeFormula(source: string): FormulaToken[]`）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/parser.ts`（`parseFormula(source: string): FormulaAstNode`；`ast.ts` AST 定义）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/compile/`（`formula-compiler.ts`、`dependency-projection.ts`、`static-eval.ts`，`ls` 核验 8 个文件）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator.ts`（`evaluateAst`、`DANGEROUS_MEMBER_KEYS`、`UnpopulatedScopeAccessError`）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator-characterisation.test.ts` 及同目录 16 个 `*.test.ts`（差分向量来源）；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-compiler/src/schema-compiler/`（上层编译面）
- **严重度：高**——表达式求值渗透全部 renderer 的 props/event/reaction；语义偏差即渲染结果错误，且 `unknown` 动态值语义（与 N1 联动）必须一并差分。≈P0。
- **WI 映射**：WI16（`04-expression-and-compiler.md`）
- **候选方向**：管线逐段移植 + flux 既有 Vitest 向量转 golden 差分；AST 换 `enum`，求值器显式状态机化。

### D5 测试迁移：Vitest 向量 → `moon test` golden（WI17，中）

- **描述**：测试体系三层：① Vitest 单测（`find packages -name "*.test.ts"` 全仓 982 个，workspace 配置 `vitest.workspace.ts`/`vitest.shared.ts`，turbo 并行）；② 仓库自建 e2e：`tests/e2e/flux/` 下 259 个 `*.flux-spec.ts`，由自托管 `flux-test-server`（真实 Chrome + 页面内 kernel 驱动，Playwright 已移除）执行；③ golden/快照（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/tests/e2e/__snapshots__/`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-renderers-form/src/cron/__tests__/golden-vectors.test.ts`）。MoonBit 侧 `moon test` 只能承接 ①与③中的「kernel 语义」向量；②的浏览器交互断言（`ft.*` 驱动、视觉快照）无法随语言迁移，需裁剪为 kernel 单测 + 宿主侧保留 UI 测试的混合策略——裁剪边界本身就是设计决策。
- **证据**：
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/vitest.workspace.ts`、`vitest.shared.ts`、`package.json`（`"test": "turbo run test --concurrency=2"`）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/tests/e2e/flux/`（259 个 `*.flux-spec.ts`，`ls | wc -l` 核验）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-test-server/src/`（自建 runner：`cli.ts`、`cdp-client.ts`、`bridges.ts`、`artifacts.ts` 等）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-renderers-form/src/cron/__tests__/golden-vectors.test.ts`（golden 向量样例）
  - `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/lexer.test.ts`（可迁移单测向量样例；同目录 16 个）
- **严重度：中**——单测向量迁移是大量但机械的工作，golden 机制 `moon test` 原生支持；真正的难点是 e2e 无法随行（依赖真实 Chrome 与 TS 驱动层），需要明确的裁剪/替代策略，但不阻塞 kernel 语义等价的证明路径。≈P1。
- **WI 映射**：WI17（`05-test-migration.md`）
- **候选方向**：kernel 单测向量批量转 `moon test` golden（脚本化从 `*.test.ts` 提取）；e2e 按「表达式/scope/编译」语义子集下移，UI 交互测试声明为宿主侧职责。

## 5. 待立项新难点（roadmap 未单列）

### N1 动态值 `unknown`/`any` 万能值与 `ValueAdapter`（中）

- **描述**：表单值、表达式求值结果、adapter 边界均以 `unknown`/`any` 流转（`evaluateAst` 返回 `unknown`；`createFormStore(initialValues: Record<string, any>)`；`value-adapter.ts` 的 `identityAdapter<TValue = unknown>()`、`stringAdapter(): ValueAdapter<unknown, string>` 等 32 处 `unknown`）。与 WI2 D3（Java `Object`）同构，但 flux 侧走「adapter 函数族」而非统一值类型——移植时需决定：建统一 `Value` enum，还是保留 adapter 语义按字段适配。roadmap 未单列，横跨 WI14/WI15/WI16。
- **证据**：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/value-adapter.ts`（`ValueAdapter` 接口、`identityAdapter`/`stringAdapter`/`booleanStringAdapter`/`booleanMappingAdapter`）；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator.ts`（`evaluateAst(...): unknown`）
- **严重度：中**——影响值语义正确性与 D2/D4 的 API 形状，但 adapter 语义有既有测试锚定，可行路径清晰。
- **候选方向**：kernel 侧统一 `Value` enum + adapter 编译为显式转换函数，差分锚定既有 adapter 行为。

### N2 `globalThis` 宿主全局注册表与模块级单例（中）

- **描述**：runtime 多处把可变注册表挂到 `globalThis`：scope-store 的跨模块副本写观察者注册表（`__NOP_FLUX_STORE_WRITE_REGISTRY__`）、component-handle-registry、async-data 控制器等（`grep -rln globalThis packages/flux-runtime/src packages/flux-core/src` 命中 8+ 文件）。动机是「宿主页面可能加载多份模块副本，注册表必须共享」。MoonBit/wasm 侧没有等价的宿主全局可变单例——需要宿主注入 registry 或显式实例传递；若漏处理，多实例场景（同一页面嵌两个 flux 应用）行为会静默分叉。
- **证据**：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts`（`STORE_WRITE_REGISTRY_KEY = '__NOP_FLUX_STORE_WRITE_REGISTRY__'` 及注释「the observer registry must stay shared」）；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/component-handle-registry.ts`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/async-data/formula-data-source-controller.ts`
- **严重度：中**——多实例语义正确性风险真实存在，但解决模式单一（显式注入），无设计不确定性。
- **候选方向**：宿主在 runtime 初始化时注入唯一 registry 实例；MoonBit kernel 不做任何全局可变状态。

## 6. 证据抽查记录（5 条实核）

以下 5 条路径在写入本文前用 `ls`/`grep`/`wc` 核验存在且内容与引用一致：

1. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/form-store.ts` —— `head` 命中 `import { createStore } from 'zustand/vanilla'` 与 `export function createFormStore`
2. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/lexer.ts` —— `grep` 命中 `export function tokenizeFormula(source: string): FormulaToken[]`（132 行）
3. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/schema.ts` —— `grep` 命中 `ValidationTrigger = 'change' | 'blur' | 'submit'`、`SchemaDefRule = Omit<SlotRule, 'kind'> & {...}`
4. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts` —— `head` 命中 `__NOP_FLUX_STORE_WRITE_REGISTRY__` 宿主全局注册表
5. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/use-sync-external-store-with-selector.ts` —— `ls` 于 `flux-react/src` 命中，`grep` 命中 `useSyncExternalStore` fork 注释

## 7. 风险与未决点

- MoonBit↔TS wasm ABI 的最终形态（数据布局、handle 生命周期、错误跨界传播）未定，直接影响 D1/D2/D3 的 API 形状，应在 WI13 尽早锁定。
- D2 的订阅语义（selector memo、React Compiler 安全性）在「kernel 通知 + 宿主渲染」拆分后能否保持等价未验证，需 WI14 先做最小原型。
- D5 的 e2e 裁剪边界（哪些 `flux-spec` 断言可下移为 kernel golden）尚未统计，裁剪过宽会丢回归覆盖。
- N1 的统一 `Value` enum 若与 nop-platform 侧（WI2 D3 / WI8）的 `Value` 建模不一致，两侧 kernel 复用会返工，建议 WI15/WI16 与 WI8 对齐建模决策。

## 8. 证据汇总

- 本地语料根：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证；未引用任何 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/` 副本）
- D1：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/index.ts`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/renderer-definition-builder.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/renderer-prop-contracts.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/capability-contract-drift.ts`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/use-sync-external-store-with-selector.ts`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/docs/architecture/renderer-runtime.md`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/docs/architecture/flux-runtime-module-boundaries.md`
- D2：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/form-store.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/page-store.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/surface-store.ts`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-react/src/hooks.ts`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/package.json`
- D3：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/`（33 文件，重点 `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/schema.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/actions.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/renderer-definition-types.ts`）；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/docs/references/quick-reference.md`
- D4：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/`（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/lexer.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/parser.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/ast.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/compile/`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator-characterisation.test.ts` 等 16 个单测）；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-compiler/src/schema-compiler/`
- D5：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/vitest.workspace.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/vitest.shared.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/package.json`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/tests/e2e/flux/`（259 spec）；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-test-server/src/`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-renderers-form/src/cron/__tests__/golden-vectors.test.ts`
- N1：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/value-adapter.ts`；`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator.ts`
- N2：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/scope-store.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/component-handle-registry.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-runtime/src/async-data/formula-data-source-controller.ts`
- 本仓库既有对标文档：[docs/moonbit-guide/04-porting/ts-react-to-moonbit.md](../../04-porting/ts-react-to-moonbit.md)；姊妹盘点：[../nop-platform/00-inventory.md](../nop-platform/00-inventory.md)
