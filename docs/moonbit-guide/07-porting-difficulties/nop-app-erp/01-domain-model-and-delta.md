# ERP 域模型、Delta 定制与 codegen 映射：模型表 + delta layering + 编译期生成

> 源项目：nop-app-erp · 影响面：ERP 全部业务模块的模型栈（xmeta/xbiz 736 组 + `_delta` 覆盖层 + biz-gen 运行期生成） · 证据：`/Users/abc/app/nop-app-erp`（只读取证；biz-gen.xlib 原件取 `/Users/abc/app/nop-entropy-r8base`） · 状态：方案（样例已验证）

> 对应 WI：M4-WI18 · 对应盘点：[00-inventory.md](00-inventory.md) D1（严重度=高） · 可复用方案：[../nop-platform/02-no-reflection.md](../nop-platform/02-no-reflection.md)（WI7 registry 范式）、[../nop-platform/05-persistence-boundary.md](../nop-platform/05-persistence-boundary.md)（WI10 持久化边界）

## 1. 问题

ERP 的全部领域模型不写在 Java 代码里，而写在三层 XML 模型栈上：底层 `xmeta` 元数据（字段/关系/校验/UI 绑定声明，如 `_ErpFinVoucher.xmeta` 的 17 个 `<prop>`：`mandatory`/`queryable`/`insertable`/`updatable` 旗标 + `<schema type/domain/precision/scale>` 类型面）；中层 `xbiz` 业务动作（`<actions>` 内的 query/mutation 声明 + `<source>` 内嵌 XPL 脚本）；顶层是两套覆盖机制——`_delta/<env>/` 目录层叠（resource 路径级覆盖，`x:extends="super"` 整文件继承 + 节点重写）与 `ErpFinVoucher.xmeta` 式的薄文件 `x:extends="_ErpFinVoucher.xmeta"` 基线继承。在这三层之上，`_ErpFinVoucher.xbiz` 的 `x:gen-extends`/`x:post-extends` 在**运行期模型求值**时调用 `/nop/core/xlib/biz-gen.xlib` 的 `DefaultBizGenExtends`，给每个 biz 对象注入 8 个标准 CRUD/查询动作（`findPage`/`findList`/`findFirst`/`get`/`batchGet`/`delete`/`save`/`update`，全部 `xdsl:abstract="true"`，实现由运行期 biz 对象基类绑定）与状态机支撑动作（`StateMachineSupport`）。codegen 入口是 `ErpFinCodeGen.java` 的 `XCodeGenerator.runPostcompile`（maven `exec-maven-plugin` 触发），即生成发生在构建期、而模型求值/合并发生在**运行期**——两者在 nop 里是共存的两段。

MoonBit 无运行时反射、无 XML DSL 解释器、无 XPL 脚本运行时（见 [../nop-platform/02-no-reflection.md](../nop-platform/02-no-reflection.md) §1）。这套「模型即数据 + 目录层叠覆盖 + 运行期模板求值」整体无法照搬，必须换范式。本难点回答四个子问题：(a) xmeta/xbiz 的模型要素（字段/关系/校验/UI 绑定）用什么承载——纯编译期 struct 还是数据驱动模型表；(b) 两种 delta 覆盖机制（`_delta` 目录层叠 + 薄 `x:extends` 基线继承）的合并语义如何在 MoonBit 侧等价保留；(c) `x:gen-extends`/`x:post-extends` 注入的标准行为用什么策略产出——编译期生成 vs 运行期裁剪（**生成策略是盘点 D1 的关键发现，本 WI 最先裁决**）；(d) 736 组模型（xbiz 736 + xmeta 736）的分批迁移规则与对账方法。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-1 模型即数据**：xmeta/xbiz 是数据面（用户/实施可改模型不改代码），MoonBit 侧必须有运行期可查询的模型表等价物（字段名/类型/旗标/关系/动作集），对齐 WI7 的显式 registry 范式（INV-7 的姊妹约束）；不允许「模型信息只活在编译期类型里」。
2. **INV-2 生成策略第一裁决**：标准 CRUD/查询/校验行为（biz-gen 注入集）的产出方式必须在全量迁移开工前定型（编译期生成 vs 运行期裁剪），因为 736 组模型的实体代码形态、构建链、调试链都由它决定。
3. **INV-3 定制不被升级冲掉（delta 语义保真）**：覆盖层的优先级必须高于基线且基线升级后覆盖仍然生效；两种覆盖机制（`_delta` 目录层叠 + 薄 `x:extends` 基线继承）的先后顺序与合并结果必须可判定、可测试。
4. **INV-4 delta merge 形态如实**：语料 delta 的实存形态是**整文件级** `x:extends="super"` 继承 + 节点重写（含 `x:override="bounded-merge"` 合并模式声明），不是节点级 patch——MoonBit 侧 layering 以整模型级覆盖声明建模，不虚构节点级 patch 语义（WI17「快照为零」教训同款）。
5. **INV-5 标准行为集合不缺项**：biz-gen 注入的 8 个标准动作 + 状态机支撑（`StateMachineSupport`）在每个迁移模型的动作面上必须可枚举、可与基线对账。
6. **INV-6 旗标语义保留**：`mandatory`/`updatable`/`insertable`/`queryable`/`sortable` 等旗标驱动的校验与受控写入行为必须保留（如 `updatable="false"` 字段写入被拒）。
7. **INV-7 736 组可分批**：迁移必须支持按模块/按稳定性分批推进且批次间可机械对账（单模型端到端链先行验证）。

MoonBit 侧硬约束：语言构造以 `docs/moonbit-guide/02-language/` 记载为准（`struct`/`enum`/`suberror`/`raise`/`match`/数组与 `Map`）；`struct` 字段默认不可变（可变属性显式 `mut`）；无 XML/XPL 运行期求值，模型→代码的转换只能是**离线生成**或**运行期数据解释**二选一（见 §3-c）。

## 3. 候选方案（含否决理由）

### 3.1 子问题 (a) 域模型承载

**候选 A：全编译期生成 struct（模型信息只活在其类型里）**

思路：离线生成器把每个 xmeta 翻译成一个 MoonBit `struct` + 硬编码校验函数，模型面（按名查询、UI 绑定、旗标）不保留数据形态。

- 优点：类型安全最强；热路径零查表开销。
- 缺点（否决理由）：破坏 **INV-1**——模型不再可运行期查询，UI 绑定/动态表单/GraphQL schema 生成等消费面（xmeta 的 `queryable`/`ui:show`/`dict` 全部是数据消费）全部无处取数；模型改动 = 全量重编译；且「模型即数据」正是 nop 的实施定制定制点。**否决：模型面信息丢失（INV-1）。** [S]

**候选 B：数据驱动模型表 + 纯解释（全部行为查表执行）**

思路：把 xmeta/xbiz 编译（或直接运行期解析）为 `ModelTable` 数据，字段读写、校验、动作分派全部查表解释执行，完全对齐 nop 运行期形态。

- 优点：与 Java 侧运行期行为最同构；模型可运行期变更（热更新语义可保留）；实现先直。
- 缺点（否决理由）：实体属性访问退化为字符串查表 + 装箱（WI7 候选 B 同款缺陷），ORM 实体热路径性能不可接受；静态类型字段检查全部丧失；MoonBit 侧无 XPL 解释器，`<source>` 内嵌脚本另需整套解释器（WI11 表达式解释器只覆盖表达式，不含过程脚本）。**否决：热路径与脚本解释双失守；但作为「模型表数据面」被推荐方案吸收。** [S]

**候选 C：双轨混合（数据驱动模型表 + 显式生成 struct）——推荐**

思路：每个模型落两件产物——(1) `ModelTable`（字段/关系/旗标/动作的声明式数据，编译期常量或生成 `fn` 返回，对齐 WI7 meta 表）；(2) 显式 `struct`（实体承载，字段名与模型表对账钉住）+ 生成/手写的 trait impl（按名读写、校验、受控写入，`match` 分派编译落实，INV-6）。模型表服务模型消费面（UI/schema/权限/对账），struct 服务热路径（ORM 实体访问）。

- 优点：同时满足 INV-1（模型面可查）与 WI7 INV-4（属性访问编译为直接字段访问）；模型表与 struct 由对账测试钉住一致性，漂移即测试红。
- 缺点：每个模型两件产物，生成器要保证两者同步（对账测试机械化兜底，见 §6 A-4）。
- 结论：**采纳**（子问题 (a) 结论）。 [V]（§5 scratch 验证模型表 + struct 双轨可行）

### 3.2 子问题 (b) Delta 定制

**候选 A：编译期合并（离线生成器先做 delta merge 再产代码）**

思路：生成器读取基线模型 + 全部覆盖层，按 nop 优先级规则合并后一次性产出最终 `ModelTable`/`struct`，运行期无层叠概念。

- 优点：运行期零合并开销；产物最简。
- 缺点（否决理由）：破坏 **INV-3**——「定制不被升级冲掉」依赖覆盖层与基线的**分离存续**；编译期合并后基线升级需重跑合并，覆盖声明与基线的对应关系在产物中不可见，对账与审计困难；且环境维度（`_delta/<env>/`）的按环境组装被迫折进编译。**否决：层叠存续性丢失；作为离线预览工具保留价值。** [S]

**候选 B：运行期全量 XML layering（照搬 nop delta 装载器）**

思路：运行期解析 `_delta` 目录 XML 并做 `x:extends="super"` 合并——需要 XDef schema 校验 + XPL 求值整套设施。

- 缺点（否决理由）：等于把 WI11 之外的第二个 DSL 运行时（xdsl 合并器）搬进 MoonBit，工程量与风险远超收益；MoonBit 侧模型已收敛为 `ModelTable` 数据，合并对象从 XML 节点树塌缩为模型表结构体，运行期解释 XML 层多余。**否决：设施过重。** [S]

**候选 C：模型表 layering（基线模型表 + 显式覆盖声明 + 合并函数）——推荐**

思路：`_delta` 目录层叠与薄 `x:extends` 基线继承统一建模为「基线 `ModelTable` + `DeltaLayer` 覆盖声明 + `merge_delta` 纯函数」：覆盖声明是显式数据（`Add`/`Rewrite`/`Remove` 字段级覆盖 + 追加动作，目标基线显式命名，对应整文件 `x:extends="super"` 的目标绑定），合并产出新模型表且不改基线（不可变 layering）。两种覆盖机制在数据侧坍缩为同一种「覆盖声明」——机制差异（目录路径绑定 vs 文件名绑定）收敛为覆盖声明的组织方式，合并语义一处实现。模块间（薄 xbiz/xmeta 链）与模块内（_delta 层）覆盖用同一合并函数，仅优先级序不同（delta 层 > 薄覆盖 > 基线，对应 nop 装载顺序）。

- 优点：INV-3/INV-4 成立（覆盖与基线分离存续、整模型级覆盖如实建模）；合并为纯函数可单测（§5 覆盖前后差异测试）；与候选 C-(a) 的 `ModelTable` 天然衔接。
- 缺点：字段级覆盖粒度（`Rewrite` 旗标）是语料节点重写的最小化抽象，`x:override="bounded-merge"` 等细粒度合并模式需扩展声明枚举（记 §7 R-2）。
- 结论：**采纳**（子问题 (b) 结论，两种覆盖机制同链覆盖）。 [V]（§5 merge + 覆盖前后测试）

### 3.3 子问题 (c) codegen 映射（生成策略第一裁决）

**候选 A：MoonBit 宏在编译期生成（`#derive`/编译期宏展开 xmeta）**

思路：用编译期宏在 MoonBit 编译时读模型描述生成 struct/impl。

- 缺点（否决理由）：自定义编译期宏读外部文件/生成类型的**能力未在 `docs/moonbit-guide/02-language/` 记载**（guide 仅记载内建 derive 与既有 WI7 候选 D 同款挂起项）；736 组模型的外部 XML 输入、跨包产物、增量编译行为均不可采信。**否决：能力未记载不可采信（构造以 guide 记载为准）；挂起待实测后可替换产出手段（§7 R-1）。** [U]

**候选 B：运行期裁剪（模型表照建、标准行为运行期组装解释）**

思路：保留 nop 形态——模型表运行期组装，标准 CRUD 以查表 + 通用解释器执行。

- 缺点（否决理由）：与 (a) 候选 B 同款热路径问题，且标准动作实现（分页/批量/乐观锁，依赖 WI10 ORM 边界）写成通用解释器等于在 MoonBit 里重写一个 mini-biz 运行时。**否决：性能与实现复杂度双失守。** [S]

**候选 C：外部生成器产 `.mbt`（离线把 xmeta/xbiz 翻译为 MoonBit 源码进构建）——推荐**

思路：离线生成器（对应 Java 侧 `ErpFinCodeGen` 的 `runPostcompile` 位置，maven `exec-maven-plugin` → moon 构建前置脚本）把 736 组模型翻译为：`ModelTable` 常量 + 生成 `struct` + 生成的 trait impl（按名读写/校验/受控写入）+ 标准行为骨架函数（biz-gen 注入的 8 动作映射为对 WI10 ORM 边界 trait 的显式调用，状态机动作对接 WI20 FSM）。**biz-gen 从「运行期模板求值」变为「离线展开」**：`DefaultBizGenExtends` 注入的抽象动作集合在生成期就是已知常量（biz-gen.xlib 的 `GenAbstractCrudMethods` 输出是确定性节点集），无信息损失地展开为生成代码；用户 `<source>` 脚本中的 XPL 表达式部分由 WI11 表达式前端承接，过程脚本按 WI10/WI19 的服务层拆解为显式 MoonBit 函数。

- 优点：生成物即候选 C-(a) 双轨产物，可读可调试可 diff；零运行期求值设施；INV-2/INV-5 成立（动作集离线可枚举对账）；与 nop「模型描述驱动 + 代码生成」工程气质同构（nop 自己也是构建期 codegen + 运行期求值的双段形态）。
- 缺点：构建链多一步生成（`moon test` 前置）；生成器本身要维护（736 组的规模恰恰证明手写不可行，见 §4 迁移规则）。
- 结论：**采纳**（子问题 (c) 裁决：编译期外部生成胜出；运行期裁剪否决；宏产出手段挂起待实测，可行则替换外部生成器为同等形状）。 [V]（标准行为骨架的手工展开样例 §5 编译通过；生成器本体归 §6 原型 WI）

### 3.4 子问题 (d) 迁移策略（分批规则 + 对账，定稿见 §4）

**候选 A：一次性全量生成（736 组一批）**——**否决**：生成器首轮必然有形状迭代（旗标/关系/dict 内联属性的边角语义），全量一次产出的返工面是 736×2；无分批对账点，错误定位成本高。[S]

**候选 B：按文件随机批**——**否决**：模型间有关系（`ext:relation`）与状态机依赖（WI20），随机批次造成跨批悬空引用，对账无自然边界。[S]

**候选 C：按模块 + 稳定性分层批（单模型端到端链先行）——采纳**，规则定稿见 §4。[S]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐方案一句话**：**双轨模型表 + 显式 layering + 离线生成**——每个模型落「`ModelTable` 数据面（字段/关系/旗标/动作，INV-1）+ 显式 `struct` + 生成 trait impl（热路径编译分派）」双轨产物；delta 定制统一为「基线模型表 + 显式 `DeltaLayer` 覆盖声明 + `merge_delta` 纯函数」（`_delta` 目录层叠与薄 `x:extends` 两种机制同链覆盖，delta 层 > 薄覆盖 > 基线）；标准行为（biz-gen 注入集）由**离线外部生成器**展开为生成 `.mbt`（第一裁决：编译期生成胜出，运行期裁剪否决，宏产出挂起）。

- **可行性**：仅用 guide 记载构造（`struct`/`enum`/`suberror`/`raise`/数组/`Map`/`match`）；scratch 包四后端（wasm/wasm-gc/js/native）`moon check --deny-warn` 0 告警 + `moon test --target all` 各 7/7 通过（§5），双轨 + layering + 生成骨架的最小闭环可行。[V]
- **优雅**：xmeta 的「模型即数据」气质被 `ModelTable` 直接承接（`_ErpFinVoucher.xmeta` 的 `<prop>` 元组 → `FieldMeta` 记录，一一对应）；`merge_delta` 把 nop 的 xdsl 合并器从「XML 节点树合并 + XPL 求值」塌缩为「结构体合并纯函数」，覆盖语义显式可测；生成物对齐 WI7 registry/WI10 ORM 边界/WI20 FSM 的既有方案面，无新范式引入。
- **效率**：实体访问走 struct 直接字段访问（生成 trait impl 的 `match` 分派可内联，WI7 INV-4 同款）；模型表查询只发生在模型消费边界（UI/schema/权限/对账），不进热路径；delta 合并发生在**装载期**（模型注册时一次），装载后模型表不可变。
- **取舍声明**：失去的是运行期改模型即生效的热更新能力（nop `_delta` + 装载顺序在 Java 侧支持不重启换模型）——MoonBit 侧环境差异改为**按 env 分别装载模型表集**（`_delta/<env>/` 的 env 维度 → 装载期选择 layering 集），改模型仍需重新生成/重启；这是放弃 XPL 运行时换来的显式化成本，登记 §7 R-3。

**迁移分批规则（定稿）**：

1. **批次 0（端到端链）**：凭证头单模型（`ErpFinVoucher`：`_ErpFinVoucher.xmeta` → `_ErpFinVoucher.xbiz` → `ErpFinVoucher.xmeta`/`.xbiz` 薄覆盖 → 生成产物），跑通「模型表 + struct + delta layering + 标准动作骨架」全链，即本文 §5 样例的生成器化。
2. **批次 1（稳定只读域）**：主数据/参数类模型（org/period/acctSchema/dict 类，模型稳定、动作以标准 CRUD 为主）——生成器边角语义（旗标/精度/dict）在此批打磨。
3. **批次 2（单据域按模块）**：fin → sal → pur → inv → mfg → ast → hr 逐模块推进；同模块内先「基线模型 + 标准 CRUD」后「xbiz 自定义动作」（自定义动作依赖服务层拆解，节奏与 WI19/WI20 对齐）。
4. **批次 3（覆盖层）**：`_delta/default/` 4 文件与薄覆盖链在各模块基线落地后接入 layering（覆盖声明的目标基线此时才存在）。
5. 每批次完成条件：该批模型「模型表 ↔ struct 对账测试」+「动作集对账（与 xbiz/gén 集合逐一比对）」全绿，方可进下一批。

**对账方法（定稿）**：(1) 字段对账——生成器输出 manifest（模型名 → 字段名/类型/旗标列表），MoonBit 侧对账测试从 `ModelTable` 重建同构列表并与 manifest 比对（§6 A-4 的机械化）；(2) 动作对账——manifest 记录 biz-gen 注入集（8 标准动作）+ xbiz 显式动作名，MoonBit 侧 `ModelTable.actions` 与之比对（INV-5）；(3) delta 对账——每个覆盖声明记录目标基线 + 覆盖摘要，合并结果表与 nop 侧合并语义的 golden 样例（`_delta` 4 文件 + 凭证薄覆盖）比对；(4) 差分向量来源——Java 侧既有模型驱动行为的测试（`nop-app-erp` 各 service 测试）作为批次 2 起的行为对账 oracle（单向，WI17 oracle 纪律同款）。

**子问题结论汇总**：(a) 双轨混合（模型表 + 显式 struct，候选 C）；(b) 模型表 layering（`DeltaLayer` 显式覆盖声明 + `merge_delta` 纯函数，两种覆盖机制同链，候选 C）；(c) 离线外部生成器产 `.mbt`（第一裁决，候选 C；宏产出挂起 §7 R-1）；(d) 端到端链先行 + 模块/稳定性分批 + manifest 对账（候选 C）。

## 5. MoonBit 代码（[V]）

scratch 包：`examples/prototypes/porting_verify/domain_delta/`（2026-12-26 已迁移入库）（独立 moon 包，gitignore，不入根 workspace；`moon.mod` + 单包 `domain_delta.mbt`）。

**验证命令与输出摘要**（2026-12-23 实跑；两处运行位置分别为 scratch 目录与 worktree 根）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/domain_delta
moon check --deny-warn        # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test --target all        # → Total tests: 7, passed: 7, failed: 0. [wasm] / [wasm-gc] / [js] / [native]（四后端全绿）

# 根工作区复跑（scratch 落盘后，确认仍绿）：
cd <worktree 根>
moon check --deny-warn        # → exit 0
moon test --target all        # → 32/32 [wasm]、32/32（1 unsupported）[wasm-gc]、34/34 [js]、33 项 [native]——与 scratch 前基线一致
```

无任何后端失败。[V]

核心代码（与 scratch 实跑版本一致，节选主干；内联测试 7 个见 scratch 文件）：

```moonbit
// 字段元数据：= xmeta <prop> 的 name/schema type/mandatory/updatable 最小面
#derive(Eq, Debug)
pub enum FieldType {
  Str
  Amount
  Bool
  Ref
}

#derive(Eq, Debug)
pub struct FieldMeta {
  name : String
  ftype : FieldType
  mandatory : Bool
  updatable : Bool
}

// 模型表：= xmeta <props>/<actions> 数据面（INV-1，WI7 registry 同范式）
#derive(Eq, Debug)
pub struct ModelTable {
  model_name : String
  primary_key : String
  fields : Array[FieldMeta]
  actions : Array[String]
}

// 覆盖声明（模型表 layering 的最小面；= delta 节点重写的抽象）
#derive(Eq, Debug)
pub enum FieldOverride {
  Add(FieldMeta)
  Rewrite(String, Bool, Bool)
  Remove(String)
}

// Delta 覆盖层（= _delta/default/ 一个整文件 x:extends="super" 覆盖）
#derive(Eq, Debug)
pub struct DeltaLayer {
  base_model : String
  field_overrides : Array[FieldOverride]
  add_actions : Array[String]
}

#derive(Eq, Debug)
pub suberror ModelError {
  UnknownField(String)
  MissingMandatory(String)
  ReadOnlyField(String)
  DuplicateField(String)
}

// Delta 合并：base + delta -> 合成模型表（覆盖优先；不修改基线，INV-3/4）
pub fn merge_delta(base : ModelTable, delta : DeltaLayer) -> ModelTable raise ModelError {
  if delta.base_model != base.model_name {
    raise ModelError::UnknownField(delta.base_model)
  }
  let fields : Array[FieldMeta] = []
  for f in base.fields {
    fields.push(f)
  }
  let actions : Array[String] = []
  for a in base.actions {
    actions.push(a)
  }
  for ov in delta.field_overrides {
    match ov {
      FieldOverride::Add(meta) =>
        if index_of_field(fields, meta.name) is Some(_) {
          raise ModelError::DuplicateField(meta.name)
        } else {
          fields.push(meta)
        }
      FieldOverride::Rewrite(name, mandatory, updatable) =>
        match index_of_field(fields, name) {
          Some(idx) => {
            let f = fields[idx]
            fields[idx] = { ..f, mandatory, updatable }
          }
          None => raise ModelError::UnknownField(name)
        }
      FieldOverride::Remove(name) =>
        match index_of_field(fields, name) {
          Some(idx) => ignore(fields.remove(idx))
          None => raise ModelError::UnknownField(name)
        }
    }
  }
  for a in delta.add_actions {
    actions.push(a)
  }
  { model_name: base.model_name, primary_key: base.primary_key, fields, actions }
}

// 基础模型表：手写对照 _ErpFinVoucher.xmeta 的 8 字段 + biz-gen 注入的 8 标准动作
pub fn voucher_base_table() -> ModelTable {
  {
    model_name: "ErpFinVoucher",
    primary_key: "id",
    fields: [
      { name: "id", ftype: Str, mandatory: true, updatable: false },
      { name: "code", ftype: Str, mandatory: true, updatable: true },
      { name: "voucher_type", ftype: Str, mandatory: true, updatable: true },
      { name: "voucher_date", ftype: Str, mandatory: true, updatable: true },
      { name: "org_id", ftype: Ref, mandatory: true, updatable: true },
      { name: "total_debit", ftype: Amount, mandatory: false, updatable: true },
      { name: "total_credit", ftype: Amount, mandatory: false, updatable: true },
      { name: "doc_status", ftype: Str, mandatory: true, updatable: true },
    ],
    actions: ["findPage","findList","findFirst","get","batchGet","delete","save","update"],
  }
}

// 生成 struct：手工展开 biz-gen 注入后的实体承载（金额 Double 占位，Decimal 归 WI8/WI19）
#derive(Eq, Debug)
pub struct VoucherHeader {
  mut id : String
  mut code : String
  mut voucher_type : String
  mut voucher_date : String
  mut org_id : String
  total_debit : Double
  total_credit : Double
  mut doc_status : String
}

// 生成式按名读取（= 生成 trait impl 的 match 分派，WI7 BeanOps 同形状）
pub fn VoucherHeader::field_str(self : VoucherHeader, name : String) -> String raise ModelError {
  match name {
    "id" => self.id
    "code" => self.code
    "voucher_type" => self.voucher_type
    "voucher_date" => self.voucher_date
    "org_id" => self.org_id
    "doc_status" => self.doc_status
    _ => raise ModelError::UnknownField(name)
  }
}

// 标准行为骨架 1：mandatory 校验（= xmeta 旗标驱动的校验注入）
pub fn validate(self : VoucherHeader, table : ModelTable) -> Unit raise ModelError {
  for f in table.fields {
    if f.mandatory && f.ftype != Amount {
      if self.field_str(f.name) == "" {
        raise ModelError::MissingMandatory(f.name)
      }
    }
  }
}

// 标准行为骨架 2：受控写入（先查模型表 updatable 旗标，再写 struct 字段）
pub fn set_field(self : VoucherHeader, table : ModelTable, name : String, value : String) -> Unit raise ModelError {
  match find_field(table, name) {
    Some(f) =>
      if f.updatable {
        match name {
          "id" => self.id = value
          /* …其余字段分支同构… */
          _ => raise ModelError::UnknownField(name)
        }
      } else {
        raise ModelError::ReadOnlyField(name)
      }
    None => raise ModelError::UnknownField(name)
  }
}

///|
test "delta 合并产生预期模型表（覆盖前后字段/行为差异）" {
  let base = voucher_base_table()
  let delta : DeltaLayer = {
    base_model: "ErpFinVoucher",
    field_overrides: [
      FieldOverride::Add({ name: "memo", ftype: Str, mandatory: false, updatable: true }),
      FieldOverride::Add({ name: "posted", ftype: Bool, mandatory: false, updatable: false }),
      FieldOverride::Rewrite("doc_status", true, false),
      FieldOverride::Remove("total_credit"),
    ],
    add_actions: ["post"],
  }
  let merged = merge_delta(base, delta)
  let ds = find_field(merged, "doc_status").unwrap()
  assert_true(ds.mandatory && !ds.updatable)          // 覆盖后 doc_status 只读
  assert_eq(find_field(merged, "total_credit"), None) // 覆盖后 total_credit 移除
  assert_eq(merged.fields.length(), 9)
  assert_true(merged.actions.contains("post"))        // 动作 +1
  assert_eq(find_field(base, "memo"), None)           // 基线不被修改
}

///|
test "标准行为：mandatory 校验与受控写入（覆盖前后差异）" {
  let base = voucher_base_table()
  let v = VoucherHeader::new()
  set_field(v, base, "doc_status", "DRAFT")           // 覆盖前可写
  assert_eq(v.doc_status, "DRAFT")
  let merged = merge_delta(base, { base_model: "ErpFinVoucher",
    field_overrides: [FieldOverride::Rewrite("doc_status", true, false)],
    add_actions: [] })
  let r = (set_field(v, merged, "doc_status", "POSTED") catch { err => Err(err) } noraise { _ => Ok(()) })
  match r {
    Err(ModelError::ReadOnlyField(name)) => assert_eq(name, "doc_status") // 覆盖后写被拒
    _ => fail("expected ReadOnlyField")
  }
}
```

样例覆盖点（7 个内联测试）：基础模型表还原 xmeta 字段面与 biz-gen 标准动作、覆盖前差异、delta 合并产生预期模型表、错误目标模型报错、生成 struct 字段与模型表对账、mandatory 校验与受控写入覆盖前后差异、重复新增/移除不存在字段报错。scratch 实测获得的新工具链事实：`not(expr)` 已废弃须用 `!expr`；`Array::new()` 已废弃须用 `[]`/`Array(capacity=...)`；`Array` 无 `indexOf` 方法（手写索引循环）；`Option` 的 `is_empty()` 已废弃须用 `is None`；struct 未写路径的字段加 `mut` 会报 `unused_mut`（不可变承载即可）。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/domain_delta` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/domain_delta` → 四后端各 7/7，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

可执行验收（每条对应一个可运行命令或测试名）：

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | scratch 样例编译零告警 | `moon check --deny-warn -p examples/prototypes/porting_verify/domain_delta` exit 0 |
| A-2 | scratch 全后端测试通过 | `moon test --target all` 输出 wasm/wasm-gc/js/native 各 `7, passed: 7` |
| A-3 | delta 合并函数对样例覆盖产生预期模型表 | scratch 测试 `"delta 合并产生预期模型表（覆盖前后字段/行为差异）"`：doc_status 只读、total_credit 移除、动作 +1、基线不被修改 |
| A-4 | 生成 struct 字段与模型表对账 | scratch 测试 `"生成 struct 字段与模型表对账"`：struct 按名读取字段全部存在于模型表、模型表字段计数与 struct 存储位一致（全量版为 manifest 对账，§4） |
| A-5 | 旗标语义保留（INV-6） | scratch 测试 `"标准行为：mandatory 校验与受控写入（覆盖前后差异）"`：覆盖前写入成功、覆盖后 `ReadOnlyField` |
| A-6 | 合并纯函数性（INV-3） | 测试断言 `merge_delta` 后基线表不变（`find_field(base, "memo")` 为 None） |
| A-7 | 根工作区不受影响 | worktree 根 `moon check --deny-warn` 与 `moon test --target all` exit 0（scratch 完成后复跑） |
| A-8 | 文档引用无悬空 | `node tools/check-doc-references.mjs` 等 age-docs 三命令 exit 0 |

**原型归置（双分支写死）**：分级标准要求 P0/P1 难点有原型或说明理由；M6 现有原型清单（WI26–WI32）不含 ERP 域模型原型。处理如下：

- **分支一（推荐）**：建议 roadmap M6 增补 **domain_delta 原型 WI**（如 `domain_codegen`，deps WI18/WI10/WI20），交付：xmeta/xbiz → `.mbt` 离线生成器（含 manifest 输出）+ 批次 1（稳定只读域）真模型的生成产物 + manifest 对账 runner + `_delta` 4 文件的 layering golden。落盘为 `examples/prototypes/domain_codegen/`，设计输入即本文档 §4/§5；落盘后在本目录登记原型索引。
- **分支二（若 coordinator 否决增补）**：生成器与批次 1 落地**推迟至 WI19/WI20 开工时的前置任务**（两者都消费生成产物，届时生成器必然要建），推迟期间批次 0 端到端链以本文 §5 scratch（[V]）为最小可运行验证，全量模型生成不得在无原型 WI 或无前置任务登记的情况下「按需」零散开工（无 as-needed 残留）。

后续增量验证计划：Java 侧模型驱动行为测试作为批次 2 起的行为 oracle；`_delta/default/nop/web/xlib/flux-control.xlib` 的 picker 标签重写作为 layering golden 的第一个真实向量（其 5 个 tag 重写 + 70 个 tag 继承不变可机械断言）。

## 7. 风险与未决点

- **R-1 宏产出手段未定型**：自定义编译期宏读模型描述生成代码的能力未在 guide 记载（§3.3 候选 A，[U] 未实测）。影响：若实测可行，可替换外部生成器为同等形状（少一步构建脚本）；若不可行，维持离线生成器。观察方式：domain_delta 原型 WI（分支一）首项实测。
- **R-2 覆盖声明粒度抽象**：`FieldOverride::Rewrite` 是语料节点重写的最小化抽象；`x:override="bounded-merge"`（`NopAuthOpLog.view.xml` 第 5/6 行）等细粒度合并模式、xlib tag 级重写（`flux-control.xlib` 的 5 tag 重写）需要扩展覆盖声明枚举或按「整模型覆盖 + 显式重写清单」分层。影响：批次 3 接入真实 delta 时声明面可能扩。观察方式：以 flux-control layering golden（§6）先验证一个真实向量再定型枚举。
- **R-3 热更新语义损失**：运行期改模型即生效（Java 侧装载顺序 + 模型缓存刷新）在 MoonBit 侧改为按 env 装载 layering 集，改模型需重新生成/重启。影响：运维形态变化，需在交付文档向实施侧声明。观察方式：批次 3 交付评审确认 env 维度装载是否覆盖全部现存 `_delta/<env>` 用法（语料现仅 `default` 一层）。
- **R-4 自定义动作脚本面**：xbiz `<source>` 内嵌 XPL 过程脚本（如 `ErpFinEmployeeAdvance.xbiz` 的 `inject('...Processor').submitForApproval(...)`）的 MoonBit 承接（服务层显式函数 + WI11 表达式前端）是批次 2 的最大不确定性；依赖 WI10 ORM 边界与 WI19 服务层拆解定型。观察方式：WI19/WI20 方案评审回查本文 §4 批次 2 条款。
- **R-5 xmeta 边角语义**：`dict`/`stdDomain`/`precision/scale`/`i18n-en:` 内联/UI 绑定（`ui:show`）等属性的长尾语义未逐一建模（§5 只取 4 属性最小面）。影响：批次 1 生成器需补齐；漏项由 manifest 对账兜住（对账 manifest 覆盖 xmeta 全属性集）。观察方式：批次 1 完成条件（§4 规则 5）的 manifest 属性集覆盖审计。
- **R-6 MoonBit 工具链演进**：本轮已踩 `not()`/`Array::new()`/`is_empty()` 废弃（§5 工具链事实）。影响：scratch/生成产物需随 moon 升级维护。观察方式：升级后在 `examples/prototypes/porting_verify/domain_delta/`（2026-12-26 已迁移入库） 复跑 `moon check --deny-warn && moon test --target all`。

## 8. 证据

源码（ERP 语料只读 `/Users/abc/app/nop-app-erp`；biz-gen.xlib 干净原件取 `/Users/abc/app/nop-entropy-r8base`——ERP 语料内 nop-entropy 仅有 `_dump/_tmp` 副本，禁取；均已在引用前 `ls`/`grep`/`wc` 核验，不含 `_tmp/`/`_dump/`/`target/`/构建副本）：

- **gen-extends 调用点（带行号）**：`/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/_ErpFinVoucher.xbiz`（第 4–7 行 `x:gen-extends` → `biz-gen:DefaultBizGenExtends xpl:lib="/nop/core/xlib/biz-gen.xlib" forEntity="true" entityName="app.erp.fin.dao.entity.ErpFinVoucher"`；第 9–11 行 `x:post-extends` → `DefaultBizPostExtends`；全文件 13 行，仅 `<actions/>` 空壳）——三层栈中「运行期求值注入」的锚点（子问题 c）
- `/Users/abc/app/nop-entropy-r8base/nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/biz-gen.xlib`（第 23–31 行 `DefaultBizGenExtends` tag 定义、第 29 行委托 `GenAbstractCrudMethods`；第 33–40 行 `DefaultBizPostExtends` 含 `TaskFlowSupport`/`StateMachineSupport`；第 118–216 行 `GenAbstractCrudMethods` 注入的 8 个 `xdsl:abstract="true"` 标准动作：`findPageBase`:129、`findPage`:142、`findList`:145、`findFirst`:149、`get`:153、`batchGet`:168、`delete`:181、`save`:188、`update`:201）——标准行为集合的确定性来源（INV-5）
- `/Users/abc/app/nop-app-erp/module-finance/erp-fin-meta/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/_ErpFinVoucher.xmeta`（第 11–17 行 `meta-gen:DefaultMetaGenExtends`/`DefaultMetaPostExtends`；第 23 行起 17 个 `<prop>`：`mandatory`/`queryable`/`updatable`/`ui:show` 旗标 + `<schema domain/precision/scale/dict>`；`ext:relation` 外键属性）——模型要素证据（子问题 a）
- `/Users/abc/app/nop-app-erp/module-finance/erp-fin-meta/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/ErpFinVoucher.xmeta`（第 2 行 `x:extends="_ErpFinVoucher.xmeta"` 的薄覆盖：安全屏蔽 `totalDebit/totalCredit` 内部访问）——薄 `x:extends` 基线继承覆盖机制锚点（子问题 b）
- `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/ErpFinVoucher.xbiz`（第 2 行 `feat:featId="FIN-VOUCHER-001" x:extends="_ErpFinVoucher.xbiz"`）——xbiz 侧薄覆盖锚点（子问题 b，与 `_delta` 并列的第二种覆盖机制）
- **delta 层叠实存形态（带行号）**：`/Users/abc/app/nop-app-erp/app-erp-all/src/main/resources/_vfs/_delta/default/nop/web/xlib/flux-control.xlib`（第 9 行注释自述 `x:extends="super" 继承基线`、第 25 行 `<lib x:extends="super">`；整文件级继承 + 5 个 picker tag 的 source 重写，其余约 70 tag 继承不变——非节点级 patch）——delta merge 真实形态锚点（INV-4）
- `/Users/abc/app/nop-app-erp/app-erp-all/src/main/resources/_vfs/_delta/default/nop/auth/pages/NopAuthOpLog/NopAuthOpLog.view.xml`（第 2 行 `x:extends="super"`；第 5/6 行 `x:override="bounded-merge"` 合并模式声明 + `rowActions` 内新增 action）——delta 节点重写 + 合并模式证据（R-2）
- `/Users/abc/app/nop-app-erp/app-erp-all/src/main/resources/_vfs/_delta/default/`（全目录 4 文件：`erp/xlib/erp-page-lib.xlib`、`nop/auth/pages/NopAuthOpLog|NopAuthSession` 两 view、`nop/web/xlib/flux-control.xlib`；`find` 实测，env 维度现仅 `default`）——delta 层叠全量清单（R-3）
- `/Users/abc/app/nop-app-erp/module-finance/erp-fin-codegen/src/test/java/app/erp/fin/codegen/ErpFinCodeGen.java`（第 21 行 `XCodeGenerator.runPostcompile(projectDir, "/", false)`）——codegen 构建期入口（子问题 c：生成在构建期、求值在运行期的双段形态）
- `/Users/abc/app/nop-app-erp/module-finance/erp-fin-codegen/pom.xml`（第 38–41 行 `org.codehaus.mojo:exec-maven-plugin`）——codegen 的 maven 触发（`erp-fin-meta`/`erp-fin-app` 等 5 个 pom 同款，`grep` 实测）
- `/Users/abc/app/nop-app-erp/module-sales/erp-sal-meta/src/main/resources/_vfs/erp/sal/model/ErpSalOrder/_ErpSalOrder.xmeta`（第 108–111 行 `approveStatus` 属性 + `dict="wf/approve-status"`）——统一审批轴在模型层的形态（跨 WI20 接口证据）
- `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinEmployeeAdvance/ErpFinEmployeeAdvance.xbiz`（第 1–50 行：薄 `x:extends` + `submitForApproval`/`approve`/`reject`/`reverseApprove` 自定义 mutation，`<source>` 内嵌 `inject('...Processor')` XPL 脚本 + `<auth permissions=...>`）——自定义动作与脚本面证据（R-4）
- 模型计数：`find /Users/abc/app/nop-app-erp -path '*src/main/resources/_vfs*' -name '*.xbiz' | grep -v target | wc -l` → 736；同口径 `*.xmeta` → 736（2026-12-23 实测，与盘点 D1 一致）

本仓库：

- 语言构造依据：`docs/moonbit-guide/02-language/types-and-patterns.md`、`docs/moonbit-guide/02-language/generics-traits-visibility.md`、`docs/moonbit-guide/02-language/errors-and-effects.md`（`suberror`/`raise`/`catch`/`noraise`）；工程链：`docs/moonbit-guide/03-engineering/packages-and-build.md`
- 可复用方案：`docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md`（WI7 registry/meta 表范式、宏挂起先例）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`（WI10）、`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/05-test-migration.md`（WI17 oracle 纪律）
- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/domain_delta/`（2026-12-26 已迁移入库）（`moon check --deny-warn` 0 告警；`moon test --target all` wasm/wasm-gc/js/native 各 7/7 通过；根工作区复跑仍绿）
- 盘点依据：`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md` D1（模型计数 736×2 与本次实测一致）
