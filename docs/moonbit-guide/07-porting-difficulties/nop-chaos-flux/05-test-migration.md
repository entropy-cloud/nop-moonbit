# 测试迁移：Vitest 向量 → `moon test` golden

> 源项目：flux · 影响面：全仓测试体系（Vitest 单测 982 文件 + 259 个 flux-specs e2e + golden 向量） · 证据：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证）
> 状态：方案（样例已验证）
> 对应 WI：M3-WI17 · 对应盘点：[00-inventory.md](00-inventory.md) D5（严重度=中，≈P1） · 差分方法承袭：[04-expression-and-compiler.md](04-expression-and-compiler.md)（WI16：静态向量抽取 + 三类偏差裁决） · 测试能力对照：[../../03-engineering/testing.md](../../03-engineering/testing.md)（黑盒 `_test.mbt`/白盒 `_wbtest.mbt`/快照/文档测试）

## 1. 问题

flux 的测试体系分三层：① Vitest 单测——`packages/` 下 982 个 `*.test.ts`（本次复数，口径见 §8），由 `vitest.workspace.ts` + `vitest.shared.ts` 组织、`turbo run test --concurrency=2` 并行执行（`package.json` 第 90 行）；② 仓库自建 e2e——`tests/e2e/flux/` 下 259 个 `*.flux-spec.ts`，由自托管 `flux-test-server`（真实 Chrome + 页面内 kernel 驱动 `ft.*`，Playwright 已移除）执行；③ golden/值向量——如 `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-renderers-form/src/cron/__tests__/golden-vectors.test.ts`（外部 JSON 向量表）与 `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator-characterisation.test.ts` 的表驱动特征化矩阵。移植到 MoonBit 后，`moon test`（内联 `test` 块 / `_wbtest.mbt` / `_test.mbt`）只能承载 ①③ 中的「kernel 语义」向量；② 的浏览器交互断言（`ft.expectWeb` 3836 处、`ft.locator` 2006 处、`ft.evaluate` 1800 处）依赖真实 Chrome CDP 会话，无法随语言迁移。

MoonBit 不能照搬的机制有三类：① Vitest 的运行时生态——`describe/it` 层级、15 种 in-source matcher、`vi.mock` 模块替换（68 个测试文件使用）、spy 断言（`.toHaveBeenCalled*` 1350 处）在 `moon test` 里都没有对应物，断言面要收敛成显式函数集；② golden/快照通道——Vitest 的 `toMatchSnapshot()` 语义是「MoonBit 侧自我快照」，不锚定 TS 期望值，且 packages 内实际存量为零（§8 口径说明）；③ e2e 通道——`flux-test-server` 经 `discoverBrowserExecutable`（`launcher.ts` 第 77 行）+ `spawn`（第 136 行）拉起真实 Chrome 走 CDP，MoonBit/wasm 侧没有等价的浏览器宿主，只能保留 TS 侧作为 oracle。

要回答四个子问题：(a) 测试面盘点——`*.test.ts` 按包分布、Vitest 特性使用面（describe/it、matcher 种类、mock/fixture/快照使用点）、18 个 flux-formula 测试文件的向量组织、259 个 flux-specs 的运行机制 → 迁移范围裁决表；(b) 向量迁移——Vitest 用例 → moon test golden 的映射规则（inline `test` 块、断言转换、golden/snapshot 语义对应）+ 三类偏差裁决（承袭 WI16）的落点；(c) 分层迁移策略——单测（可迁）→ golden（值向量）→ e2e（不可迁，保留 TS 侧 oracle）的优先级；(d) oracle 策略——迁移期与迁移后的防漂移规则（TS 侧 golden 刷新 + MoonBit 侧对账，衔接 WI16 差分方法与 WI15 对账清单）。

## 2. 约束与不变量

1. **INV-M1 向量可溯源**：每条 MoonBit golden 向量必须能追溯到一条 flux 既有 Vitest 断言（文件 + 行号或向量表条目）；新增向量单独登记，不与存量混淆。可验证：§6 B-1。
2. **INV-M2 oracle 单向性**：TS 侧是唯一真值源；MoonBit 侧对账只报告差异、不反向修改 TS 断言。可验证：流程审计（§6 B-4）。
3. **INV-M3 golden 显式再生**：golden/快照刷新必须走显式命令（`moon test --update`）+ 人工 review diff，禁止静默更新；与 AGENTS 视觉基线「显式 re-record」同一纪律。可验证：§6 B-3。
4. **INV-M4 三类偏差裁决承袭 WI16**：数值表示类（NaN/浮点串化/位截断——比对禁 NaN 直等，走谓词）、字符串语义类（投影差异/UTF-16 码元/locale）、错误分类类（异常通道 → checked error，1:1 对齐或登记偏差）在向量表中有 `note` 级标注落点。可验证：§6 B-2。
5. **INV-M5 e2e 不迁移**：259 个 `*.flux-spec.ts` 及其浏览器依赖（`flux-test-server` + Chrome CDP）不迁入 MoonBit；其中「表达式/scope/编译」语义子集只允许以下移单测向量的方式间接覆盖，UI 交互断言留在 TS 侧。可验证：迁移裁决表（§4.1）逐行去向唯一。
6. **INV-M6 确定性**：迁入 golden 的向量必须无浏览器/时钟/网络/随机依赖（`vi.mock` 掉的宿主面在 MoonBit 侧改为 trait 注入 + 手写 fake，非向量部分不迁）。可验证：`moon test --target all` 全后端可重复通过。
7. **INV-M7 黑盒可见性**：golden 测试用黑盒 `_test.mbt` 承载（`@pkg.` 限定，G3），断言函数集为 public API 的一部分——向量即公共契约的用户视角验收。可验证：§5 scratch 黑盒文件 [V]。

## 3. 候选方案（含否决理由）

### (a) 测试面盘点 → 迁移范围

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| A1 全量迁移 | 982 个 `*.test.ts` 逐文件转 `moon test` | **否决**：②层 e2e 与 React/renderers 测试（`ft.*` 驱动、hooks、DOM 断言）在 MoonBit 侧无宿主可承载（INV-M5）；`describe/it` 层级与 `vi.mock` 生态无机械对应；全量直译是把不可迁的也迁，工作量与错误面同时爆炸。[S] |
| A2 分层裁决（**采纳**） | 按「纯函数 kernel 语义 / 值向量 golden / UI·e2e 宿主职责」三层裁决去向（§4.1 迁移裁决表），每层有唯一去处 | 与盘点 D5 候选方向一致；优先级清晰（formula/compile 先行）；样例已验证（§5 [V]）。[V] |
| A3 仅 golden 值迁移 | 只迁值向量类测试（characterisation/golden-vectors），其余全部放弃 | **否决**：契约/诊断类测试（如 `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/contract-boundary.test.ts`、flux-compiler 48 个编译诊断测试）承载的不是值而是行为规则，放弃即丢回归面；应进 §4.1 的「moon test golden（表驱动 + 断言函数）」层而非放弃。[S] |

### (b) 向量迁移映射

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| B1 逐用例直译 | 每个 `it(...)` 重写为一个 moon `test` 块，断言逐句翻译 | **否决**：982 文件 × 平均断言密度下纯手写不可扩展；`describe/it` 嵌套上下文（beforeEach、共享 fixture）在 moon 里没有对应，直译会静默丢 setup 语义。[S] |
| B2 表驱动 golden + 断言函数集（**采纳**） | 向量收敛为 `{ src/scope/expected/note }` 表（承袭 WI16 §4.2 向量格式），执行体唯一（表驱动循环）；断言面收敛为显式函数集（`eq/not_eq/throws` 三件 + 内建 `assert_true` 系）；`describe/it` → 黑盒文件 + `test "group: case"` 命名（testing.md §7 布局映射） | 抽取可脚本化（WI16 分支二衔接）；执行方式唯一（`moon test --target all`）；三类偏差以 `note` 字段落进向量本身。样例已验证（§5 [V]）。[V] |
| B3 快照 golden | `expect(x).toMatchSnapshot()` → `debug_inspect(x)` + `moon test --update` | **否决（作为 Vitest 存量的映射）**：packages 内快照存量实测为 0（§8 口径说明）——「无存量 Vitest 快照用例，golden 语义仅对应 WI16 向量格式」，无映射对象，不得虚构；且快照是「MoonBit 输出的自我快照」，不满足 INV-M1 的 TS 溯源。`debug_inspect + --update` 保留为 MoonBit 侧新增输出结构的工具（testing.md §2），不作为本 WI 迁移映射行。[V] |

### (c) 断言库

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| C1 手写断言函数小集（**采纳**） | 每个被迁 matcher → 一个显式函数（`eq`/`not_eq`/`throws`/`throws_unpopulated`…），核心三件进 scratch 验证，其余映射到内建 `assert_true`/`assert_eq` 组合 | 语义显式、可逐行对照 §4.2 映射表验收；错误分类断言（`throws_unpopulated`）能钉住 WI16 INV-F5 的五类错误面。样例已验证（§5 [V]）。[V] |
| C2 mooncakes 断言包 | 引入第三方断言/测试工具包 | **否决（现阶段）**：mooncakes 生态尚无事实标准的 Vitest 式断言包（未验证存在成熟包）；引入外部依赖违反本仓库最小依赖取向，且无法承载 flux 特有的错误分类断言。若后续生态成熟可复评。[U] |
| C3 裸用内建断言 | 全部直接写 `assert_true(x == y)` / `assert_eq` | **否决**：`toThrow` 分类、NaN 谓词、truthiness 集合等语义在裸布尔表达式里丢失，§4.2 映射表无法逐行验收；可读性差（INV-M4 的偏差标注无落点）。[S] |

### (d) golden 格式

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| D1 内联表驱动数组（**采纳**） | 向量表 = 编译期内联 `Array[VecOk]/Array[VecErr]`（含 `note` 偏差标注），与 WI16 §4.2 格式同构，四后端行为一致 | 抽取脚本产物直接落码；无运行期文件 IO；样例已验证（§5 [V]）。[V] |
| D2 独立 golden 文件 + `--update` 快照 | 向量落 `__snapshot__/`，首跑生成后 diff | **否决（作为主格式）**：与 B3 同因——不锚定 TS 期望、存量零对应；快照文件随批量迁移产生海量 review 面。保留给「输出结构复杂且无 TS 期望值」的新增面（testing.md §9 决策清单）。[S] |
| D3 外部 JSON 向量文件 | 仿 `golden-vectors.test.ts` 的 JSON import，MoonBit 侧运行期读文件 | **否决（本 WI）**：`moon test` 四后端（wasm/wasm-gc/js/native）运行期文件系统可达性不一致，向量读取要 host 注入，前置过重；编译期内联（D1）在四后端行为一致。flux 侧 JSON 向量基线仍可作为抽取脚本的中间产物（脚本产 JSON → 生成内联表代码）。[U] |

### (e) oracle 策略

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| O1 双向同步 | MoonBit 对账发现的差异回写 TS 断言 | **否决**：违反 INV-M2 单向性；MoonBit 侧可能因自身实现偏差「修正」真值源。[S] |
| O2 TS golden 刷新规则 + MoonBit 对账清单（**采纳**） | TS 侧变更测试 = 刷新 golden 的唯一入口（改动必须先落 TS 断言，再由抽取脚本再生向量）；MoonBit 侧对账 = 逐向量核对 + 偏差登记（衔接 WI16 §4.2 三类裁决与 WI15 对账清单结构） | 单向、可审计；向量再生可机械执行。[V]（流程在 §5/§6 样例化） |
| O3 冻结向量 | 迁移后向量不再随 TS 侧演进刷新 | **否决**：flux 是活跃仓库（测试面持续演进），冻结即漂移；INV-M3 的显式刷新纪律存在正是为了这个。[S] |

## 4. 推荐方案（可行性 / 优雅 / 效率）

**组合结论**：(a) 分层裁决（A2）；(b) 表驱动 golden + 断言函数集（B2，承袭 WI16 向量格式与三类偏差裁决）；(c) 手写断言小集（C1）；(d) 内联表驱动向量（D1）；(e) O2 单向 oracle。三层迁移优先级：**P0** flux-formula（18 文件）+ flux-compiler（48 文件）纯函数向量（WI16 差分面直接复用）→ **P1** flux-core/flux-runtime/flux-action-core 的去宿主纯逻辑向量（mock 面改 trait 注入）→ **P2** 契约/诊断测试的规则化断言；UI/e2e 不迁移（INV-M5）。

### 4.1 迁移裁决表（测试类别 → 去向）

| 测试类别 | 存量规模（§8 口径） | 去向 |
| --- | --- | --- |
| 表达式/公式纯函数单测（lexer/parser/compile/evaluate/builtins/template） | flux-formula 18 个测试文件 | **moon test golden**（表驱动向量，WI16 差分方法直接复用） |
| 编译契约/诊断测试 | flux-compiler 48 个测试文件 | **moon test golden**（规则化断言 + 向量混合；逐文件迁移前先裁掉宿主依赖） |
| kernel 纯逻辑单测（类型/scope/action 编排） | flux-core 64、flux-runtime 161、flux-action-core 26 个测试文件中的去宿主子集 | **moon test golden**（`vi.mock` 面改 trait 注入 + 手写 fake；时钟/随机显式注入） |
| 值向量/golden 测试 | `golden-vectors.test.ts`（外部 JSON 向量表）、`evaluator-characterisation.test.ts` 表驱动矩阵 | **moon test golden**（JSON → 抽取脚本 → 内联表，D1） |
| 快照测试 | **0**（§8 口径说明） | 无存量 Vitest 快照用例，golden 语义仅对应 WI16 向量格式（不虚构映射） |
| mock/spy 依赖面 | `vi.mock` 68 个文件、`.toHaveBeenCalled*` 1350 处 | 断言语义 → 手写 fake + `eq(call_count, n)`；不可去宿主的部分 **TS 侧保留** |
| React hook / renderer 组件测试 | flux-react 18、renderers 各包合计约 400 个测试文件 | **TS 侧保留**（宿主职责；WI13 ABI 定型后由宿主侧 e2e/组件测试承载 kernel 契约） |
| e2e（真实 Chrome） | 259 个 `*.flux-spec.ts`（`ft.expectWeb` 3836 / `ft.locator` 2006 / `ft.evaluate` 1800 处） | **不可迁移，TS 侧保留为 oracle**；其中表达式/scope/编译语义子集可下移为 golden 向量（间接覆盖） |

### 4.2 断言映射表（Vitest matcher → MoonBit 断言函数）

使用频次为 packages 全部 `*.test.ts` 的 grep 计数（§8）。凡标注 scratch 的行已在 §5 样例落地；`assert_true/assert_eq` 为 moonbitlang/core 内建（prelude 直用），其余行按此模式补齐。

| Vitest matcher | 频次 | MoonBit 对应 | scratch 对应 |
| --- | --- | --- | --- |
| `.toBe` / `.toEqual` / `.toStrictEqual` | 11714 / 3910 / 5 | `eq(actual, expected)`（`assert_eq` 封装；toStrictEqual 语义更严，值域建模后同收敛） | ✅ 三件套 [V] |
| `.not.toBe` / `.not.toEqual` | 计入上列 not 链 | `not_eq(actual, expected)` | ✅ [V] |
| `.toThrow` | 416 | `throws(f)`；分类断言 `throws_unpopulated(f, prop)`（匹 `EvalError` 构造） | ✅ [V] |
| `.toBeUndefined` / `.toBeNull` | 1289 / 437 | 值域建模后 `eq(v, VUndef)` / `eq(v, VNull)`；`Option` 面 `eq(opt, None)` | 模式内建（`eq` 复用）[V] |
| `.toBeDefined` | 478 | `not_eq(v, VUndef)` | 模式内建（`not_eq` 复用）[V] |
| `.toContain`（串/数组） | 1443 | `assert_true(s.contains(x))` / `assert_true(xs.contains(x))` | 模式内建（`assert_true` 直接用于 §5 测试）[V] |
| `.toHaveLength` | 949 | `eq(xs.length(), n)` | 模式内建（`eq` 复用）[V] |
| `.toMatchObject` | 762 | 逐字段投影 `eq(proj(actual), expected_fields)`（选字段断言，不做深合并语义） | 正式迁移逐字段落（样例面外）[U] |
| `.toMatch`（正则） | 227 | MoonBit 无内建正则 → **golden 化为精确值断言**（`eq`）或前缀/子串谓词（`has_prefix`/`contains`）；正则语义登记为字符串语义类偏差 | 正式迁移逐例登记 [U] |
| `.toBeTruthy` / `.toBeFalsy` | 163 / 6 | `assert_true(truthy(v))`（JS falsy 集合：false/0/""/null/undefined/NaN，承袭 WI16 R7） | 正式迁移补 `truthy` helper（WI16 scratch 已有实现可复用）[S] |
| `.toBeCloseTo` | 118 | `assert_true(abs(l - r) <= eps)`（显式 epsilon，禁 NaN 直等） | 正式迁移补 `close_to` helper [U] |
| `.toHaveBeenCalled*` | 1350 | 手写 fake 记录调用 + `eq(fake.call_count, n)`（testing.md §7 Mockito 行） | 正式迁移随 trait 注入落地 [U] |
| `vi.mock` 模块替换 | 68 文件 | trait 注入 + 手写 fake（宿主面不入 kernel，INV-M6） | 正式迁移随宿主面裁决 [S] |
| `toMatchSnapshot` / inline snapshot | **0** | 无存量 Vitest 快照用例，golden 语义仅对应 WI16 向量格式（B3 裁决） | —（不虚构映射） |

### 4.3 oracle 规则（O2 展开）

- **TS 侧 golden 刷新规则**：① 行为变更先落 TS 断言（Vitest 全绿是前置）；② 跑抽取脚本再生 MoonBit 向量表（脚本 = WI16 分支二交付物，输入 `*.test.ts` 断言、输出内联表代码）；③ 刷新走显式命令 + review diff（INV-M3），禁止手改 MoonBit 期望值对齐实现。
- **MoonBit 侧对账清单**（承袭 WI15 对账清单结构、WI16 §4.2 差分流程）：① 逐向量 `moon test --target all` 机械比对；② 差异按三类偏差裁决归类（数值表示/字符串语义/错误分类），能在 MoonBit 侧对齐的对齐，不能对齐的登记 `note` 并写明归属；③ 对账结论只回报 flux 仓库（issue/日志），不反向修改 TS 断言（INV-M2）；④ TS 侧新增/修改断言后重跑抽取脚本，diff 向量表变化（防向量集与测试面漂移）。

## 5. MoonBit 代码（`[V]`，样例已验证）

最小样例：`examples/prototypes/porting_verify/test_migration/`（2026-12-26 已迁移入库）（独立 moon 包，gitignore，不并入根 workspace；`moon.mod` + `moon.pkg`（`pkgtype(kind: "library")` + 黑盒自导入）+ `test_migration.mbt`（引擎 + golden 向量表 + 断言三件套 + 内联测试）+ `test_migration_test.mbt`（黑盒 golden 测试））。抽样向量全部取自 WI16 差分向量覆盖的 compile/evaluate 相关 formula 测试文件：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/template-exec.test.ts`（compileNode 求值向量）与 `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/compile/formula-compiler.test.ts`（静态折叠向量），共 4 条正向 + 1 条错误向量 + 2 条编译回显向量。

**验证命令与输出摘要**（2026-12-23 实跑，moon 0.1.20261207）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
# ① scratch 内验证（工作目录 examples/prototypes/porting_verify/test_migration，独立包）
(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/test_migration
moon check --deny-warn   # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）exit 0
moon test --target all   # → wasm/wasm-gc/js/native 四后端各 Total tests: 12, passed: 12, failed: 0. exit 0
# ② 根工作区复跑（工作目录 worktree 根，确认 scratch 未污染根 workspace，仍全绿）
cd <worktree-root>
moon check --deny-warn   # → Finished. moon: no work to do（0 告警）exit 0
moon test --target all   # → wasm 32/32、wasm-gc 31+1 unsupported（WI9 已登记）、js 34/34、native 31+2 unsupported（已登记）exit 0
```

四后端全部 12/12 通过，无任何后端失败；根工作区复跑与 WI16 A-7 基线一致仍全绿。[V]

核心代码（与 scratch 实跑版本一致，节选；完整代码含 8 个内联 + 4 个黑盒测试见 scratch 文件）：

```moonbit
// 值域（WI8 Value 叶子投影；nullish 双显式变体）
#derive(Eq, Debug)
pub(all) enum Value { VNull; VUndef; VNum(Double); VStr(String) }

// 错误分类（evaluator.ts 异常通道 → checked error，INV-M4 第三类落点）
#derive(Eq, Debug)
pub(all) suberror EvalError { EUndefinedVar(String); EUnpopulatedAccess(String) }

// compileNode 节点模型（compile/compile-node.ts 投影：static/expression/template 三类
// + 静态折叠值 ≙ static-eval 编译期折叠；解析失败整体降级 static 回显）
pub(all) enum TplNode {
  NStatic(String)
  NExpr(Expr, Option[Value]) // 折叠结果（formula-compiler.test.ts 第 70–72 行向量）
  NTemplate(Array[TplNode])
}
pub fn compile_template(src : String) -> TplNode  // 不抛错，失败回显 NStatic(src)
pub fn eval_node(n : TplNode, env : Env) -> Value raise EvalError

// golden 向量表（每条 = { src, scope, expected, note }；note = 三类偏差标注落点）
pub(all) struct VecOk  { src : String, scope : Array[ScopeItem], expected : Value, note : String }
pub(all) struct VecErr { src : String, scope : Array[ScopeItem], err : EvalError, note : String }
pub fn golden_vectors_ok() -> Array[VecOk]        // 4 条正向（含 1 条字符串语义类标注）
pub fn golden_vectors_err() -> Array[VecErr]      // 1 条错误分类类标注
pub fn golden_vectors_fallback() -> Array[String] // 2 条编译回显

// 断言函数三件套（§4.2 映射表的 scratch 对应；黑盒经 @pkg. 调用，G3）
pub fn[T : Eq + Debug] eq(actual : T, expected : T) -> Unit raise   // ≙ .toBe/.toEqual
pub fn[T : Eq] not_eq(actual : T, expected : T) -> Unit raise       // ≙ .not.toBe
pub fn throws(f : () -> Value raise EvalError) -> Unit              // ≙ .toThrow
pub fn throws_unpopulated(f : () -> Value raise EvalError, prop : String) -> Unit raise
  // ≙ 分类 .toThrow：匹 EUnpopulatedAccess(prop)，错误构造不符即失败

// 数值表示类偏差工具：NaN 禁直等，比对走谓词
pub fn is_nan_value(v : Value) -> Bool
```

向量溯源（INV-M1，全部为 flux 既有断言静态取证）：

| # | 向量 | flux 侧断言锚点 | 偏差标注（note） |
| --- | --- | --- | --- |
| V1 | `逾期${count}` + `{count:3}` → `"逾期3"` | `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/template-exec.test.ts` 第 62–64 行 | 无 |
| V2 | `逾期${missing}` + `{}` → `"逾期"` | `template-exec.test.ts` 第 73–74 行 | **字符串语义类**：undefined/null 段投影为空串（`to_disp` 单点投影） |
| V3 | `${1 + 2}` + `{}` → `VNum(3)` | formula 包 `formula-compiler.test.ts` 第 70–72 行（静态折叠 + 缓存命中 exec 同值；完整路径见 §8 条目 3） | 无 |
| V4 | `${missing ?? 0}` + `{}` → `VNum(0)` | `template-exec.test.ts` 第 85–89 行 `?? 0` 兜底语义（去数组下标的简化投影） | 无 |
| E1 | `${missing.other}` + `{}` → raise `EUnpopulatedAccess("other")` | `evaluator.ts` 第 407–410 行语义 | **错误分类类**：TS 抛 `UnpopulatedScopeAccessError` → MoonBit checked error |
| F1/F2 | `逾期${missing` / `逾期${pressure.items[0].count` → static 回显 | `template-exec.test.ts` 第 90–97 行 | 错误分类类（容错面）：TS/样例同为「编译失败降级不抛错」，无偏差 |

三类偏差标注示例（对应 §4.2/INV-M4，均在 §5 测试中实测）：**数值表示类**——内联测试 `numeric deviation NaN compare via predicate`：`undefined + 1`（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator-characterisation.test.ts` 第 55 行 `{ op:'+', l:'num', r:'undef', expected: Number.NaN }` 的 MoonBit 对应）得 NaN，断言走 `not_eq(v, v)` + `is_nan_value(v)` 谓词，禁 NaN 直等；**字符串语义类**——V2 的 `note` 非空 + 内联测试 `string deviation nullish renders empty`（`to_disp(VUndef)= ""`、`to_disp(VNum(3.0))= "3"`）；**错误分类类**——E1 向量 + 内联/黑盒 `throws_unpopulated` 分类断言。

样例实测新增工具链事实（WI16 记录之外）：MoonML `moon.pkg` 的自定义 import 别名写作 `"pkg/path" @alias`（`as` 与裸 `as name` 均解析失败），且 `for "test"` 写在 import 块 `}` 之后（testing.md G3 相关、本样例再次实测）[V]；黑盒 `_test.mbt` 需在 `moon.pkg` 显式自导入被测包（`"test-migration-scratch" @test_migration_scratch` + `for "test"`）后才能 `@pkg.` 限定调用 [V]；`String::trim()` 返回 `StringView`，接手写解析器需 `.to_owned()` [V]；`ends_with`/`StringBuilder::new`/`substring` 已废弃（改 `has_suffix`/`StringBuilder()`/`s[:n].to_owned()`）[V]；`pub(all) type` 别名不合法（用 `pub type`）[V]；泛型写法为 `pub fn[T : Eq + Debug] eq(...)`（`fn f[T]` 解析失败）[V]。

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/test_migration` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/test_migration` → 四后端各 12/12（8 内联 + 4 黑盒），exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

| # | 验收标准 | 可执行判据 |
| --- | --- | --- |
| B-1 | INV-M1：每条 golden 向量可溯源到 flux 断言（文件+行号） | §5 向量溯源表逐行给出锚点 [V]；批量迁移时抽取脚本输出「向量 ↔ 断言锚点」映射清单 |
| B-2 | INV-M4：三类偏差每类有标注示例 | 数值表示类 = `numeric deviation` 内联测试 [V]；字符串语义类 = V2 note + `string deviation` 测试 [V]；错误分类类 = E1 + `throws_unpopulated` [V] |
| B-3 | INV-M3：golden 刷新走显式命令 | 刷新仅允许 `moon test --update`（快照面）或脚本再生 + review diff；§4.3 规则评审通过 |
| B-4 | INV-M2/§4.3：对账单向性 | 对账清单（§4.3 ④）为流程项：对账产物只进 flux 仓库 issue/日志；`git log` 中无 MoonBit → TS 断言的反向修改提交 |
| B-5 | INV-M6：确定性 | scratch 与正式迁移包 `moon test --target all` 全后端通过且可重复（本样例 12/12 ×4 [V]） |
| B-6 | INV-M7 + §4.2：断言映射表逐行有可执行对应 | 标 ✅ scratch 行已在 §5 落地（eq/not_eq/throws/throws_unpopulated + 内建 assert_true/assert_eq 直接用于测试）[V]；标 [U] 行在正式迁移该类别时逐行补 scratch 对应后方视为该类别迁移完成 |
| B-7 | 裁决完整性：§4.1 每行去向唯一（golden / TS 侧保留 / 放弃），无 as-needed 残留 | §4.1 表 8 行全部有唯一去向；快照行按零存量口径写明不虚构映射 [V] |
| B-8 | 根工作区不回归 | `cd <worktree-root> && moon check --deny-warn`（exit 0）+ `moon test --target all`（wasm 32/32、wasm-gc 31+1 unsupported[已登记]、js 34/34、native 31+2 unsupported[已登记]，2026-12-23 scratch 验证后复跑）[V] |

### 原型归置裁决（双分支写死）

- **分支一（推荐）**：建议 roadmap M6 增补「测试迁移 golden 原型 WI」（`examples/prototypes/test_migration_golden/`，deps: WI16 formula_differential 原型/合流）：把 §5 scratch 升级为「`*.test.ts` 断言抽取脚本（产向量 JSON + 锚点清单）+ 内联表代码生成 + golden runner + 断言函数全集（§4.2 表逐行落地）」的可运行原型，以 flux-formula 18 个测试文件全量向量为首批输入。理由：断言函数全集与 golden runner 是全部包迁移的承重件，超出公式向量抽取（WI16 分支一）的范围；两者是上下游而非同一 WI。
- **分支二（若不增补）**：测试迁移验证推迟至 **WI16 formula_differential 原型合流**——WI16 分支一原型若立项，则在其向量抽取脚本上追加「断言锚点清单 + 内联表生成」阶段，断言函数全集按 §4.2 表随首批（formula 包）迁移逐行落地；本 WI §5 scratch 保持为最小可运行验证，B-6 的逐行 scratch 对应门槛在该合流验收标准中复述。两分支均已写死，无 as-needed 残留。

## 7. 风险与未决点

- **R-1 e2e 下移边界未统计**：259 个 spec 中「表达式/scope/编译」语义子集的规模未清点，下移过宽会与 TS 侧 e2e 双重维护、过窄丢覆盖。影响：P1 层迁移范围。观察：原型 WI 首批交付时按 `ft.evaluate` 调用密度聚类统计。[U]
- **R-2 断言长尾**：`.toMatch`（正则）、`.toMatchObject`（深合并）、`.toHaveBeenCalled*` 参数匹配等长尾语义在 MoonBit 无直接对应，映射是近似（§4.2 [U] 行）。影响：规则化断言迁移时逐例登记偏差。观察：B-6 逐行 scratch 对应时同步登记字符串语义类偏差。[U]
- **R-3 golden 刷新纪律靠流程**：INV-M3/§4.3 是流程约束而非编译器强制，agent 会话绕过脚本手改向量不会被工具拦截。影响：向量与 TS 断言静默漂移。观察：抽取脚本提供 `--check` 模式（向量表 vs 断言锚点 diff），纳入 age-docs 类静态检查链的候选。[U]
- **R-4 describe/it 上下文丢失**：`beforeEach`/共享 fixture/spy 恢复等 setup 语义无机械对应，直译会静默丢初始化。影响：迁移用例的隐式前置条件缺失。观察：抽取脚本对含 hook 的 `describe` 块标记「需人工裁决」，不自动出向量。[U]
- **R-5 MoonBit 工具链演进**：§5 末段 6 条新工具链事实（别名语法、废弃 API 等）随版本可能再变。影响：scratch 与映射表代码维护。观察：guide/工具链升级后重跑 scratch 四后端。[V]

## 8. 证据

语料根：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证；未引用任何 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/` 副本）。

### 口径说明（2026-12-23 本 WI 复数，review 采纳的计数校准）

- `*.test.ts`：`find packages -name '*.test.ts'`（剔除 node_modules/dist）= **982**，与盘点 D5 的 982 一致；全仓（含 apps/tests）= 1087。D5 行无需修正。
- flux-formula 测试文件：**18** 个（`src/` 顶层 16 + `src/compile/` 2：`formula-compiler.test.ts`、`static-eval-impure.test.ts`）。盘点 D4/D5 的「16 个」是 `src/` 顶层口径，漏计 `compile/` 下 2 个——本 WI 及后续抽取脚本以 **18** 为准（盘点行的口径差异在此登记，不改写盘点原文）。
- e2e：`ls tests/e2e/flux/*.flux-spec.ts | wc -l` = **259**，与 D5 一致。
- 快照口径：`grep -rln 'toMatchSnapshot|inline-snapshot' packages --include='*.test.ts'` = **0** 命中 → §4.1 快照行写「无存量 Vitest 快照用例，golden 语义仅对应 WI16 向量格式」。
- matcher 频次（grep 计数，§4.2）：`.toBe` 11714、`.toEqual` 3910、`.toContain` 1443、`.toHaveBeenCalled*` 1350、`.toBeUndefined` 1289、`.toHaveLength` 949、`.toMatchObject` 762、`.toBeDefined` 478、`.toBeNull` 437、`.toThrow` 416、`.toMatch` 227、`.toBeTruthy` 163、`.toBeCloseTo` 118、`.toBeFalsy` 6、`.toStrictEqual` 5；`vi.mock` 68 个文件、`vi.fixture` 0。

### 证据清单

1. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/lexer.test.ts` —— **第 8 行** expect 链（`expect(tokens.map((token) => [token.type, token.value])).toEqual([...])`，单用例 10 项向量）；**第 35 行** throws 断言（`expect(() => tokenizeFormula('"unterminated')).toThrow(/Unterminated string literal/)`）；`describe` + 3 个 `it` 的单文件布局 [V]
2. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/template-exec.test.ts` —— 第 40–46 行文件头 `compileNode` 三类节点契约注释；**第 62–64 行** V1 向量（`逾期${count}` → `'逾期3'`）；**第 73–74 行** V2（nullish 段空串）；第 85–89 行 V4 的 `?? 0` 兜底；第 90–97 行编译回显 [V]
3. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/compile/formula-compiler.test.ts` —— **第 70–72 行** 静态折叠向量（`compileExpression('${1 + 2}')` exec = 3 且缓存同实例）；第 29–72 行编译缓存行为测试（同源同实例/注册表突变失效/LRU 驱逐）——mock 与行为断言混合面的样例 [V]
4. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator-characterisation.test.ts` —— **第 55 行** NaN 向量（`{ op: '+', l: 'num', r: 'undef', expected: Number.NaN }`）；第 36–44 行 `OPERANDS` 表 + `OPERATOR_CASES` 表驱动特征化矩阵（含 bigint THROW 观察锚定）——表驱动向量格式即 WI16 D2 的 TS 侧原型 [V]
5. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-renderers-form/src/cron/__tests__/golden-vectors.test.ts` —— **第 2 行** 外部 JSON 向量表 import（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/docs/components/cron-editor/golden-vectors.json`）——存量 golden 通道形态（D3 候选的 TS 侧对照）[V]
6. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/vitest.workspace.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/vitest.shared.ts`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/package.json`（第 90 行 `"test": "turbo run test --concurrency=2"`）——Vitest 组织方式 [V]
7. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/tests/e2e/flux/`（259 个 `*.flux-spec.ts`，`ls | wc -l` 核验）+ `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-test-server/src/launcher.ts`（**第 77 行** `discoverBrowserExecutable`、第 136 行 `spawn(executablePath, args, ...)`）——e2e 浏览器依赖证据（INV-M5）；spec 内 `ft.expectWeb` 3836 / `ft.locator` 2006 / `ft.evaluate` 1800 处（grep 计数）[V]
8. 本仓库 scratch：`examples/prototypes/porting_verify/test_migration/`（2026-12-26 已迁移入库）（`test_migration.mbt`：引擎子集 + 4+1+2 golden 向量 + 断言三件套 + 8 内联测试；`test_migration_test.mbt`：黑盒 golden 测试 4 个；`moon check --deny-warn` exit 0；`moon test --target all` 四后端各 12/12，2026-12-23 实跑）
9. 本仓库 guide：[../../03-engineering/testing.md](../../03-engineering/testing.md)（四类测试/断言与快照/移植映射表 §7）；WI16 差分方法：[04-expression-and-compiler.md](04-expression-and-compiler.md) §4.2（向量格式与三类偏差裁决的承袭来源）；对账清单结构：[03-ts-types.md](03-ts-types.md)（WI15）；盘点：[00-inventory.md](00-inventory.md) D5
