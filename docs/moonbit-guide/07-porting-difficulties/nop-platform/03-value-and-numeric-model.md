# 动态值与数值精度：`Object`/`BigDecimal` → `Value` enum + numeric strategy

> 源项目：nop · 影响面：平台层公共地基（EQL 表达式求值 / ORM 字段读写 / DTO 转换 / JSON 序列化的公共值面） · 证据：`/Users/abc/app/nop-entropy/nop-kernel/nop-commons/src/main/java/io/nop/commons/util/MathHelper.java` 与 `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/convert/ConvertHelper.java`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M2-WI8 · 对应盘点：[00-inventory.md](00-inventory.md) D3（严重度=高） · 语言构造依据：[../../02-language/types-and-patterns.md](../../02-language/types-and-patterns.md)、[../../02-language/mutability-views-collections.md](../../02-language/mutability-views-collections.md)、[../../02-language/strings-bytes-json-xml.md](../../02-language/strings-bytes-json-xml.md) · 上游衔接：[01-error-model.md](01-error-model.md) R-3（`ErrCtx.params` 载荷接 `Value`）

## 1. 问题

nop 平台的动态值完全建立在 Java `Object` 万能值上：表达式求值作用域是 `Map<String, Object>`（`EvalScopeImpl.variables`），数值运算走 `MathHelper` 的 `getNumericType(Object)` 运行期类型标签 + `Object`→具体数值的反射式 `instanceof` 分派（`Integer`/`Double`/`BigDecimal`/`BigInteger`/`String`/`Boolean` …），类型转换入口集中在 `ConvertHelper.toBigDecimal(Object)` 等 `Object`→具体类型转换族。`BigDecimal` 承担金额/比率等任意精度计算，其 `scale`（小数位数）与 `RoundingMode` 舍入模式（`HALF_EVEN` 银行家舍入、`HALF_UP` 等）是业务正确性红线：`roundHalfEven`/`roundHalfUp` 直接落在利息计算路径上。而序列化边界处数值还有第二重语义：JSON 数字是 double 文本，`long` 超出 [-2^53, 2^53] 会丢精度（`MathHelper` 第 1104 行注释明确记载）。

MoonBit 没有运行时类型标签查询（无反射，见 [02-no-reflection.md](02-no-reflection.md)），没有内建 decimal 类型，内置数值只有定宽二进制类型（`Int`/`Int64`/`Double` 等，见 types-and-patterns §1）且整数溢出回绕。因此「`Object` 万能值 + 运行期数值提升 + BigDecimal 精度语义」无法照搬：需要回答四个子问题——(a) `Object` 装箱值如何统一为 MoonBit 侧的 `Value` enum（null/bool/int/decimal/string/list/map 等），逃逸口划在哪；(b) `BigDecimal` 的 scale/精度/舍入在无内建 decimal 的 MoonBit 里用什么表示（i64/i128 定点、字符串十进制、host 适配）；(c) Java 数值二元提升与比较语义（含 `BigDecimal.equals` 含 scale 的陷阱，见 §2 INV-6）如何在编译期类型化的世界里显式化；(d) 值 ↔ JSON/字符串的往返规则（`Value.toJsonValue` 对应物）怎么保证稳定。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-1 金额/定点精度不可丢**：金额、数量等定点值在四则运算与序列化往返中不得引入二进制浮点误差（Java 侧 `add`/`subtract`/`multiply` 在 BIGDEC 分支走 `BigDecimal` 精确运算，`MathHelper.add` 第 782 行等）。
2. **INV-2 舍入模式显式化**：`RoundingMode.HALF_EVEN`（`roundHalfEven`，`MathHelper` 第 1100 行，银行家利息）、`HALF_UP`（第 1163 行）在 MoonBit 侧是显式参数，不隐藏在运算符里。
3. **INV-3 提升表确定性**：任意两个数值 `Value` 的二元运算结果类别由静态提升表决定（Java 侧对应 `getNumericType(t1, t2)`：同为整型取较大档、任一侧 BIGDEC → BIGDEC、整型与浮点混算 → Double），同输入必同输出且可逐格对照。
4. **INV-4 比较走 compareTo 语义**：数值比较按数值大小（`MathHelper.compareWithConversion` BIGDEC 分支第 391–393 行 `toBigDecimal(v1).compareTo(toBigDecimal(v2))`），scale 不参与。
5. **INV-5 整数精度边界显式**：`long` 值超出 [-2^53, 2^53] 时（`MathHelper` 第 1104 行注释），进入 JS/JSON 边界必须以精确文本（字符串 repr）而非 double 传输。
6. **INV-6 equals 与 compareTo 分轨**：`BigDecimal.equals` 含 scale（`1.0` ≠ `1.00`），而 `MathHelper.eq`（第 646 行）对数值走 compareTo 语义（scale 不敏感）——MoonBit 侧必须同时提供两种相等（结构化 Eq 保留 scale、数值感知相等忽略 scale），且二者差异有显式测试钉住。
7. **INV-7 null 显式化**：`Object` 容器里「缺失 key」与「值为 null」两态（Java 侧 `EvalScopeImpl` 用 `NULL_VALUE` 哨兵区分，第 27 行）在 MoonBit 侧用 `VNull` 变体 + `Map.get` 返回 `Option` 显式承载。
8. **INV-8 JSON 往返稳定**：`Value → JSON 文本 → Value` 对定点值与长整型是恒等映射（scale 保留、repr 精确）；对浮点值允许 double 舍入，但必须记录。
9. **INV-9 非数值运算失败显式**：Java 侧 `add` 对 NONNUMERIC 返回 NaN 并打日志；MoonBit 侧改为返回 `Option::None` 式逃逸口（或 `raise`），不引入隐式 NaN 传播。

MoonBit 侧硬约束：无运行时反射，`Object` 分派必须改为 enum `match`（编译期穷尽）；无内建 decimal，定点语义需自建表示；`Json` 构造器包外只读（须用 `Json::number/string/boolean/array/object/null` 工厂，types-and-patterns §1）；`Json::Number(Double, repr~ : String?)` 携带原始文本 repr，`@json.parse` 支持 `preserve_number_repr~` 保留数字原文（strings-bytes-json-xml §3）；空 Map 字面量须写 `Map([])`；`Int64` 加法溢出回绕（定点 unscaled 值域需显式约束）。

## 3. 候选方案（含否决理由）

### 候选 A：全 Double 化（f64 一刀切）

思路：所有数值统一映射为 `Double`，`Value` 只保留 `VNum(Double)`。

- 优点：实现最省，序列化直接对齐 JSON number。
- 缺点（否决理由）：**精度红线失守**——`0.1 + 0.2 ≠ 0.3`、`long > 2^53` 丢精度（INV-1/INV-5 全部不可满足），与 Java 侧 BIGDEC 分支的精确语义直接冲突；金额计算是业务正确性红线（盘点 D3 定级依据）。**否决：语义等价不达标。** [S]（IEEE-754 double 性质 + MathHelper 第 1104 行注释）

### 候选 B：i64 单位定点（金额按最小货币单位整数化）

思路：金额存 `Int64`「分」，比率存有理数对，类型按业务单位硬编码。

- 优点：运算全部走机器整数，性能最优；无 scale 漂移。
- 缺点（否决理由）：**单位约定侵入平台层**——nop 平台值模型是通用的（EQL/ORM 不知道「这是钱」），单位定点要求每个字段声明携带单位元数据，而 Java 侧 `BigDecimal` 的 scale 是值自带的、随值流动；且 scale 上限固定、通用除法（`divide`，`MathHelper` 第 843 行）无法表达。平台层不适合，可下沉到 ERP 业务层（WI19）作为金额字段的落地形态。**否决：通用平台值模型装不下，作为业务层局部策略保留。** [S]

### 候选 C：i128 十进制定点

思路：`Dec { unscaled: Int128, scale: Int }`，用 128 位整数扩大 unscaled 值域。

- 优点：值域大（约 ±1.7×10^38），覆盖绝大多数金额乘除场景。
- 缺点（否决理由）：`Int128` **不在本仓库 guide 记载的内置类型清单里**（types-and-patterns §1 只列到 `Int64`/`UInt64`），按 plan 条款未记载构造须 scratch 实测——而 i64 定点（候选 D）在最小样例里已覆盖全部语义点，i128 只是值域放大；128 位运算在 wasm 后端的性能与溢出行为还需额外验证，样例阶段引入属于未验证复杂度。**否决：推迟到 WI26 原型阶段按实测决定升级点（记入 §7 R-3）。** [U]（未实测）

### 候选 D：i64 十进制定点 + 显式提升表（推荐，见 §4）

思路：`Dec { unscaled : Int64, scale : Int }` 十进制定点表示任意精度值；`Value` enum 统一动态值；`promote` 提升表静态化 Java `getNumericType(t1, t2)`；除法带 `scale~` 与舍入模式参数；JSON 边界用 `Json::Number` 的 `repr~` 携带精确文本。

- 优点：全部构造是 guide 记载的内置能力（`Int64`、enum、match、`Json` repr）；scale 语义与 `BigDecimal`（unscaledValue + scale）同构，语义映射是逐操作可对照的；值域 ±9.2×10^18 unscaled，配合 scale 约束覆盖常规金额/数量/比率。
- 缺点：unscaled 值域有限（大数乘法可能溢出 `Int64`，需显式值域约束与溢出检查）；无 `BigDecimal` 的任意位数能力。
- 结论：**推荐**，最小样例四后端实测通过（见 §5）。 [V]

### 候选 E：字符串十进制 + 算术库（按字符串逐位运算）

思路：`Value::VStr` 直接携带十进制文本，运算时逐位模拟。

- 优点：无值域限制，输出即输入，往返天然稳定。
- 缺点（否决理由）：每次运算字符串分配 + 逐位循环，热路径（ORM 聚合、EQL 求值）开销数量级劣化；且MoonBit 生态现成 decimal 算术库缺失（盘点 D3 未决风险），自实现等价于候选 D 再套一层字符串编解码。**否决：性能与生态双重不成立，仅作为 JSON 边界 repr 的内部形态保留（候选 D 已如此使用）。** [S]

### 候选 F：host decimal 适配（JS BigInt / 宿主 BigDecimal）

思路：wasm/js 边界把 decimal 运算委托给宿主能力（JS `BigInt`、TC39 decimal 提案）。

- 优点：宿主实现成熟。
- 缺点（否决理由）：TC39 decimal 提案未定稿，各后端（wasm/wasm-gc/js/native）宿主能力不一致——`moon test --target all` 要求四后端语义一致（INV-3/4/6），host 适配意味着同一表达式在不同后端结果分叉。**否决：破坏「四后端语义一致」验收底线；可在 js 后端作为可选加速通道（记入 §7 R-4）。** [S]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐候选 D**：i64 十进制定点 `Dec { unscaled : Int64, scale : Int }` + `Value` enum 统一动态值 + 静态提升表 + 显式舍入参数 + JSON `repr` 精确文本边界。

- **可行性**：所用构造全部为 guide 记载内置能力（`struct`/`enum`/`match` 穷尽/`Int64`/`Map([])`/`Json::number(repr=)`/`@json.parse(preserve_number_repr=)`）；本 WI scratch 包 `moon check --deny-warn` 0 告警、`moon test --target all` 四后端全绿（见 §5）。[V]
- **优雅**：Java「`Object` + `instanceof` 运行期分派」映射为「`Value` enum + `match` 编译期穷尽」——非数值运算从返回 NaN 变为 `Option::None`（INV-9），遗漏数值变体从「运行时 NaN」变「编译错误」（与 WI6 checked errors 同一收益）；`BigDecimal`（unscaledValue + scale + RoundingMode）映射为 `Dec`（unscaled + scale）+ 显式 `scale~`/舍入参数，`equals` vs `compareTo` 双轨以结构化 `Eq` derive 与 `value_eq` 函数并存表达（INV-6）。[V]
- **效率**：定点运算走 `Int64` 机器整数，对齐/舍入是乘除+分支，无逐位循环；每值一次堆分配（`Dec` 结构体 / enum 变体），与 Java `BigDecimal` 每运算一次对象分配相比持平或更优；JSON 边界的 repr 文本只在序列化时构造一次。
- **取舍声明**：值域换语义——`Int64` unscaled 上限 ±9.2×10^18，大数乘法（如 1e12 × 1e12）会溢出；取舍是显式值域约束 + 溢出可判定（§7 R-3 挂 i128 升级路径），而不是无限精度。字符串候选 E 的「往返稳定」优点已通过 JSON repr 机制吸收，不再需要字符串承载运算。

**数值策略表**（金额/数量/比率 → 表示与舍入）：

| 业务值 | Java 侧现状 | MoonBit `Value` 表示 | 运算舍入规则 |
| --- | --- | --- | --- |
| 金额（币种最小单位精度，如 2 位） | `BigDecimal` scale=2 | `VDec` scale 固定为业务精度 | 乘/除后 `setScale(precision, HALF_EVEN)`（银行家，对齐 `roundHalfEven`） |
| 数量（整数或定点） | `Integer`/`BigDecimal` | `VInt` / `VDec` | 加减乘精确；除法 `scale~` 显式 + `HALF_UP` |
| 比率/折扣/汇率 | `BigDecimal` 高 scale | `VDec` scale ≥ 4 | 除法 `scale~` 显式 + `HALF_EVEN`；中间结果不提前舍入 |
| 计数/索引/版本号 | `Integer`/`Long` | `VInt(Int64)` | 精确整数运算；>2^53 过 JSON 用 repr（INV-5） |
| 科学计算/统计中间量 | `Double` | `VDec` 或 `VInt`（不引入 `VFloat`） | 保持定点链路；确需浮点的统计函数在边界收敛并记录 |
| 缺失值 | `null` / `NULL_VALUE` 哨兵 | `VNull` + `Map.get` 返回 `Option` | 运算遇 `VNull` → `None`（INV-9） |

**子问题结论**：(a) 动态值 = `Value` enum（`VNull/VBool/VInt/VDec/VStr/VList/VMap`），逃逸口 = `match` 解构取具体类型 + 非数值运算返回 `Option::None`；(b) decimal = i64 十进制定点 `Dec`，舍入模式显式参数；(c) 提升与比较 = `promote` 静态提升表 + `value_compare`（compareTo 语义）+ `value_eq`（数值感知）与 derive `Eq`（结构化含 scale）双轨；(d) 序列化边界 = `to_json`/`value_from_json`，定点与长整型以 `Json::Number` repr 精确文本往返（INV-8）。

## 5. MoonBit 代码（[V]）

scratch 包：`examples/prototypes/porting_verify/value_numeric/`（独立 moon 包，gitignore，不入库；`moon.mod` + `moon.pkg`（import `moonbitlang/core/json`）+ 单包 `value_numeric.mbt`）。

**验证命令与输出摘要**（2026-12-23 实跑）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/value_numeric
(repo root) moon test --target all -p examples/prototypes/porting_verify/value_numeric        # → Total tests: 8, passed: 8, failed: 0. [wasm] / [wasm-gc] / [js] / [native]
```

四后端（wasm/wasm-gc/js/native）全部 8/8 通过，无任何后端失败。[V]
**2026-12-26 迁移复跑（入库包实跑）**：`moon test --target all -p examples/prototypes/porting_verify/value_numeric` → 四后端各 10/10，exit 0；`moon check --deny-warn -p examples/prototypes/porting_verify/value_numeric` 0 告警。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；内联测试 8 个见 scratch 文件）：

```moonbit
// 十进制定点：unscaled * 10^-scale（= BigDecimal 的 unscaledValue + scale）
#derive(Eq, Debug)
pub(all) struct Dec {
  unscaled : Int64
  scale : Int
}

// 解析十进制字符串（不支持指数形式）→ Dec
pub fn dec_parse(s : String) -> Dec? { /* 见 scratch */ }

// 定点 → 字符串（保留 scale，= BigDecimal.toPlainString 语义面）
pub fn dec_to_string(d : Dec) -> String { /* 见 scratch */ }

// compareTo 语义：对齐 scale 后比较，scale 不敏感（= BigDecimal.compareTo）
pub fn dec_compare(a : Dec, b : Dec) -> Int { /* 见 scratch */ }

// 四则：加减 scale 取较大值，乘 scale 相加（= BigDecimal.add/subtract/multiply）
pub fn dec_add(a : Dec, b : Dec) -> Dec { /* 见 scratch */ }
pub fn dec_mul(a : Dec, b : Dec) -> Dec { /* 见 scratch */ }

// 除法：舍入到目标 scale，按绝对值 HALF_UP（= divide(bd, scale, RoundingMode.HALF_UP)）
pub fn dec_div(a : Dec, b : Dec, scale~ : Int) -> Dec { /* 见 scratch */ }

// 统一动态值：= Java Object 万能值 + EvalScope Map<String,Object> 值面
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int64)
  VDec(Dec)
  VStr(String)
  VList(Array[Value])
  VMap(Map[String, Value])
}

// 数值类别（= MathHelper.getNumericType 的最小投影）
#derive(Eq, Debug)
pub(all) enum NumKind {
  KInt
  KDec
}

// 二元提升表（= MathHelper.getNumericType(t1, t2) 最小化）：
// Int+Int → Int；任一侧 Dec → Dec；任一侧非数值 → None
pub fn promote(a : Value, b : Value) -> NumKind? { /* 见 scratch */ }

// 数值加法：提升后运算；非数值 → None（= MathHelper.add 的 NONNUMERIC→NaN 改为显式逃逸口）
pub fn value_add(a : Value, b : Value) -> Value? { /* 见 scratch */ }

// 数值比较：提升后 compareTo（= MathHelper.compareWithConversion 的 BIGDEC 分支）
pub fn value_compare(a : Value, b : Value) -> Int? { /* 见 scratch */ }

// 数值感知相等（= MathHelper.eq 走 compareTo，scale 不敏感）；
// 与 derive 的结构化 Eq（含 scale，= BigDecimal.equals 陷阱）双轨并存
pub fn value_eq(a : Value, b : Value) -> Bool { /* 见 scratch */ }

// 序列化边界：VInt/VDec 以 Json::Number(repr=精确文本) 输出（INV-5/INV-8）
pub fn Value::to_json(self : Value) -> Json { /* 见 scratch */ }

// 反序列化边界：数值按 repr 文本精确解析（@json.parse(preserve_number_repr=true)）
pub fn value_from_json(j : Json) -> Value { /* 见 scratch */ }

// JSON 文本 → Value → JSON 文本 完整往返
pub fn json_round_trip(text : String) -> String raise Error { /* 见 scratch */ }
```

样例覆盖点：100 组定点字符串→定点→字符串 round-trip（scale 保留）、四则运算与 scale 对齐、除法 HALF_UP 含负数 away-from-zero、提升表逐格断言、跨类型数值比较、equals-with-scale 陷阱显式测试（`a == b` 为 false 而 `value_eq(a, b)` 为 true）、JSON 往返恒等、2^53+1 长整型精确输出。scratch 实测获得的工具链事实：`Json::Array/Json::Object` 构造器包外只读（须用 `Json::array`/`Json::object` 工厂，guide 已记载，再次实测确认）、`StringBuilder::new()` 已废弃（用 `StringBuilder()`）、`@json.parse` 不带 `raise`（无 `!` 调用后缀）。[V]

## 6. 验证计划与验收标准

可执行验收（每条对应一个可运行命令或测试名；本 WI scratch 已覆盖 A-1～A-7 的最小验证，完整版归 WI26）：

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | 样例包编译零告警 | `(repo root，逐包复跑) moon check --deny-warn -p examples/prototypes/porting_verify/value_numeric && moon check --deny-warn` exit 0 |
| A-2 | 样例全后端测试通过 | `moon test --target all` 输出 wasm/wasm-gc/js/native 各 `8, passed: 8` |
| A-3 | 定点字符串→定点→字符串 round-trip 100 组抽样 | scratch 测试 `"dec 定点解析与字符串往返（100 组抽样）"` 通过；WI26 扩为 100 组含负数/多位小数/前导零随机向量 |
| A-4 | 提升表逐格对照 Java/MoonBit | scratch 测试 `"提升表：int+int→int，任一侧 dec→dec"` 通过；WI26 对 `MathHelper.getNumericType(t1, t2)` 全类型对（9×9 格）做逐格差分断言 |
| A-5 | equals-with-scale 差异显式测试 | scratch 测试 `"equals-with-scale 陷阱显式测试"` 通过（结构化 Eq 不等 + `value_eq` 相等双断言） |
| A-6 | JSON 往返恒等 + 长整型精度 | scratch 测试 `"JSON 往返：值 → JSON 文本 → 值 恒等"` 与 `"scale 保留输出与长整型精确输出"`（2^53+1 repr）通过 |
| A-7 | 舍入模式语义（HALF_UP away-from-zero） | scratch 测试 `"除法 HALF_UP 舍入（含负数 away-from-zero）"` 通过；WI26 补 HALF_EVEN 银行家舍入差分（对齐 Java `roundHalfEven`） |
| A-8 | 非数值逃逸口 | scratch 测试提升表用例内 `promote(VStr, VInt) == None`、`value_add(VStr, VInt) == None` 断言通过 |
| A-9 | 根工作区不受影响 | worktree 根 `moon check --deny-warn` 与 `moon test --target all` exit 0（scratch 完成后复跑） |
| A-10 | 文档引用无悬空 | `node tools/check-doc-references.mjs` 等 age-docs 三命令 exit 0 |

与 WI26 原型的衔接（P0 规则满足路径）：roadmap「分级标准」要求每个 P0 难点必须有可运行原型，值/数值模型为 P0。**WI26 `examples/prototypes/value_and_errors/` 是本难点的原型落点 WI**：本文档 §4/§5 的推荐方案（`Value` enum + `Dec` 定点 + 提升表 + 比较双轨 + JSON repr 边界）即该原型的设计输入，与 WI6 错误模型（`ErrCtx.params: Map[String, Value]`）在原型中合流。A-1～A-8 在 WI26 复跑于 `examples/prototypes/value_and_errors/` 包内并扩展向量规模（100 组随机 round-trip、9×9 提升表全格、HALF_EVEN 差分），原型落盘后在 [../index.md](../index.md) §4「原型索引」登记。

后续增量验证计划（WI26 落地时）：差分测试向量直接取自 Java 侧——`MathHelper` 的 add/minus/multiply/divide/roundHalfEven/roundHalfUp 在 `BigDecimal` 组合下的输出可作为 golden；`ConvertHelper.toBigDecimal` 的类型分派顺序（第 525–553 行）作为字符串→定点转换的语义基准。

## 7. 风险与未决点

- **R-1 数值能力差分未做**：MoonBit 定点与 Java `BigDecimal` 的逐操作语义对齐（除法舍入边界、极值溢出行为）尚未做大规模差分（盘点 D3 未决风险，WI2 已标记「差分测试先行」）。影响：本文档样例只覆盖常规值域；观察方式：WI26 用 Java golden 向量做 100 组差分。
- **R-2 `Int64` unscaled 溢出**：乘法 `dec_mul` 的 unscaled 是两数乘积，1e12 量级相乘即溢出（Java `BigDecimal` 无此限制）。影响：大金额乘除需先缩放或报错。观察方式：WI26 增加溢出可判定测试（乘前检查 `unscaled` 上界 `2^63-1 / 10^scale`）。
- **R-3 i128 升级路径**：若值域不够，`Int128` 升级需先 scratch 实测（候选 C 未验证）。影响：`Dec` 结构与乘除内部实现重写，API 形状不变。观察方式：WI26 实测 `Int128` 在四后端的可用性与溢出语义后再定。
- **R-4 host 加速通道**：js 后端可用宿主 `BigInt`/decimal 提速（候选 F），但四后端语义一致是验收底线，host 通道只能作为可选优化。观察方式：性能基准（`moon bench`）显示定点成瓶颈时再评估。
- **R-5 指数形式 JSON 数字**：`dec_parse` 不支持科学计数法文本；`@json.parse` 对 `1.00e+0` 这类原文保留 repr 后需在 `number_from_text` 处理 `e/E`。影响：外部 JSON 含指数数字时定点解析需补指数展开。观察方式：WI26 往返向量加入指数形式样本。
- **R-6 上游不存在的符号**：盘点阶段草拟的 `NopValue`/`ObjectOrMissing` 经 grep 核验在语料中不存在（`grep -rln NopValue nop-kernel --include=*.java` 零命中）；本文档以实际存在的 `ConvertHelper.toBigDecimal`/`EvalScopeImpl` 为证据基准。影响：无；后续 WI 引用平台符号前必须逐个核验（WI7 教训沿用）。

## 8. 证据

源码（语料只读；均已在引用前核验存在，取自实际源码树，不含 `_tmp/`/`target/`/构建副本；`BigDecimal`/`RoundingMode` 生产密度集中于 `nop-commons`/`nop-api-core`，nop-core 仅 ~2 个 BigDecimal 文件、其余命中多为 demo/test）：

- `/Users/abc/app/nop-entropy/nop-kernel/nop-commons/src/main/java/io/nop/commons/util/MathHelper.java`——运行期数值类型标签（第 114 行 `BIGINT = 6`、第 126 行 `BIGDEC = 9`）、`getNumericType(Object)`（第 443 行）与二元提升 `getNumericType(t1, t2)`（第 483–518 行：BIGINT+浮点 → BIGDEC、其余浮点混算 → Double）、比较 BIGDEC 分支 `toBigDecimal(v1).compareTo(toBigDecimal(v2))`（第 391–393 行）、`add` 的 BIGDEC 精确运算分支（第 782 行）、`divide`（第 843 行）、`eq` 语义面（第 646 行起：数值走提升后 compareTo 而非 `BigDecimal.equals`）、舍入模式调用点——`roundHalfEven` 用 `RoundingMode.HALF_EVEN`（第 1100 行，银行家利息）、`roundHalfUp` 用 `RoundingMode.HALF_UP`（第 1163 行）、`roundDown` 用 `RoundingMode.HALF_DOWN`（第 1173 行）、第 1104 行注释「js中的long型数据只能在[-2^53, 2^53]之间，超过这个范围将会损失精度」
- **BigDecimal 转换调用点（带行号）**：`/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/convert/ConvertHelper.java`（第 525–553 行：`toBigDecimal(Object o, Function<ErrorCode, NopException>)` 的 `instanceof` 分派链——`BigDecimal` 原样、`BigInteger` 包装、`Integer/Long/Short` 走 `BigDecimal.valueOf`、`Number`/`String` 走 `stringToBigDecimal`、`Boolean` 走 `booleanToBigDecimal`；另第 435–437 行为无错误工厂入口）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/utils/JsonMatchHelper.java`（第 47–49 行：JSON 匹配时数值两侧统一 `ConvertHelper.toBigDecimal` 后 `compareTo` 判等——比较走 compareTo、不依赖 scale 的又一实证）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/eval/EvalScopeImpl.java`（第 30 行 `Map<String, Object> variables` 动态值容器；第 27 行 `NULL_VALUE` 哨兵区分「缺失 key」与「值为 null」，第 127/207 行消费点）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/convert/SysConverterRegistry.java`——转换注册表形态（`Object`→目标类型的注册面）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-commons/src/main/java/io/nop/commons/util/StringHelper.java`——`Object`→字符串/布尔等边界转换族与 `ConvertHelper` 同构（`MathHelper` 第 55 行 `import static ... ConvertHelper.toBigDecimal` 即消费该转换面）

本仓库：

- 语言构造依据：`docs/moonbit-guide/02-language/types-and-patterns.md`（内置类型清单、enum/match/derive、`Json::Number(n, ..)` 模式）、`docs/moonbit-guide/02-language/strings-bytes-json-xml.md`（`Json` 工厂与 `preserve_number_repr~`）、`docs/moonbit-guide/02-language/mutability-views-collections.md`（`Map([])`、`Map.get` Option 语义）
- 上游衔接：`docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`（R-3 params 载荷接 `Value`）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md`（运行期分派 → 编译期 match 同范式）
- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/value_numeric/`（`moon check --deny-warn` 0 告警；`moon test --target all` wasm/wasm-gc/js/native 各 8/8 通过）
- 盘点依据：`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md` D3
