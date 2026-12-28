# 09 — nop 移植工程实践（原型 → 发布 module）

> 本章沉淀把 nop 平台移植到 MoonBit 时的**工程操作模式与陷阱**：如何把 `examples/prototypes/` 的验证原型提升为可发布 module、如何按后端矩阵验证、如何划分离线/live 测试边界、如何统一值谱系。语言与工具链的通用事实归 `02-language/`、`03-engineering/`；绑定级发布/命名规范归 `docs/architecture/nop-moonbit-naming-and-packaging.md`（本章只引用不复制）；原型→module 的提升路线图归 `docs/architecture/nop-moonbit-module-map.md`。
> 证据等级沿用本指南图例：`[V]` 本仓库实测 · `[S]` 官方文档/源码 · `[U]` 未验证。每节标注的 WI/receipt 均指 `docs/roadmaps/nop-first-batch-roadmap.md` 的交付记录（receipt 在对应 `docs/plans/nop-first-batch/` 计划的 Execution/Closure 节）。

## 1. 原型 → module 的固定提升流程 `[V]`

**模式**：每个发布 module 都从四后端验证过的原型（`examples/prototypes/<name>/` 或 `examples/web/<name>/`）按同一套机械步骤提升，全部 10 次提升（WI4–WI9、WI14–WI17）走的是同一流程：

1. **逐字节搬运**：原型源文件按目标包结构复制进 `modules/nop-<component>/src/`（同内容复制，原型保留为证据快照不删；不做顺手改写，改写发生在搬运后的独立步骤）。
2. **import 改写**：原型内相对引用改为完整 module 路径（`entropy-cloud/nop-<dep>`），并在包 `moon.pkg` 声明 import + 别名（如 `@value`、`@eql`）；跨 workspace 未发布成员的依赖走手写 `moon.mod` import（见 §6）。
3. **测试重建口径**：按 module map 的可迁移性口径重建测试——原型 demo/演示代码不进发布面，契约面重写为离线单测；不可离线构造的依赖显式登记 live 面（见 §7）。
4. **workspace 成员**：`moon.work` members 追加 `modules/nop-<component>`，随后 `moon work sync`。
5. **四门禁**：`moon check --deny-warn`、`moon check --deny-warn --target all`、`moon fmt --check`、`moon test --target all`，计数对照基线记录 delta。

**陷阱**：跳过步骤 4 的 `moon work sync` 会让依赖方 pin 与成员实际版本静默不一致（`moon check` 不报错）；步骤 3 若把原型 demo 原样带入，会引入不可测面或演示常量（WI17 把 `DEFAULT_PG_URL` 等演示常量挡在发布面外）。

**Owner 引用**：module 拆分准则与发布元数据 → naming §4.1/§4.4；提升步骤模板 → naming §5.4；首批 module 清单与依赖边 → `docs/architecture/nop-moonbit-module-map.md` §2/§3。

**证据**：WI4–WI9 六 module、WI14–WI17 四 module 提升 receipt（`docs/plans/nop-first-batch/2026-12-26-1940-wi4-*` 至 `2026-12-27-0145-wi17-*`）；WI20 深审「owner-doc 契约保真」面全绿（10 module 逐边吻合）。

## 2. 逐 module 验证必须用包级 `-p` `[V]`

**规则**：对单个 module 做验证时用**包级** `-p entropy-cloud/nop-core/value`（完整包 id），不用 module 前缀形态 `-p entropy-cloud/nop-core`。

**陷阱**：包 id 不含 `src/` 路径段时，module 前缀形态匹配不到任何包 id，`moon test -p` **静默退化为全 workspace 选择**并报假失败——看起来像「这个 module 挂了」，实际是选错了包。WI10 深审实证（F-1），WI19 把该口径钉死为记录。

**判定规则**：`-p` 参数必须逐字等于 `moon.pkg` 所在包的完整 id（读 `moon.mod` 的 `source` 键推导）；写完命令先跑一次确认命中的包数与预期一致，再信它的结果。

**证据**：WI10 F-1（`docs/audits/2026/2026-12-26-2200-wi10-stage1-deep-audit.md`）、WI19 receipt（`docs/plans/nop-first-batch/2026-12-27-0230-wi19-release-readiness-review-plan.md`，包级命令形态在案）。

## 3. 后端矩阵纪律：`supported_targets`、拒选语义与计数口径 `[V]`

**规则**（本节是 `docs/lessons/05-moonbit-toolchain-quirks-verify-before-trust.md` 规则 2 的扩展，那边记「只用包级 supported_targets、写完做负向 probe」，这边补矩阵语义与计数口径）：

- **裁剪只落在包级** `src/moon.pkg` 的 `supported_targets = "native+wasm"`；`moon.mod` 不放该键。任何逐文件 targets 配置写完必须构造负向 probe（用一个不匹配目标实测它真的裁了）——语法可解析 ≠ 门控生效。
- **拒选语义**：声明 `native+wasm` 的 module（`nop-graphql-exec`/`nop-postgres`）在 js/wasm-gc 后端**整体不编译**，全树门禁里该 module 的测试不计入也不报错——这是拒选，不是失败。判定一个后端缺测试时先查 `supported_targets`，再怀疑覆盖。
- **unsupported 计数口径**：`moon test --target all` 的 `unsupported` 计数（如 wasm-gc 443+4）= async 测试在该后端不受支持、按通过口径计入总数。全树基线计数（G-4：wasm 486 / js 449 / wasm-gc 443+4 / native 489+2）必须钉死在验证记录里；被测面静默缩小时门禁仍全绿，只有逐位对照基线才能发现覆盖缺口。
- **delta 分解纪律**：计数变动要能归因到具体增删面（WI22 O-5 的分解法：js−wasm 37 = module 面 21 + examples 面 16，65 包逐包 probe 全可归因），归因不了的 delta 是隐藏覆盖缺口的信号。

**Owner 引用**：后端矩阵声明 → `docs/architecture/nop-moonbit-module-map.md` §2；发布门禁与包级验证口径 → naming §4.5。

**证据**：WI22 O-5（`docs/audits/2026/2026-12-27-0330-wi22-open-audit.md`）、WI19 G-4 基线钉死 receipt、WI40 逐文件门控失效实证（`docs/lessons/05` 判定规则 2）。

## 4. 非 `pub` 的 trait impl 包外不可见 `[V]`

**规则**：供包外消费者使用的 trait impl 必须写 `pub impl`；非 `pub` 的 impl 是包私有实现，包外不能把该类型当该 trait 用，`moon info` 生成的 `.mbti` 也不含它。

**典型触发**：发布一个提供 codec 类型（如 `ToSql`/`FromSql` 实现）的 module 时，单 module 内一切编译测试全绿；等示例/消费者 import 该类型走 trait 方法才报 `no impl is defined`。

**Owner 引用**：该规则与实证已注记于 naming §6 检查清单（「供包外消费者使用的 trait impl 写 `pub impl`」行），本章不复制正文，只给指针与触发场景。

**证据**：WI18 计划外最小修正（`modules/nop-postgres/src/codec.mbt` 7 个 trait impl 加 `pub`，`moon info` 复核零 diff；`docs/plans/nop-first-batch/2026-12-27-0215-wi18-example-import-switch-plan.md` Execution 注记）→ WI19 落 naming §6 注记。

## 5. 只读 suberror 的 API 面：外部不可 raise `[V]`

**规则**：`pub`（非 `pub(all)`）只读形态的 suberror 类型，包外消费者**无法构造并 raise** 它；需要自有错误分支的消费者要在自己包内定义错误类型，而不是试图 raise 依赖方的只读错误。

**设计含义**：module 的错误类型若定为只读 suberror（如 `PgAdapterError` 只读形态），就等于声明「错误由本包 raise、消费者只 catch 不 raise」；示例层需要区分错误分支时保留示例自有错误类型（如 `GqlExecError`）是正确形态，不算重复实现。

**证据**：WI18 闭环审计裁决（GqlExecError retention adjudication：PgAdapterError 为只读 suberror、module 外不可 raise，示例自有错误类型保留合法；`docs/plans/nop-first-batch/2026-12-27-0215-wi18-example-import-switch-plan.md` Closure）、WI17 错误类型统一裁决（`PgAdapterError` 定型过程）。语言面事实见 `02-language/errors-and-effects.md`。

## 6. workspace 未发布成员：手写 import + sync pin 纪律 `[V]`

**规则**：依赖一个**尚未发布到 registry** 的同 workspace 成员时，`moon add` 会报 not found（它查 registry）——必须在依赖方 `moon.mod` **手写** `import { "entropy-cloud/nop-<dep>@<version>" }`，随后 `moon work sync` 把 pin 与成员实际版本对齐。

**陷阱**：成员 bump 版本后，stale 的 `@0.1.0` pin 被 `moon check` **静默容忍**；只有显式 `moon work sync`（或 CI 里 sync + `git diff --exit-code` 断言）能暴露并修正不一致。因此发布流程的守门顺序固定为：sync 先行 → pin 一致断言 → 才允许 check/publish。该纪律已固化进 CI workflow（publish job sync/pin 守门步）。

**Owner 引用**：手写 import 步骤 → naming §5.4 第 5 步；CI sync/pin 守门 → naming §4.5；本章不复制。

**证据**：WI12 G-2 探针实证（`docs/audits/2026/2026-12-26-2230-wi12-stage1-open-audit.md`：/tmp 探针证实静默容忍 stale pin）→ WI19 G-2 钉死口径 → WI21/WI23 workflow 守门落地 receipt。

## 7. 离线/live 测试分拆原则 `[V]`

**规则**：移植 IO 适配层时，先按「能否离线构造依赖对象」把 API 面切成两半，**在计划里就写明归属**，不要让不可测面混进离线单测然后被当作遗漏：

- **离线可测**：纯函数与可手工构造 fixture 的面（如 `ToSql.format`/`FromSql.from_sql` 用手工 `BytesView`、占位符重写、装箱、URL/config 解析）→ 新写离线单测覆盖。
- **live 面**：依赖无法离线构造的对象（如 `@client.Row` 无公开构造器、`GenericClient` 需真 `Pool`）→ 显式登记为 live 面（module README「覆盖边界」+ 真库集成测试归示例，`NOP_PG_LIVE_TESTS` 门控），**不算失败**。

**判定规则**：每写一个测试先问「这个对象的构造器是 pub 的吗」；不是 → 归 live 面，登记，不停在原地硬造。

**证据**：WI17 离线可测性边界清单与 14 个离线单测落地 receipt、WI18 live 测试 12 个（pg_crud 9 + graphql_exec 3）gate-off 口径复核、WI19 可迁移性口径复核（`docs/plans/nop-first-batch/2026-12-27-0145/0215/0230-*`）。

## 8. 值模型单一谱系：机械替换法 `[V]`

**规则**：一个仓库内值模型只允许一条谱系——绑定值用 `nop-core` 的 `Value`（`VNull/VBool/VInt/VDec/VStr/VList/VMap`），SQL 描述用 `nop-eql` 的 `SqlDesc`。原型自带的第二套同名模型（如 `SqlValue`/本地 `SqlDesc`）在提升时按机械替换收敛：

1. 先数引用面（定义之外几处、哪些变体实际使用——WI15 实测 `SqlValue` 定义外仅 5 处、只用 2 变体），确认替换是机械的。
2. 变体一一对应替换（`SVStr(x)` → `VStr(x)`、`SVInt(x)` → `VInt(x)`），import 别名 `@value`/`@eql`。
3. 语义上确属本包内部的概念（如 `Dialect`）保留为本包内部类型，不强行上提。

**Owner 引用**：值谱系结论与目标谱系定义 → `docs/architecture/nop-moonbit-module-map.md` §4（`Value`/`Dec` 仅定义于 nop-core）。

**证据**：WI15 提升 receipt（SqlValue 引用数 21→7、替换与 alias 裁决在案；`docs/plans/nop-first-batch/2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan.md`）；WI20 深审「值谱系单一」面全绿复核。

## 9. 决策清单

- 提升 module 前核对 §1 五步流程，`moon work sync` 不跳过。
- `-p` 逐字等于完整包 id；命令写完先确认命中包数。
- 后端裁剪只写包级 `supported_targets`，写完跑负向 probe；计数 delta 必须可归因并对照基线。
- 发布面 trait impl 一律 `pub impl`。
- module 错误类型定只读 suberror 前，先确认消费者的 catch/分支需求在示例层自有类型承载。
- 依赖未发布成员 → 手写 `moon.mod` import；发布链路 sync 先行 + pin 断言。
- 每个测试先判离线/live，live 面登记不硬造。
- 发现第二套值模型 → 按 §8 机械替换收敛到 `Value`/`SqlDesc` 单一谱系。

## 10. 跨模块抽取裁决：所有权移转优先于 shim（方案 b）`[V]`

首例跨模块抽取先例（nop-data-service WI1：`Driver`/`DriverEvent`/`MockDriver`/`with_tx` 五面自 nop-eql 迁至新 module nop-dao）钉定的裁决模式：

1. **先排除委托 shim**：shim 需要 nop-dao→nop-eql 反向依赖复用 `SqlDesc`，模块依赖必须无环；trait 无 re-export 机制——结构不可行时方案自行出局。
2. **所有权移转 = 文档化破坏性变更**：nop-eql pub face 移除须同步 module map（§2 裁决登记行）、module README、`moon.mod` description 同一变更内落地。
3. **迁出面适配最小化**：逐字同形优先，仅声明性适配（`pub trait`→`pub(open) trait` 跨包 impl 需要、`SqlDesc` 改 `@eql.SqlDesc`）；随迁测试按事件序列逐字节等价断言，源模块余下测试不变全绿作为等价硬门。
4. **先探后断**：Evidence 文档的时代结论（如「trait 不能作字段/参数」）在 /tmp 独立包 probe 实测后才写进 plan，过时结论当场钉废。

**判定规则**：跨模块归属争议先证 shim 结构不可行，再取所有权移转，并把 pub face 变更当破坏性变更走 owner-doc 同步；不做「为兼容而兼容」的委托层。

## 11. 合同面排序：包内排序承载 canonical 序 `[V]`

平台 `Array::sort`/`sort_by` 是实现行为不是语言合同（wasm 轨存在确定性失效实例，Int32 移位计数静默取模 32 同族）；排序结果一旦进入指纹/canonical 序/哈希输入/字节稳定交换面，平台差异直接变成静默错值。

- **先例面**：nop-stream `src/model/sortutil.mbt`（指纹 canonical 序）、nop-jq `sorted_keys`（键序合同）、nop-orm-model `stable_sort_by_rank`——各携包内插入排序 + 显式比较器。
- 残余平台 `.sort()` 仅限非合同面（错误消息成员序、展示序、测试断言序）。
- 完整判定规则与实证见 `docs/lessons/14-contract-order-faces-no-platform-sort.md`；现象记录 `docs/issues/ISS-0053-moon-array-sort-nondeterminism.md`（最小复现沉淀仍开放）。

## 12. 「声明未消费」依赖：语义镜像与注入闭包是合法形态 `[V]`

`moon.mod` 声明了某依赖而包级零 import，不等于声明错误。nop-engines-formats 22 module 实测 14 处「声明未消费」标记（WI32 逐包 grep 证成），合法形态两类：

1. **语义镜像/预留边**：module 的语义契约由依赖类型承载（如错误域对齐 `nop-core` 错误模型），实现期尚未落到包级 import；README + module map 行显式标注「声明未消费——<理由>」即登记完成（lesson-11 族，措辞以 `moon.mod`×`moon.pkg` 实测为先）。
2. **注入闭包**：上游接口类型作为注入参数的闭面出现在签名中，宿主/调用方接通后 import 才生效。

**判定规则**：对账以包级 import 实测为准；差异用标记行登记而不是删声明或加伪 import。见 lesson-11 与 module map §6 标注口径。

## 13. 跨包投影四模式 `[V]`

nop-engines-formats 各 module 对上游 Java 实态的投影反复使用四种可复用模式：

1. **注入一等闭包**：上游函数式接口（如 IEvalFunction）不翻译成 trait 继承树，投影为构造期注入的一等函数参数；宿主接通真实表达式引擎，内核测试用 stub 闭包离线承载。
2. **语义镜像 struct**：跨包模板/模型面用字段逐一镜像的 struct 承载（含审计字段族），不透明 JSON 原样携带（`*_config` 文本面），不提前解析。
3. **降级表 + 保真注记**：每个 module README 载保真/降级表，逐行登记宿主面/裁切面及理由；断言按 lesson-15 逐分支实证后落笔。
4. **fail-closed 显式错误投影**：上游抛错路径全部投影为显式 suberror 变体（`E*` 构造全 labeled），不静默取默认值；无法判定的分支用显式错误而非宽松接受。

**判定规则**：新 module 对上游实态建模时先查四模式是否有同形先例；同形复用先例形，不另发明承载方式。

## 14. 本仓库实测语言陷阱速查（22 module 汇总）`[V]`

 nop-engines-formats 22 module 开发中实测、`moon check --deny-warn` 驱动的陷阱清单（细节散见 `02-language/` 各篇「AI 常见错误」）：

| 陷阱 | 正确形 |
| --- | --- |
| `try?` 已移除 | `expr catch { }` 后缀形 / `attempt` |
| `not()`、`trim().to_string()`、`StringBuilder::new`、`Map::new`、`Int64::from_int`、`loop {}` 均 deprecated | `!`；`trim().to_owned()`；`StringBuilder::new()`→构造函数形按编译器提示；`Map([])`/`Map::from_array`；`Int` 位宽转换显式写；`while true` + `nobreak` 补循环值型 |
| Int32 移位计数静默取模 32 | 显式守卫循环界；合同面位移加界测试（§11 同族） |
| `guard`/`alias`/`virtual` 是保留字 | 字段/标识符改名（`is_virtual` 形） |
| 跨包 impl 只读 trait 不可行 | `pub(open) trait` 承载跨包 impl；只读 suberror 外部不可 raise（§5） |
| error enum 非 suberror 不可 raise | 错误类型声明为 `suberror` |
| catch 臂不支持类型标注 | 后缀 `catch` 形 + 包内收敛；`Result` 出口触发 `result_error_return` lint → 主面 `T raise E`、测试面 Outcome enum |
| `#derive(...)` 独立占行 | `#derive(Eq, Debug)` 写在自己一行 |
| struct `mut` 字段在 deny-warn 下有 liveness 要求 | 单元素 `Array` cell 承载可变面（先例族）；全字段覆盖时去 `..spread` 直写 |
| Float 是 f32、无位运算/bitcast | 数值合同用 `Double`；浮点指数累加逐步施加 + 饱和钳（nop-datav `num_from_token` 先例，Int32 回绕双修） |
| `1e308` 量级每步运算产生舍入漂移 | 边界值断言避免依赖跨步累加的位级恒等；饱和/分段处理超界指数 |

判定前置：任何陷阱面先用 `moon check --deny-warn` 最小包 probe 实测再写进规范（lesson-05；`docs/architecture/moonbit-dev-guide.md` G 系列为速查权威）。
