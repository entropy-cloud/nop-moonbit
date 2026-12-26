# TS 类型系统 → MoonBit：unions/optionals/结构化类型/泛型

> 源项目：flux · 影响面：`flux-core/src/types/` 契约层（33 文件）+ 全 renderer props 契约面 + `unknown/any` 值边界 · 证据：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证）
> 状态：方案（样例已验证）
> 对应 WI：M3-WI15 · 对应盘点：[00-inventory.md](00-inventory.md) D3（严重度=高，≈P0）+ N1 · 前置：[02-state-model.md](02-state-model.md) INV-S7（N1 深度处理归本 WI）· 语言构造依据：[../../02-language/types-and-patterns.md](../../02-language/types-and-patterns.md)、[../../02-language/generics-traits-visibility.md](../../02-language/generics-traits-visibility.md) · Value 建模衔接：[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8）

## 1. 问题

flux 的包间契约本身就是 TS 类型：`packages/flux-core/src/types/` 33 个契约文件里，字符串字面量 union（`ValidationTrigger = 'change' | 'blur' | 'submit'`，`schema.ts` 第 40 行）、组合 union（`SlotRuleKind = SlotKind | 'literal' | 'action'`，`schema.ts` 第 171 行）、工具类型派生（`SchemaDefRule = Omit<SlotRule, 'kind'> & { kind: SchemaDefRuleKind }`，`schema.ts` 第 281 行）、递归结构（`SchemaInput = BaseSchema | BaseSchema[]`，`schema.ts` 第 97 行）与结构化类型（`RendererComponentProps` 的 props 形状契约，`renderer-core.ts` 第 186 行）交织成编译期契约网。MoonBit 是 nominal + enum 的静态类型系统：structural 兼容、工具类型派生、字符串字面量 union、条件类型/映射类型（`NamedSchemaKeys`，`schema.ts` 第 424 行）都没有直接对应物；而映射决策约束 WI13 的 ABI 形状，映射偏差会被包边界放大（盘点 D3 ≈P0）。

类型面密度实测（复现命令见 §3；语料只读取证，未引用 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/`）：`packages/flux-core/src` 内 ` | ` 出现 schema.ts 43 处、actions.ts 50 处、renderer-definition-types.ts 24 处、renderer-core.ts 23 处 [V]；工具类型 `Record<` 298、`Readonly<` 60、`Partial<` 26、`NonNullable<` 28、`Omit<` 9、`Exclude<` 9、`Pick<` 2 [V]；`unknown`（词边界精确匹配）620 处、`any` 57 处 [V]——`unknown` 高密度集中在 adapter/编译选项/求值边界，即盘点 N1。**如实记录：`flux-core/src` 无任何 `infer` 命中**（`grep -rnoE "\binfer\b" packages/flux-core/src --include='*.ts' | wc -l` = 0 [V]），即条件类型的「推断分支」在本语料未使用，条件类型仅以 `extends ? :` 收窄键代数的形式出现（`schema.ts` 第 425 行、契约测试 `event-field-type.test.ts` 第 36 行）——这大幅收窄裁剪策略需要覆盖的面。

要回答四个子问题：(a) union 映射——字面量 union / 判别 union / 带字符串兜底的大开放 union → MoonBit enum 的形态（含穷尽性替换 TS 判别收窄）；(b) optional/null——`?:` 可选属性（全语料宽口径 `?x:` 计 1466 处 [V]，含三元噪声仅示量级）与 `null/undefined` 双空 → `Option[T]`/缺省字段的规则，及 TS 侧未开启 `exactOptionalPropertyTypes`（`tsconfig.base.json` 第 10 行 仅 `"strict": true` [V]）带来的「缺失 vs 显式 undefined」歧义差异；(c) structural → nominal 的显式化代价/收益与工具类型（Omit/Pick/Partial/Record 等）→ 手写 struct/泛型/trait 的映射表（粒度裁决）；(d) 泛型与约束——`<S extends BaseSchema>`（`renderer-definition-types.ts` 第 132 行）、条件类型/映射类型 → trait 约束泛型的可达范围与条件类型的裁剪策略；`unknown/any` → N1 裁决（统一 `Value` 叶子 vs per-site 具体类型化的分界规则），落地 [02-state-model.md](02-state-model.md) INV-S7。

## 2. 约束与不变量

1. **INV-T1 类型安全不回退**：映射后不得引入无类型逃逸口（MoonBit 侧禁止出现「TS `any` 的等价物」）。`unknown` 的收口是 `Value` enum + 显式 `as_*` 逃逸函数（返回 `Option`，非匹配变体返回 `None` 不 panic）；每处 `as_*` 调用必须可追溯到 TS 侧同位置的类型判断。可验证：§6 A-1 正反例测试。
2. **INV-T2 公共 API 面稳定（契约等价）**：工具类型派生（`Omit`/`&` 交叉）改手写 struct 后，字段集与 TS 原型逐字段一致，用契约测试钉住（字段对账），防止手写展开与 TS 侧派生定义漂移。可验证：§6 A-2。
3. **INV-T3 穷尽性等价**：TS 判别 union 的 `x.kind === 'prop'` 收窄在 MoonBit 侧必须由穷尽 `match` 承担；漏分支是编译错误（guide G20）。新增 TS 判别成员时 MoonBit 编译失败——这是「契约变更强制编译期暴露」的等价物。可验证：§5 样例 ②。
4. **INV-T4 双空坍缩显式化**：`null` 与「属性缺失」在 MoonBit 侧坍缩为 `None`（不可区分，语义损失显式登记）；TS 侧因未开 `exactOptionalPropertyTypes` 可「显式赋 undefined 清空属性」，MoonBit 侧对应「赋 `None`」——规则唯一、无歧义。schema JSON 往返处若确需区分 null 与缺失，用 `VNull`（Value 内）区分，字段存在性由容器（`Map`/struct 字段）承载。可验证：§6 A-3。
5. **INV-T5 N1 叶子对齐 WI8（INV-S7 落地）**：ABI/内核边界的动态值叶子统一 `Value` enum，变体集对齐 [../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（`VNull/VBool/VInt/VDec/VStr/VList/VMap`）；kernel 内部不变量字段（revision、计数器、commit 序号）保持具体类型，不走 `Value` 装箱。`[02-state-model.md](02-state-model.md)` 的 `Value` 最小子集占位按本方案扩型，StateTree 骨架与通知设计不变。可验证：§6 A-4。

## 3. 候选方案（含否决理由）

统计口径（review 采纳：显式命令、可复现）：`cd /Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src` 后 `for t in Omit Pick Partial Record Readonly Exclude NonNullable; do printf "%s %s\n" "$t" "$(grep -ro "$t<" . | wc -l | tr -d ' ')"; done` → Omit 9 / Pick 2 / Partial 26 / Record 298 / Readonly 60 / Exclude 9 / NonNullable 28 [V]；`grep -rno "unknown" -w --include='*.ts' . | wc -l` = 620、`\bany\b` = 57 [V]；`grep -rnoE "\binfer\b" --include='*.ts' . | wc -l` = 0（无 `infer`，条件类型只有 `extends ? :` 与映射类型两形 [V]）；`grep -rnE "<[A-Z][A-Za-z]* *(extends|:)" --include='*.ts' .` 命中 `S extends BaseSchema` 形约束 15+ 处（`schema.ts` 第 434 行、`node-identity.ts` 第 155/281 行、`renderer-definition-types.ts` 第 65/72/132 行、`renderer-core.ts` 第 79 行、`manifest.ts` 第 37/44 行 等）[V]。

### (a) union 映射

- **A-1 enum 直映射（推荐）**：字面量 union → enum 变体；判别 union 的判别字段折叠为构造器标签；字符串反序列化边界加 `parse : String -> T?` 收窄函数。优点：穷尽 match 替代判别收窄（INV-T3），新增成员编译期强制暴露；`#derive(Eq)` 支撑比较。缺点：TS 侧 union 可与 string 兼容赋值，MoonBit 需在 JSON/schema 边界显式 parse。
- **A-2 带标签 struct + 校验函数**：`struct SlotRule { kind : String, .. }` + `validate_kind()`。否决理由：`kind : String` 放弃穷尽性，等价于把 TS 编译期契约降级为运行期校验，违反 INV-T1；且 match 无构造器标签可用。**否决：类型安全回退。**[V]（构造依据：guide types-and-patterns §2/§3）
- **A-3 String 类型别名 + guard 函数族**：`type ValidationTrigger = String` + `is_valid_trigger()`。否决理由：别名不产生新类型（guide types-and-patterns §2 [S]），所有 String 可静默赋入，类型安全为零；仅适合过渡期机械替换，不作为方案。**否决：同 INV-T1。**[S]

### (a') 大开放 union（string 兜底）

- **A-1' enum + `Other(String)` 变体（推荐）**：已知成员枚举为变体，未知串进 `Other(s)` 保真携带（TS 侧 `SlotRuleKind = SlotKind | 'literal' | 'action'` 的开放演进场景）。优点：往返不丢值、比较/序列化可定义、新增已知成员仍是编译期事件。缺点：`match` 需处理 `Other` 分支（显式承认开放性，属语义损失登记而非缺陷）。
- **A-2' 只枚举已知成员，未知即报错**：schema 编译期直接产出诊断。否决理由：flux 侧多处允许未知 kind 透传（如 `raw` 槽位值保留语义），丢弃未知值破坏数据保真。**否决：语义丢失。**[S]（`schema.ts` 第 61 行 「value preserved verbatim」注释）
- **A-3' 全部退化为 String**：放弃枚举。同 A-3 否决。**否决：类型安全回退。**

### (b) optional/null 映射

- **B-1 `?:` → `T?` 字段 + 显式缺省（推荐）**：可选字段一律 `T?`；`x ?? def` 缺省语义用 `Option::unwrap_or`。`null` 与缺失坍缩为 `None`（INV-T4 登记）。优点：与 stdlib `Option` 生态（`get`/`unwrap_or`/`?` 传播）无缝；struct 字段要么在要么不在，无 TS「显式 undefined」歧义（flux 未开 `exactOptionalPropertyTypes`，`x?: T` 可赋 undefined——MoonBit 侧该歧义天然消失）。缺点：逐字段访问多一层解构。
- **B-2 全字段必填 + `Default` 缺省值**：struct 无 `?`，缺省走 `#derive(Default)`。否决理由：schema 往返必须保留「字段是否存在」信息（编译诊断区分「未提供」与「提供了 null」的既有行为，`schema.ts` 第 194 行 附近 booleanLike/shape 可选语义），全必填丢信息。**否决：语义丢失。**[S]
- **B-3 自定义 `enum Optional[T] { Missing; Null; Some(T) }` 三态**：显式区分 null 与缺失。否决理由：多数站点不需要三态（仅 JSON 往返边界需要，而那里已用 `Value::VNull` 承载），通用三态让每个访问点多一层匹配、且与 stdlib `Option` 生态脱节；按 INV-T4 仅在往返边界用 `Value` 区分即可。**否决：复杂度/收益不成比。**

### (c) structural → nominal 与工具类型

- **C-1 手写展开 + 契约测试钉字段集（推荐，工具类型粒度裁决：逐类型手写）**：`Omit<T,'kind'> & { kind: K }` 类交叉派生改手写 struct（字段复制 + 窄化重声明），配字段对账测试（INV-T2）。structural 兼容点（依赖形状满足的类型）改显式 `trait`（行为面）或具体 struct（数据面）。优点：MoonBit 无类型级计算（无 HKT/映射类型），手写是唯一可达路径；对账测试把「漂移」从编译期移到测试期，仍机械化。缺点：TS 侧改派生定义时需手工同步（风险由 §6 A-2 兜底）。
- **C-2 泛型 trait 近似工具类型**：写 `trait Partial[T]`、`trait Omit[T, K]` 式抽象。否决理由：MoonBit 泛型无类型级投影能力（guide generics-traits §2：约束只有 trait 名，无类型映射 [S]），trait 只能约束行为不能产出新形状；强行近似只能退化为运行期 `Map`，失去字段级静态检查。**否决：技术不可行。**[S]
- **C-3 放弃精确等价、契约面统一 `Value` blob**：派生类型整块退化为动态值。否决理由：契约类型就是包间编译契约（盘点 D3），退化为动态值使整个 kernel 契约面失去静态保障。**否决：INV-T1 回退。**

### (d) 泛型/约束与 N1（unknown/any）

- **D-1 trait 约束泛型 + 统一 `Value` 叶子 + per-site 例外（推荐，N1 裁决）**：`<S extends BaseSchema>` → `[T : SchemaLike]`（编译期检查、运行期零开销，无擦除）；条件类型/映射类型（`NamedSchemaKeys`/`SlotKey`，`schema.ts` 第 424–437 行）**裁剪**为「显式键常量表 + 完整性测试」（编译期键代数不映射，理由同 C-2）；`unknown/any` 边界叶子统一 `Value`（对齐 WI8 变体集，INV-T5），**per-site 例外规则**：① kernel 内部不变量（revision/计数/序号）用具体类型；② 类型已知的站点（如 `triggers : Array[ValidationTrigger]`）直接用契约类型，不裹 `Value`；③ `Value → 具体` 的逃逸口只有显式 `as_*`（返回 `Option`）。
- **D-2 全站点 `Value`（无例外）**：否决理由：内部不变量裹 `Value` 强制处处解构/装箱，`revision : Int` 变成 `VInt` 加比较样板，纯噪声；且丧失「内部不变量静态防错」。**否决：优雅性 + 效率。**
- **D-3 per-site 全具体类型 + adapter 函数族（保留 TS 现状直译）**：否决理由：620 处 `unknown` 逐站点定型的审计成本高且无统一边界，WI14 状态树/WI16 求值返回值将各自发明叶子类型，违背 INV-T5 对齐 WI8 的裁决（N1 的初衷就是消灭分裂建模）。保留 adapter **语义**（`value-adapter.ts` 的 `ValueAdapter` 接口编译为显式转换函数族），但叶子载体统一 `Value`。**否决：边界分裂。**

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐 A-1/A-1' + B-1 + C-1 + D-1 的组合**：union 走 enum（开放集合加 `Other(String)`），optional 走 `T?`，工具类型走手写展开 + 对账测试，泛型走 trait 约束，`unknown` 叶子统一 `Value` + per-site 例外 + 条件类型裁剪。

映射规则表（每行 TS 构造 → MoonBit 构造 + 语义损失标注；均被 §5 scratch 覆盖或为 guide 记载构造）：

| TS 构造（语料锚点） | MoonBit 构造 | 语义损失标注 |
| --- | --- | --- |
| 字符串字面量 union `ValidationTrigger`（`schema.ts` 第 40 行） | enum 变体 + 边界 `parse : String -> T?` | TS 允许未收窄的 string 流入，MoonBit 强制边界收窄（收紧，非损失） |
| 判别 union `Slot` 七 kind（`schema.ts` 第 323 行/338） | enum 构造器（判别字段折叠为标签） | 无损失；漏分支从运行期 if 变编译错误（INV-T3） |
| 开放 union `SlotRuleKind`（`schema.ts` 第 171 行） | enum + `Other(String)` | 未知成员不再参与穷尽检查（显式 `Other` 分支兜底） |
| `?:` 可选属性（`schema.ts` 第 80 行/90/194） | `T?` 字段 + `unwrap_or` 缺省 | `null` 与缺失坍缩为 `None`（INV-T4）；TS 未开 `exactOptionalPropertyTypes` 的「显式 undefined」歧义消失 |
| `T \| null` 双空 | `T?`（值层 `VNull` 于 `Value` 内区分） | 同上 |
| `Omit<T,'kind'> & { kind: K }`（`schema.ts` 第 281 行） | 手写 struct + 字段对账测试（INV-T2） | 派生关系显式化；TS 改派生定义需同步手写（测试兜底） |
| `Exclude<U, M>`（`schema.ts` 第 71 行 `SchemaDefRuleKind`） | 手写去成员后的 enum | 同上 |
| `Partial<T>`（26 处） | 全 `?` 字段 patch struct + `apply_patch` | spread 覆盖语义裁剪为「`None` 不覆盖」（显式规则） |
| `Record<string, X>`（298 处） | `Map[String, X]` | 无字段级静态检查（TS 索引签名本就无字段检查，无损失） |
| `ReadonlyArray<T>` / `Readonly<T>`（60 处） | `ReadOnlyArray[T]` / `pub` struct（只读） | 无 |
| keyof/映射/条件类型（`schema.ts` 第 424 行–437） | 显式键常量 + 运行期键表 + 完整性测试 | 编译期键代数降为测试期断言（条件类型裁剪策略） |
| `<S extends BaseSchema>`（`renderer-definition-types.ts` 第 132 行） | `[T : SchemaLike]` trait 约束 | 约束从「形状满足」变「显式 impl」，跨包兼容需显式声明（structural→nominal 的显式化代价） |
| structural 接口契约（`renderer-core.ts` 第 186 行） | `trait`（行为）/ struct（数据） | 同上；收益是 impl 一致性与 `&Trait` 对象能力 |
| `unknown`/`any`（620/57 处，adapter/求值边界） | `Value` enum（WI8 变体集）+ 显式 `as_*` 逃逸口 | 非 `as_*` 路径无逃逸（INV-T1）；TS 的隐式收窄变显式匹配 |
| kernel 内部不变量（revision/计数/序号） | 具体类型（per-site 例外，不走 `Value`） | 无 |

- **可行性**：所有构造均为 guide 记载能力（enum/struct/`#derive`/`Option`/`Map`/trait/泛型约束/guide G20 穷尽 match），scratch 包 `moon check --deny-warn` 0 告警、`moon test --target all` 四后端全绿（§5）。[V]
- **优雅**：与 flux 概念一一对应——TS union ↔ enum 变体、`kind` 判别 ↔ 构造器标签、`??` ↔ `unwrap_or`、`Omit & {..}` ↔ 手写 struct、`Record` ↔ `Map`；per-site 例外规则只有 3 条且可机械判定。
- **效率**：enum 无装箱（variant 直接携带载荷）；`Value` 叶子仅在边界与动态容器出现，热路径内部不变量保持具体类型（D-1 例外 ①）；trait 约束泛型静态分派零开销（无擦除）。[S]
- **取舍**：结构化类型改 nominal 是全表最大的显式化成本——跨包「形状即兼容」消失，兼容关系必须 `impl` 声明；换来的是 impl 一致性检查与无歧义的 ABI 面（对 WI13 是净收益）。工具类型手写展开把「改派生定义自动传播」降级为「改定义 + 修对账测试」，是效率换可达性的取舍。

## 5. MoonBit 代码（`[V]`，样例已验证）

最小样例集：`examples/prototypes/porting_verify/ts_types/`（2026-12-26 已迁移入库）（独立 moon 包，自有 `moon.mod`/空 `moon.pkg`，不并入根 workspace；`_tmp/` 为 gitignore 目录，样例不进交付树）。核心骨架（`ts_types.mbt`，完整以 scratch 为准）：

```moonbit
// (a1) 字符串字面量 union → enum（`schema.ts` 第 40 行）
#derive(Eq, Debug)
pub(all) enum ValidationTrigger { Change; Blur; Submit }
pub fn ValidationTrigger::parse(s : String) -> ValidationTrigger?   // 反序列化边界收窄

// (a2) 判别 union → enum（`schema.ts` 第 338 行，kind 折叠为构造器标签）
pub(all) enum Slot {
  Prop(String, ValueShape?); Region(String, Bool); Event(String, ValueShape?)
}

// (a3) 开放 union → enum + Other(String)（`schema.ts` 第 171 行）
pub(all) enum SlotRuleKind { PropKind; ..; ActionKind; Other(String) }

// (b) `?:` → T? 字段（`schema.ts` 第 80 行/90/194）
pub(all) struct SlotRuleLike {
  key : String?; shape : ValueShape?; boolean_like : Bool?
  triggers : Array[ValidationTrigger]?
}

// (c1) Omit<T,'kind'> & { kind: K } → 手写 struct（`schema.ts` 第 281 行）
pub(all) struct SchemaDefRule {
  key : String?; shape : ValueShape?; boolean_like : Bool?
  kind : SlotRuleKind
}

// (d) <S extends BaseSchema> → trait 约束（`renderer-definition-types.ts` 第 132 行）
pub(open) trait SchemaLike { type_name(Self) -> String; slot_keys(Self) -> Array[String] }
pub fn[T : SchemaLike] compile_slot_keys(schema : T) -> Array[String]

// (N1) unknown/any → Value 叶子（对齐 WI8）+ per-site 例外逃逸口
#derive(Eq, Debug)
pub(all) enum Value {
  VNull; VBool(Bool); VInt(Int64); VStr(String)
  VList(Array[Value]); VMap(Map[String, Value])
}
pub fn Value::as_str(self : Value) -> String?
pub fn Value::as_int(self : Value) -> Int64?
```

样例覆盖七类：① literal union enum（含 parse + `unwrap_or` 缺省）；② discriminated union enum（穷尽 match 替代判别收窄）；③ 开放 union `Other(String)` 往返；④ optional→`Option`（None 缺省 vs Some 显式值）；⑤ 工具类型对应（Omit 手写 struct + Partial patch 合并 + structural→trait 显式 impl）；⑥ 泛型 trait 约束 + 条件类型裁剪（键表完整性函数）；⑦ `Value` 叶子 + per-site 例外（`as_*` 正反例）。每类附内联测试。

注：scratch 中 `Slot` 构造器用位置参数书写；MoonBit 构造器亦支持 `label~` 标签参数（guide types-and-patterns §2 G7 [S]），判别字段信息由构造器标签承载不受影响。

**实测记录**（2026-12-23，moon 0.1.20261207 / moonc v1.0.0-rc2）：

| 命令 | 结果 |
| --- | --- |
| `moon check --deny-warn -p examples/prototypes/porting_verify/ts_types` | exit 0，0 warnings 0 errors |
| `moon test --target all -p examples/prototypes/porting_verify/ts_types` | exit 0；wasm 7/7、wasm-gc 7/7、js 7/7、native 7/7，四后端全绿 |

根工作区复跑：`moon check --deny-warn` exit 0、`moon test --target all` exit 0，仍全绿（§6 A-6）。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/ts_types` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/ts_types` → 四后端各 7/7，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

| # | 验收标准 | 可执行判据 |
| --- | --- | --- |
| A-1 | INV-T1 逃逸口规则有正反例：合法 `as_int(VInt)` 返回 `Some`、非法 `as_int(VStr)` 返回 `None`，无 panic 路径 | §5 scratch 测试 ⑦ [V]；正式移植时每处 `as_*` 调用点与 TS 侧类型判断逐点对账 |
| A-2 | INV-T2 工具类型对账：每个手写展开 struct 的字段集与 TS 派生原型逐字段一致 | 移植期 checklist：对 `SchemaDefRule` 类站点重跑 TS 侧字段枚举（`keyof Omit<...>` 断言或人工枚举）与 MoonBit struct 声明对账；scratch 中以构造/字段访问测试为最小证据 [V] |
| A-3 | INV-T4 双空坍缩规则：`T?` 字段 None 缺省、Some 显式值、JSON 往返 null 由 `VNull` 承载的规则各有测试 | §5 scratch 测试 ④ [V]；正式移植时以 schema JSON 往返向量（`packages/flux-core/src/types/schema*.test.ts`）为 golden |
| A-4 | INV-T5 `Value` 叶子对齐 WI8：变体集与 [../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md) 的 `Value` 枚举一致（`VNull/VBool/VInt/VDec/VStr/VList/VMap`），per-site 例外仅三类（内部不变量/类型已知站点/`as_*` 逃逸口） | §5 scratch `Value` 声明比对（scratch 未含 `VDec` 因样例无定点运算需求，正式移植按 WI8 全集落地）；正式移植时枚举声明逐变体对账 |
| A-5 | 映射规则表逐行有 scratch 可编译对应：§4 表中每一行能在 `examples/prototypes/porting_verify/ts_types/ts_types.mbt` 找到对应构造或测试 | §5 样例 ①–⑦ 覆盖全部行为性行；纯类型行（`ReadOnlyArray`/`pub` 只读）以 guide 记载构造支撑 [S] |
| A-6 | scratch 不污染根工作区 | `cd <worktree-root> && moon check --deny-warn && moon test --target all` exit 0（本次复跑通过）[V] |

### 原型归置裁决（双分支写死）

- **分支一（推荐）**：建议 roadmap M6 增补「类型映射原型 WI」（如 `examples/prototypes/ts_type_mapping/`，deps: WI15/WI8）：把本 WI 的样例集升级为「flux-core types/ 33 文件契约的 MoonBit 全量映射原型」，逐文件产出 enum/struct/trait 映射 + A-2 字段对账测试矩阵，验证映射规则表在真实契约密度（schema.ts 45 处 union、actions.ts 50 处）下的规模化成本，并为 WI13 ABI 提供定型输入。
- **分支二（若不增补）**：类型映射验证推迟至 **WI16/WI17 测试基线合流**——WI16 表达式编译器移植必须先落 schema/AST 契约类型，其交付即本规则表的前 N 行实战；WI17 迁移 Vitest 向量进 `moon test` golden 时，把 A-2/A-3 的对账清单并入其验收标准（`05-test-migration.md` §6），本 WI 的 §5 scratch 保持为最小可运行验证。此分支下全量契约覆盖由 WI16/WI17 分段兜底，不留 as-needed 残留。

## 7. 风险与未决点

- **R-1 条件类型裁剪的完备性回退**：`NamedSchemaKeys`/`SlotKey`（`schema.ts` 第 424 行–437）的编译期键代数降为「显式键表 + 完整性测试」，TS 侧给 schema 接口新增键时 MoonBit 键表不会自动跟进，靠 A-2 对账测试兜底——从编译错误降级为测试失败。影响：契约漂移的暴露时机后移。观察：分支一原型（或 WI16）落地时统计新增键漏登记的实际发生率。
- **R-2 `Other(String)` 开放性泄漏**：开放 union 的未知成员进 `Other` 后不再参与穷尽检查，业务代码若对 `Other` 一律忽略，会静默吞掉「本应处理的新成员」。影响：行为静默分叉。观察：移植期 grep `Other` 分支的处理策略，要求每处显式注释「忽略/透传/报错」三选一。
- **R-3 `exactOptionalPropertyTypes` 若启用**：flux 目前未开启该 flag（`tsconfig.base.json` 第 10 行 仅 `strict: true` [V]）；若未来开启，TS 侧「显式 undefined」歧义消失，本方案 B-1 规则不变但 INV-T4 的登记理由需复核。影响：文档措辞，非机制。观察：升级 `tsconfig.base.json` 时检查本节。
- **R-4 `Value` 与具体类型的 `Eq` 双轨**：`Value` derive `Eq` 是结构化比较（`VInt(1)` ≠ `VStr("1")`）；TS 侧 `==` 有隐式转换语义。影响：TS→MoonBit 逐点翻译时比较站点需人工判定「类型感知 vs 结构化」双轨（对齐 WI8 `value_eq` 先例）。观察：WI16 差分测试以比较站点清单对账。
- **R-5 上游 derive/Option 生态变化**：`#derive(Eq, Debug)` 与 `Option::unwrap_or` 语义依赖当前 core（实测可用 [V]）；上游变更（如 derive 比较语义调整）会连锁影响映射规则表。影响：规则表复验。观察：guide/依赖升级后重跑 `moon test --target all` 与 scratch。

## 8. 证据

语料根：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证；未引用任何 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/` 副本）。

1. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/schema.ts` —— **第 40 行** `export type ValidationTrigger = 'change' | 'blur' | 'submit'`（字面量 union 锚点）、第 64 行 `SlotKind` 七成员、第 71 行 `SchemaDefRuleKind = Exclude<SlotKind,'meta'> | 'literal' | 'action'`、第 97 行 `SchemaInput = BaseSchema | BaseSchema[]`、第 171 行 `SlotRuleKind`、第 281 行 `SchemaDefRule = Omit<SlotRule, 'kind'> & { kind: SchemaDefRuleKind }`（工具类型锚点）、第 424–437 行 `NamedSchemaKeys`/`SlotKey`（映射/条件类型锚点）[V]
2. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/actions.ts` —— 50 处 ` | ` union（`grep -c " | "` 实测），action 契约 union 密度最高样点 [V]
3. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/renderer-definition-types.ts` —— 第 132 行 `RendererDefinition<S extends BaseSchema = BaseSchema>`（泛型约束锚点）[V]
4. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/renderer-core.ts` —— 第 186–201 行 `RendererComponentProps`（structural 契约锚点）[V]
5. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/value-adapter.ts` —— 第 36–44 行 `ValueAdapter<TExternal = unknown, TInternal = unknown, ...>`、第 172/183/194/222 行 `identityAdapter`/`stringAdapter`/`booleanStringAdapter`/`booleanMappingAdapter`（N1 adapter 语义锚点）[V]
6. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/tsconfig.base.json` —— 第 10 行 `"strict": true`，无 `exactOptionalPropertyTypes` [V]
7. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/schema-diagnostics/manifest.ts` —— 第 37/44 行 `CapabilityBinding<Methods extends string, ...>`/`AssertTrue<T extends true>`（约束 + 类型级断言样点）[V]
8. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-core/src/types/event-field-type.test.ts` —— 第 36–37 行 `expectTypeOf<... extends keyof CoreExports ? true : false>()`（条件类型在测试中的用法）[V]
9. 本仓库 scratch：`examples/prototypes/porting_verify/ts_types/`（2026-12-26 已迁移入库）（`ts_types.mbt` 七类样例 + 7 条内联测试；`moon check --deny-warn` exit 0；`moon test --target all` 四后端各 7/7 通过）
10. 本仓库 guide：[../../02-language/types-and-patterns.md](../../02-language/types-and-patterns.md)、[../../02-language/generics-traits-visibility.md](../../02-language/generics-traits-visibility.md)（enum/struct/trait/泛型约束/穷尽 match 构造依据）；姊妹文档：[02-state-model.md](02-state-model.md)（INV-S7 + `Value` 占位）、[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Value` 全集）；盘点：[00-inventory.md](00-inventory.md)（D3 + N1）
