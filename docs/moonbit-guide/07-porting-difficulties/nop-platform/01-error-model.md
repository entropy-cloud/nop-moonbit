# 错误模型：Java 异常/ErrorCode → MoonBit checked errors

> 源项目：nop · 影响面：平台层全模块（nop-api-core 异常族 / nop-core 错误码注册表 / 各业务模块 throw-catch 调用面） · 证据：`/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M2-WI6 · 对应盘点：[00-inventory.md](00-inventory.md) D1（严重度=高） · 语言构造依据：[../../02-language/errors-and-effects.md](../../02-language/errors-and-effects.md)

## 1. 问题

nop 平台的错误处理完全建立在 Java 异常机制上：`NopException extends RuntimeException implements IException, ISourceLocationSetter`，异常对象上携带错误码（`errorCode`）、HTTP 语义状态（`status`）、全局去重序号（`seq`，`AtomicLong` 生成）、事务语义标记（`bizFatal`/`notRollback`）、参数化错误数据（`params: Map<String, Object>`）、源码定位（`loc: SourceLocation` + `xplStack` XPL 调用栈）、子错误明细（`details: Map<String, ErrorBean>`）。错误码本身由 `ErrorCode`（`errorCode`/`description`/`argNames`/`status` 四元组）在 `*Errors` 接口里以 `ErrorCode.define(...)` 静态注册，跨层映射由 `ErrorCodeMapping` 承担。调用面上是典型的 Java 双向形态：领域层 `throw new NopException(ERR_XXX).param(...).loc(...)` 链式构造后隐式向上冒泡，边界层 `catch (NopException e)` 捕获后降级为数据（如失败条目）。

MoonBit 采用 checked errors：错误是值，`Error` 是所有错误类型的父类型，函数在签名里显式声明 `raise`，调用者必须处理或继续声明 `raise`；没有 Java 式的 unchecked exception，也没有隐式栈展开（见 `docs/moonbit-guide/02-language/errors-and-effects.md`）。因此「异常类继承树 + 隐式传播 + 异常携带可变状态」这一整套机制无法照搬：需要回答四个子问题——(a) 受检异常 vs 运行时异常的语义分界在 MoonBit 怎么落；(b) `ErrorCode` 字符串注册表与位置信息（source location）如何携带；(c) `NopException` 的 param/context 数据如何进入 error 载荷；(d) 与 `Result` 式 API 的边界划在哪（何时 raise、何时返回 `Result`）。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-1 错误分类可判定**：调用方能对任意错误值判定其类别（Java 侧等价物是 `e instanceof` + `getErrorCode()` 判等），且判定不依赖字符串解析。
2. **INV-2 错误码可读**：每个错误都能取回标准化的错误码字符串（如 `nop.err.orm.dao.prop-not-to-one-relation`），跨层映射（`ErrorCodeMapping` 的 `mapToParams`/`httpStatus` 能力）在 MoonBit 侧有对应结构。
3. **INV-3 位置信息可追溯**：错误产生位置（`SourceLocation` 的 path/line/col）与 XPL 调用栈语义在 error 载荷中显式保留，且进入错误展示/消息渲染（Java 侧 `getMessage()` 末尾拼 `@_loc=`）。
4. **INV-4 错误数据可携带**：`param(name, value)` 挂载的参数可按名字读回（`getParam`），消息模板按参数插值（`ApiStringHelper.renderTemplate(description, this::getParam)`）的语义保留。
5. **INV-5 事务语义标记保留**：`shouldRollback`（`notRollback=true` 则不回滚）与 `bizFatal`（不可重试）在事务模板（`TransactionTemplateImpl` 检查 `NopException.shouldRollback`）与 ORM 清理路径上语义一致。
6. **INV-6 传播语义显式化**：Java 的隐式冒泡改为 MoonBit 显式 `raise` 传播；遗漏传播点从「运行时 bug」变为「编译错误」（checked errors 的收益），但 API 形状因此全部变化。
7. **INV-7 性能热路径不退化**：高频失败路径不得引入每错误一次的堆分配字符串拼接式消息渲染（Java 侧 `getMessage()` 是惰性拼接；MoonBit 侧消息渲染应推迟到边界/展示层）。
8. **INV-8 边界降级为数据**：API 边界处错误降级为普通数据结构（Java 侧 `DashboardPanelDataItem.failure(id, errorCode, msg)` 形态），`Result` 只出现在边界，不侵入域层签名。

MoonBit 侧硬约束：错误处理构造以 `docs/moonbit-guide/02-language/errors-and-effects.md` 记载的 `raise` / `raise?` / `try!` / `suberror`（及 `catch`/`noraise` 配方）为准；`try!` 是 abort（panic）不是传播，native 后端不支持 panic 测试；`struct` 不可变，异常对象上的可变状态（Java 侧 `setNotRollback`/`addDetail` 事后修改）必须改为构造期确定或显式重建。

## 3. 候选方案（含否决理由）

以下对比只用 `docs/moonbit-guide/02-language/errors-and-effects.md` 记载的构造：`raise` / `raise?` / `try!` / `suberror`（及配套 `catch`/`noraise`）。

### 候选 A：全 Result 化（所有可能失败都返回 `Result[T, E]`）

思路：把 Java 每个可能 `throw` 的方法都改签名为 `-> Result[T, E]`，调用方逐层 `match`。

- 优点：失败显式进入数据流，与 Java「边界降级为失败条目」形态天然对齐。
- 缺点（否决理由）：**侵入性最大**——域层每个函数签名都要改，调用方被迫逐层写 `match`，把 MoonBit 已内建的传播机制（`raise` 自动向上传播，guide G8）重新手工实现一遍；且 MoonBit linter 明确建议可失败 API 优先 `T raise E`、`Result` 只用于「成败必须作为普通数据表达」的场合（本仓库 scratch 实测触发 `result_error_return` 告警，`--deny-warn` 下直接失败）。**否决：与语言内建机制对抗，工作量与可读性双输。** [V]

### 候选 B：全异常化（统一 `raise Error`，错误分类靠运行期字符串匹配）

思路：不定义域错误类型，所有失败统一 `raise`（宽化为 `Error`），错误码放进字符串消息，调用方 `catch { err => ... }` 后解析字符串或只做统一上报。

- 优点：迁移机械成本最低，签名几乎不用设计。
- 缺点（否决理由）：破坏 **INV-1**（分类退化成字符串解析）与 **INV-3**（位置信息无法结构化携带，只能拼进消息）；`catch` 分支失去编译期穷尽性检查的价值；等价于把 Java unchecked exception 的全部缺点（分类靠 `instanceof` 链、catch 范围模糊）原样搬进 MoonBit 且丢掉语言补偿手段。**否决：语义等价不达标（INV-1/INV-3 失守）。** [S]

### 候选 C：混合——域错误 `suberror` + 边界 `Result`（推荐，见 §4）

思路：按域定义 `suberror`（每域一个类型，变体对应错误码），域内 `raise` 传播；仅在 API 边界 `catch` 并降级为 `Result[T, FailureBean]`（失败条目结构体）。位置/参数/事务标记进入统一的 `ErrCtx` 载荷结构体。

- 优点：`raise` 保持域层签名干净（G8 自动传播），`suberror` 使 `catch` 分支可按类型精确匹配且编译器检查穷尽性（INV-1）；`ErrCtx` 结构体承载 code/status/seq/loc/params/bizFatal/notRollback（INV-2/3/4/5）；`Result` 只在边界出现（INV-8）。消息渲染推迟到 `to_failure_bean`，满足 INV-7。
- 缺点：错误码注册表从运行期 `ErrorCode.define` 变成编译期变体定义，跨层映射（`ErrorCodeMapping`）需要额外的映射函数层；`ErrCtx` 每错误一次 `Map` 分配（可与后续 Value 模型 WI8 协同优化）。
- 结论：**推荐**，理由见 §4。 [V]（scratch 实测，见 §5）

### 候选 D：`try!` 边界熔断（出错即 abort）

思路：在进程/请求边界用 `try!` 直接把错误转成 panic/abort。

- 优点：一行代码，零类型设计。
- 缺点（否决理由）：`try!` 的语义是 abort（panic）不是传播（guide G9），失败即失去错误码、参数、事务回滚判定等全部结构化信息（INV-1/2/4/5 全部失守）；且 native 后端不支持 panic 测试（guide §6 实测注记），验收面残缺。**否决：只可作为「不可能失败」断言的兜底，不构成错误模型方案。** [S]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐候选 C**：域错误 `suberror` + 统一 `ErrCtx` 载荷 + 边界 `Result`。

- **可行性**：`suberror`/`raise`/`catch`/`noraise`/`Result` 均为 guide 记载且本仓库既有样例（`examples/errors/`）验证过的构造；本 WI scratch 包 `moon check --deny-warn` + `moon test --target all`（wasm/wasm-gc/js/native 四后端）全绿（见 §5），可行性闭合。[V]
- **优雅**：Java 的「异常继承树」映射为「`suberror` 按域拆分 + 变体对应错误码」，`NopException` 的可变字段束映射为不可变 `ErrCtx` 结构体（`param()` 链式挂参 → 构造期 `params` Map），`shouldRollback`/分类/取参等 `instanceof` 判定集中为对 `ErrCtx` 的 `match` 纯函数；域层调用面与 Java `throw new NopException(ERR_XXX).param(...).loc(...)` 一一对应为一个构造函数 + 一个 `raise`。[V]
- **效率**：域内传播是 `raise` 的编译期机制，无字符串格式化开销（INV-7）；每错误一次 `ErrCtx` + `Map` 分配，仅在失败路径发生，成功路径零开销——与 Java 异常的构造+填充栈回溯相比持平或更优；`getMessage()` 式渲染推迟到边界 `to_failure_bean`，热路径（循环内可恢复失败）不触发。
- **取舍声明**：优雅与效率基本同向；唯一的取舍是「错误码字符串注册表 → 编译期变体」：跨层映射失去 Java 运行期按字符串注册的灵活性（配置文件驱动的 `ErrorCodeMappingsLoader`），MoonBit 侧需改为显式映射函数或代码生成——该缺口记入 §7 R-2。

**子问题结论**：(a) 分界 = Java checked exception 对应具体 `raise DomainError`，RuntimeException 对应宽化 `raise Error`，无对应 unchecked「看不见的异常」；(b) 错误码 = `suberror` 变体 + `ErrCtx.code` 字符串双轨（变体供类型判定、字符串供跨层映射与展示），位置 = `ErrCtx.loc: SourceLoc`；(c) 异常数据 = `ErrCtx.params: Map[String, String]` 构造期一次成型；(d) 边界 = 仅 API/进程边界 `catch` → `Result[T, FailureBean]`，域层一律 `raise`。

## 5. MoonBit 代码（[V]）

验证包（已入库，2026-12-26 迁移）：`examples/prototypes/porting_verify/error_model/`（根 moon.mod 内的包，复跑命令见下）。

**验证命令与输出摘要**（2026-12-23 实跑）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root，逐包复跑) moon check --deny-warn -p examples/prototypes/porting_verify/error_model
moon check --deny-warn        # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test                     # → Total tests: 5, passed: 5, failed: 0.
moon test --target all        # → 5/5 passed on [wasm] [wasm-gc] [js] [native]（四后端全绿）
```

无任何后端失败。[V]
**2026-12-26 迁移复跑（入库包实跑）**：`moon test --target all -p examples/prototypes/porting_verify/error_model` → 四后端各 5/5，exit 0；`moon check --deny-warn -p examples/prototypes/porting_verify/error_model` 0 告警。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；内联测试 5 个见 scratch 文件）：

```moonbit
// 源码定位载荷（对应 Java SourceLocation，INV-3）
#derive(Eq, Debug)
pub struct SourceLoc {
  path : String
  line : Int
  col : Int
}

// 错误上下文载荷：errorCode/status/seq/params/bizFatal/notRollback（INV-2/4/5）
#derive(Eq, Debug)
pub struct ErrCtx {
  code : String
  status : Int
  seq : Int
  loc : SourceLoc
  params : Map[String, String]
  biz_fatal : Bool
  not_rollback : Bool
}

// 按域拆 suberror，变体对应错误码（INV-1）
#derive(Eq, Debug)
pub suberror DaoError {
  PropNotToOneRelation(ctx~ : ErrCtx)   // = OrmErrors.ERR_DAO_PROP_NOT_TO_ONE_RELATION
}
#derive(Eq, Debug)
pub suberror EqlError {
  InvalidIntervalUnit(ctx~ : ErrCtx)    // = OrmEqlErrors.ERR_EQL_INVALID_INTERVAL_UNIT
}

// 统一构造入口：= new NopException(ERR_XXX).loc(...).param(...)
pub fn DaoError::prop_not_to_one_relation(
  loc~ : SourceLoc, seq~ : Int,
  entity_name~ : String, prop_name~ : String,
) -> DaoError {
  DaoError::PropNotToOneRelation(ctx={
    code: "nop.err.orm.dao.prop-not-to-one-relation",
    status: -1, seq, loc,
    params: { "entityName": entity_name, "propName": prop_name },
    biz_fatal: false, not_rollback: false,
  })
}

// 分类可判定（INV-1）：= e instanceof + errorCode 判等
pub fn classify(err : Error) -> ErrorKind {
  match err {
    DaoError::_ => ErrorKind::Dao
    EqlError::_ => ErrorKind::Eql
    _ => ErrorKind::Other
  }
}

// 事务回滚判定（INV-5）：= NopException.shouldRollback(e)
pub fn should_rollback(err : Error) -> Bool {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => !ctx.not_rollback
    EqlError::InvalidIntervalUnit(ctx~) => !ctx.not_rollback
    _ => true
  }
}

// 位置/参数读回（INV-3/4）：= e.getErrorLocation() / e.getParam(name)
pub fn get_loc(err : Error) -> SourceLoc? { /* match 提取 ctx.loc，见 scratch */ }
pub fn get_param(err : Error, name : String) -> String? { /* match 提取，见 scratch */ }

// 域层：raise 传播（= throw new NopException(...) 的调用面）
pub fn check_to_one_prop(
  loc~ : SourceLoc, seq~ : Int,
  entity_name~ : String, prop_name~ : String,
) -> Unit raise DaoError {
  raise DaoError::prop_not_to_one_relation(loc~, seq~, entity_name~, prop_name~)
}

// 边界层失败条目：= DashboardPanelDataItem.failure(id, errorCode, msg)（INV-8）
#derive(Eq, Debug)
pub struct FailureBean {
  code : String
  message : String
  loc : SourceLoc?
}

// 边界层：只在 API 边界 catch → Result（INV-6/7/8）
pub fn resolve_prop_as_result(
  entity_name~ : String, prop_name~ : String,
) -> Result[String, FailureBean] {
  check_to_one_prop(
    loc={ path: "orm/app.orm.xml", line: 12, col: 5 },
    seq=7, entity_name~, prop_name~,
  ) catch {
    err => Err(to_failure_bean(err))   // 消息渲染推迟到此处（INV-7）
  } noraise {
    _ => Ok("resolved")
  }
}
```

样例覆盖点：错误分类判定、位置与参数读回、跨域宽化传播（`raise Error` 签名）后分类仍可判定、`Result` 边界降级（`FailureBean` 携带 code/message/loc）、`notRollback` 回滚语义。scratch 实测中获得的工具链事实：`derive(...)` 旧语法已废弃（须用 `#derive(...)` 且 `Show` 改 `Debug`）、`not(x)` 废弃（用 `!x`）、`Result[T, Error]` 返回触发 `result_error_return` 告警——均已按工具链要求修正。[V]

## 6. 验证计划与验收标准

可执行验收（每条对应一个可运行命令或测试名）：

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | 样例包编译零告警 | `(repo root，逐包复跑) moon check --deny-warn -p examples/prototypes/porting_verify/error_model && moon check --deny-warn` exit 0 |
| A-2 | 样例全后端测试通过（含 INV-1/3/4/5/8 覆盖点） | `moon test --target all` 输出 wasm/wasm-gc/js/native 各 `5, passed: 5` |
| A-3 | 错误分类可单测 | scratch 测试 `"错误分类可判定"` / `"跨域错误宽化传播后分类仍可判定"` 通过 |
| A-4 | 位置信息在 error 中保留并进入边界展示 | scratch 测试 `"位置信息与参数在 error 中保留"` + `"Result 边界转换：错误降级为 FailureBean 数据"`（`FailureBean.loc` 断言）通过 |
| A-5 | 回滚判定语义 | scratch 测试 `"should_rollback 遵循 notRollback 语义"` 通过 |
| A-6 | 根工作区不受影响 | worktree 根 `moon check --deny-warn` 与 `moon test --target all` exit 0（scratch 完成后复跑） |
| A-7 | 文档引用无悬空 | `node tools/check-doc-references.mjs` 等 age-docs 三命令 exit 0 |

与 WI26 原型的衔接（P0 规则满足路径）：roadmap「分级标准」规定每个 P0/P1 难点必须有可运行原型或说明为何无法原型化；error model 为 P0。本 WI 的 scratch 样例（§5，[V]）是该 P0 难点**方案级**可运行验证；完整可运行原型（含错误码注册表生成、`ErrorCodeMapping` 映射层、与 `Value` enum 联动的 params 载荷）归 WI26 交付物 `examples/prototypes/value_and_errors/`——本文档 §4/§5 的推荐方案即该原型的设计输入，`examples/prototypes/value_and_errors/` 落盘后在本目录 §4「原型索引」登记。两段相加构成 P0「必须有可运行原型」规则的满足路径。

后续增量验证计划（WI26 落地时）：Java 侧既有错误用例（如 `MarkdownTestFile` 的 `@unittest` 错误码断言语义，证据见 §8）可作为差分测试向量来源；性能基准对比每错误分配数（`ErrCtx`+Map vs Java 异常构造）。

## 7. 风险与未决点

- **R-1 语言构造版本耦合**：`#derive`/`Debug`/`!x` 等 API 处于快速演进期（本次 scratch 即踩到 `derive(...)`→`#derive(...)`、`Show`→`Debug`、`not()`→`!` 三处废弃告警，`--deny-warn` 下直接失败）。影响：样例需随 moon 工具链升级维护。观察方式：每次升级后在 scratch 复跑 `moon check --deny-warn`。
- **R-2 运行期错误码注册表缺失**：Java 侧 `ErrorCode.define` + `ErrorCodeMappingsLoader` 支持配置文件驱动、按字符串注册/映射/本地化描述（`IErrorMessageManager.getLocalizedDescription`）；MoonBit 编译期变体方案失去按字符串动态注册能力。影响：跨层映射与 i18n 描述需显式映射函数或代码生成（代码生成归 WI7 反射替代同一范式）。观察方式：WI26 原型验证映射层形状。
- **R-3 params 载荷类型**：Java `params: Map<String, Object>` 可携带任意对象（本仓库语料注释明确保留 Map/Collection 原始类型以供 `getParam` 读回）；本文档样例为最小化用 `Map[String, String]`。影响：结构化参数需接 WI8 `Value` enum。观察方式：WI8 方案落定后回改 `ErrCtx.params` 类型。
- **R-4 xplStack 语义**：Java 侧 `addXplStack` 维护受限长度的 XPL 调用栈并支持 JS 风格 `e.stack`；MoonBit 无隐式栈展开，等价物只能是显式在每层解释器帧上追加（XLang 解释器移植时一并处理，归 WI11）。本文档仅以 `ErrCtx.loc` 覆盖单帧定位（INV-3 的最小满足）。
- **R-5 try! 的使用面**：`try!` 是 abort 不是传播，native 后端不支持 panic 测试；生产代码中仅限「不可能失败」断言。观察方式：review 时按 guide G9 把关。

## 8. 证据

源码（语料只读；均已在引用前核验存在，取自实际源码树，不含 `_tmp/`/`target/`/构建副本）：

- `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/NopException.java`——`extends RuntimeException implements IException, ISourceLocationSetter`；字段 `seq/bizFatal/notRollback/status/params/loc/xplStack/details`；`shouldRollback`/`getMessage` 惰性拼接 `@_loc=`
- `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/ErrorCode.java`——`status/errorCode/description/argNames` 四元组，`ErrorCode.define(...)`
- `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/IException.java`——接口面：`getStatus/getErrorCode/getDescription/isWrapException/isBizFatal/getParams/getErrorLocation/getDetails`
- `/Users/abc/app/nop-entropy/nop-persistence/nop-orm/src/main/java/io/nop/orm/OrmErrors.java`（第 410 行：`ErrorCode ERR_DAO_PROP_NOT_TO_ONE_RELATION = define("nop.err.orm.dao.prop-not-to-one-relation", ...)`）——错误码静态注册形态
- **throw 调用点**：`/Users/abc/app/nop-entropy/nop-persistence/nop-orm/src/main/java/io/nop/orm/dao/OrmEntityDao.java`（第 214 行：`throw new NopException(errorCode).param(ARG_ENTITY_NAME, entity.orm_entityName())...`；另第 739/746 行 `.param(ARG_ENTITY_NAME, ...)` 链式构造）
- **throw 带 loc+param 调用点**：`/Users/abc/app/nop-entropy/nop-persistence/nop-orm-eql/src/main/java/io/nop/orm/eql/parse/EqlASTBuildVisitor.java`（第 629 行：`throw new NopException(ERR_EQL_INVALID_INTERVAL_UNIT).loc(loc(ctx)).param(ARG_VALUE, raw)`）
- **catch 边界降级调用点**：`/Users/abc/app/nop-entropy/nop-datav/nop-datav-service/src/main/java/io/nop/datav/service/entity/NopDatavDashboardBizModel.java`（第 610 行：`} catch (NopException e) { return DashboardPanelDataItem.failure(panel.getPanelId(), e.getErrorCode(), safeMsg(e)); }`）
- `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/impl/TransactionTemplateImpl.java`（第 210 行：`if (NopException.shouldRollback(err))`）——事务回滚判定消费点（INV-5）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/exceptions/ErrorCodeMapping.java`——跨层映射字段（`messageKey/bizFatal/includeCause/internal/httpStatus/mapToParams`）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/unittest/MarkdownTestFile.java`（第 110–119 行：unittest 框架按 errorCode 断言异常）——差分测试向量来源

本仓库：

- 语言构造依据：`docs/moonbit-guide/02-language/errors-and-effects.md`
- 既有可运行样例：`examples/errors/errors.mbt`（`suberror` + `raise` + `try!` + `catch/noraise` 配方）
- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/error_model/`（`moon check --deny-warn` 0 告警；`moon test --target all` wasm/wasm-gc/js/native 各 5/5 通过）
- 盘点依据：`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md` D1
