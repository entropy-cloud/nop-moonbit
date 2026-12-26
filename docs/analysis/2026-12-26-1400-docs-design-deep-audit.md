# 文档与设计深度审计：内在矛盾、缺口与实验验证（2026-12-26）

> **类型**：只读深度审计（document audit + design-doc audit + open-ended + multi-dimensional + AGE practice gap），每条依赖事实的发现都附可复跑实验。
> **快照**：2026-12-26 13:40 的工作区——HEAD `3967159` 加当时未提交的改动。审计期间有并发会话在改同一工作区
> （13:39 前后新增 `docs/architecture/comment-metadata-extraction.md`、`docs/audits/2026-12-26-comment-metadata-design-review.md`，
> porting-difficulties roadmap 增补 WI39–WI42）；这些后出现的文件不在本快照内，未审。
> **工具链**：`moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d` / `moonrun 0.1.20261207`，Node v25.3.0。
> **实验证据**：[examples/audit_probes](../../examples/audit_probes/README.md)（41 条探针，`examples/audit_probes/run-all.sh` 一键复跑；
> 2026-12-26 实跑结果 41 条全部匹配基线、0 漂移）。
> **方法**：5 个只读分区审查（AGE 方法与工具 / 状态面与记录 / nop 架构 / MoonBit 标准与指南语料 / 产品身份与设计），
> 协调者负责跑实验并复核；下文凡标「实测」者为协调者亲自运行，标「子代理报告」者为分区审查结论、已做锚点核对但未逐条独立复跑。
> **分级**：沿用 `docs/age-guides/audit-execution.md` 的 P0–P3；每条 P0–P2 发现都有且仅有一个 carrier（见 §4 各条末尾与 §6）。

## 0. 结论速览

**Verdict：needs revision**（P0 × 3，P1 × 20，P2 × 26，P3 × 4 组）。carrier 与发现的对应见 §9。

执行层的纪律质量相当高：48 份 ledger 计划的回执配对、payload、record-note 评估成体系；nop-* 六条 roadmap 的 148 个 WI
依赖无环、每个 module 恰由一个 WI 承接；兼容三文档（scope / suite / parity）口径互恰。问题集中在**六条主线**上：

1. **验证基线是假的（P0）**。`project-context.md` 规定的三条门禁当前全红——`moon fmt --check` exit 255、
   `moon test --target all` exit 1、`moon check --target all` 在 wasm-gc/js 上 exit 1——而 `freshness` 仍标 `fresh`，
   dev guide §7 仍写"本仓库 `moon test --target all` exit 0"，验证台账仍记四行 exit 0。实测根因有三层（§4.1 V-01～V-05）：
   两个 web 示例包缺 `supported_targets`（两行即可修复，PA4 已证明）、12 个真连 PostgreSQL 的测试混在常规 `moon test` 里
   （环境不符时无限挂起）、3 个原型包未格式化。
2. **身份层没跟上战略转向（P0）**。`project-vision.md`、`requirements/`、`design/`、`README.mbt.md`、`moon.mod` description
   对 Nop 移植零记载，vision 的 non-goals（"无用户/权限…面"）与 nop-auth/nop-credential 等 roadmap 正面冲突。
3. **架构设计建立在未实测的语言语义上（P1）**。反射元数据规范 §4 规定的"独立生成包里 `impl BeanOps for T`"
   被编译器直接拒绝（`[4061]` 孤儿规则）；命名规范的 `pub using` re-export 语法不存在；R-3 假设"无 YAML 库"但库存在且
   行为与 snakeyaml 有实质差异。每一条都有探针。
4. **AGE 方法层自身不一致、工具承诺大于实现（P1）**。"谁勾 roadmap checkbox"四份指南两个派别；`--roadmap` 被写成结构校验
   实则只计数；`age-drift.mjs` 实跑 exit 2 而 origin 已是 schema 2；`nop-git` 技能与工作流指南对 worktree 的默认规定相反。
5. **状态真值缺乏回执支撑（P0/P1）**。moonbit-guide 的唯一计划永久 `draft` 而工作已全部勾选，第 7 轮审计 dispatch 后
   没有结论行；WI36/WI39 已勾但没有 plan；roadmap 里留着自称过期的"完成总结"节。
6. **证据不可复现（P1）**。20 份移植难点文档的 `[V]` 验证包都在被 gitignore 的 `_tmp/` 里、现已不存在；
   指南里至少两段规范性代码块逐字抄下来编译不过（PC1a、PC2a）。

## 1. 范围与证据

| 分区 | 覆盖 | 主要产物 |
| --- | --- | --- |
| AGE 方法与工具 | `AGENTS.md`、`docs/age-guides/*`（18）、`docs/skills/`、`.agents/skills/`、`tools/*.mjs`、pre-commit、CI、`docs/context/*` | G-* |
| 状态面与记录 | 10 条 roadmap、52 个 plans 文件、logs、audits、lessons、debt-register、registered-exemptions、analysis | S-* |
| nop 架构 | `docs/architecture/nop-*`、反射规范、6 条 nop roadmap、`nop-compat/`、`07-porting-difficulties/nop-platform` | A-* |
| MoonBit 标准与指南 | dev guide、coding-conventions、system-baseline、module-boundaries、moonbit-guide 语料、验证台账、`examples/`、`src/`、`cmd/` | L-* |
| 产品身份与设计 | project-vision、requirements、design、4 条非 nop roadmap、codebase-map | X-* |
| 协调者实测 | 文档规定的全部验证命令、41 条探针（`examples/audit_probes/run-all.sh --with-fix --with-network`） | §2 |

未覆盖：`docs/moonbit-guide/05-nop-platform`、`06-applications`、`01-parsing`/`02-language`/`03-engineering` 仅抽查与交叉引用；
上游 Nop 行为断言（`~/app/nop-entropy` 语料）未核；审计期间新出现的 comment-metadata 系列文件未审。

## 2. 实验验证总表

完整清单与复跑方式见 [examples/audit_probes/README.md](../../examples/audit_probes/README.md)。下表只列"文档说什么 ↔ 实测是什么"。

| 探针 | 文档声明（出处） | 实测（2026-12-26） |
| --- | --- | --- |
| R1 | Lint = `moon fmt --check`（`project-context.md` 验证表；验证台账 "exit 0"） | **exit 255**：`examples/prototypes/{delta_merge,enum_vm,eql_subset}` 需重排，格式化器把 `Int` 改写为 `Int32` |
| R2-* | Typecheck = `moon check --deny-warn`；"全后端检查 `moon check --target all`"（dev guide §2） | 默认（wasm）exit 0；**wasm-gc exit 1（51 错）、js exit 1（20 错）**；native exit 0 |
| R3 | Unit tests = `moon test --target all`；"本仓库 exit 0"（dev guide §7） | **exit 1**：`.mooncakes/moonbitlang/moonback/app.mbt:113` `The type @http.ServerConnection is undefined` |
| PA4 | — | HEAD 原样：四后端 check 两红、test exit 1。给 `examples/web/minimal_http` 与 `examples/web/http_router_wasm_probe` 各加一行 `supported_targets = "native+wasm"` 后：**四后端 check 全部 exit 0**，test exit 2——wasm-gc 130（129 过）、js 132（132 过）、wasm 152、native 157 中**恰好 12 个失败**，全是真库测试 |
| — | `project-context.md`："Database/model source: none"、"E2E / integration tests: none" | `examples/web/pg_crud`（9 个）与 `graphql_exec`（3 个）的 `async test` 直连 `postgres://abc@127.0.0.1:5432/web_frameworks_w7`；指南登记的是 Homebrew PostgreSQL，现 5432 由 Docker 占用 → wasm 与 native 均挂起（45 秒强杀）；指向关闭端口则 9/9 报 `pgpool.AcquireError.AttemptsFailed` |
| PA5a–5e | `--deny-warn` 语义；`moon check` 是否覆盖测试代码 | 普通警告（`unused_value`）即失败；内联 `test`、`*_test.mbt`、`*_wbtest.mbt` 的类型错误都被查出 |
| PA5c / PC3a / PC3b | G26："空 Map 字面量 `{}` 有歧义…写 `Map([])`" | `let m : Map[K, V] = {}` 确实报 `ambiguous_braces`；但 `take({})`（实参位置、期望类型已知）**通过**——规则表述过宽 |
| PA7 | G19："`Int`/`UInt` 是 RC2 别名" | 别名成立，但 `moon fmt` 会把 `Int` 规范化为 `Int32`，未格式化的包令 `fmt --check` 失败 |
| PA8 | G17/G18：wasm-gc 的 `async test`、native 的 `panic` 测试为 unsupported 而 exit 0 | 精确复现：wasm-gc/native 各 1 个 unsupported，exit 0 |
| PB1 | 反射规范 §4："输出 = 每个被描述包一个独立生成包…(a) BeanOps impl：`impl BeanOps for T`" | **`[4061] Cannot implement foreign trait …BeanOps for foreign type …Device`** |
| PB1b | — | 可行形状：生成包内定义本地 newtype `DeviceOps(@owner.Device)` 并 `pub impl`，经 `Array[&BeanOps]` 动态分派——四后端通过 |
| PB2a | 反射规范未写 `BeanOps` 的可见性 | `pub trait` 是只读 sealed：其他包无法实现，`[4145] … because it is readonly`；需 `pub(open) trait` |
| PB2b / PB2c | "trait object：`&Shape`"；05-persistence "trait 不能直接作字段/参数类型" | `pub(open) trait` + 外部包 `pub impl` + `&Trait` 四后端通过；裸 trait 作字段/参数 `[4099] is a trait, not a type` |
| PB3 | 反射规范 §4(c)：`Array[(String, (Value) -> Value raise EvalError)]` | 成立，四后端通过 |
| PB4 / PB4b | INV-R4：".mbti 含字段 `mut` 与否、`pub fn T::name` 签名与 `raise`" | 成立；且 `.mbti` 区分 `pub` 与 `pub(all)`、`pub trait` 与 `pub(open) trait`，私有函数不出现 |
| PB4c–4e | INV-R4 只校验 `access: write` 对 `mut`、`constructor` 即 struct 字面量构造 | 跨包构造并写 `pub(all)` struct 的 `mut` 字段通过；跨包构造只读 `pub` struct **`[4036] Cannot create values of the read-only type`**；写非 `mut` 字段 `[4087]` |
| PB5a / PB5b | "可 derive：Eq、Compare…"；反射规范 S4/R-1 "自定义 derive 宏能力未在 guide 记载" | 内置 derive 成立（但派生 impl 仍需 `extend` 才有点语法）；自定义 trait **`[4077] Don't know how to derive trait BeanOps for type S`** |
| PB6a / PB6b | 反射规范 §5："`moon run cmd/main -- reflect-gen`" | 可行，`--` 可省；**js 后端 `@env.args()` 的用户参数从下标 2 开始**（前两项是 node 与脚本路径），其余后端从 1 开始 |
| PB7a–7d | 命名规范 §0/§3.3："根包可在 `.mbt` 里用 `pub using` 选择性 re-export 子包" | `pub using @sub` / `pub using @sub.{hi}` 均解析错误（"No 'public' visibility for `using`"）；合法的 `using @sub { hi }` 只是包内别名，下游访问报 `[4021] Value hi not found in package` |
| PB8 | 反射规范 R-3："YAML 解析无生态库时规范文件采用 JSON 形态" | `moonbit-community/yaml@0.0.10`（2026-11-18 发布）存在；规范 §3.2 样例四后端无损解析；但**合并键 `<<: *defaults` 不处理**（落成普通键 `"<<"`），`yes`/`on` 按 YAML 1.2 解析为字符串 |
| PC1a / PC1b | `testing.md` §3 示例 `@quickcheck.check((x : Int32, y : Int32) => …)` 与其下三行"属性必须是单参数" | 示例**编译失败** `[4013] … expects 1 argument(s), but is given 2`；同节规定的元组写法四后端通过 |
| PC2a / PC2b | `xlang-porting.md` L1 AST 枚举（`Binary(op : BinaryOp, …)`、`} derive(Debug)`） | **解析失败** `unexpected token ':'`；按 G7 改写（`op~` + `#derive(Debug)`）四后端通过 |
| PC4 | `concurrency` 示例与 `async-and-concurrency.md` 无条件写 `options("allow-experimental-packages": true)`；`minimal_http` 不写 | 不写该选项直接导入 `core/async` 并写 `async test` 照样通过——选项在当前工具链并非必需 |

## 3. 根因分析

**(1) "验证即真实"只约束了计划级回执，没有约束 owner doc 级的基线声明。** 每份计划的 `## Verification` 都如实记了 scoped 结果，
12-24 的 web-frameworks 日志甚至明确写了"wasm-gc ❌ / js ❌（moonback 编译失败）…不依赖 `--target all` 聚合"。
但 `project-context.md` 的验证命令表、`system-baseline.md` 的 "every backend claim is verified with `moon test --target all`"、
dev guide §7 与验证台账的 exit 0 没有任何机制回写。受保护区域"AI 开发指南的规范性规则"的证据面恰恰是这份台账。

**(2) 引入外部依赖改变了模块的后端矩阵，但模块级门禁没有跟着收窄。** 12-24 的三个 feat 提交把 moonback/postgres/rabbita 带进根
`moon.mod`，`pg_crud`/`graphql_exec` 自己声明了 `supported_targets`，`minimal_http` 与 vendored 的 http_router 探针没有——
于是根模块的 `--target all` 必红，顺带让 wasm-gc/js 上的 130/132 个测试**从未执行**。

**(3) 设计文档先于语言事实。** 反射规范把三段式管线写成现在时的定论（"独立成包无访问性损失"），而其全部承重语义——跨包 impl、
只读 trait、`pub` 与 `pub(all)` 的构造边界、自定义 derive——在本仓从未实测；02-no-reflection 的 scratch 验证是单包内的。
命名规范的 `pub using` 同理。本仓 lesson 01（"规范性声明须用编译器验证"）只覆盖了 dev guide 的 G 规则，没有覆盖
`docs/architecture/nop-*` 与 moonbit-guide 的代码块。

**(4) 身份层与执行层是两个 attractor。** 12-24 价值分析把定位改成"Nop 的 MoonBit 参考实现 + 生态种子"，12-25/26 立了 6 条 nop roadmap，
但 vision/requirements/design 仍是 12-21 的"知识工作台"。`docs/index.md` 把"了解项目目标"路由到 vision → app-overview，
冷启动 AI 得到的是错误的产品定义；`ai-autonomy-policy.md` 还把权限面标成"本项目不涉及"。

**(5) AGE 模板是从另一个（引擎驱动、Java、Node）项目裁剪来的，裁剪不彻底。** `parallel-roadmap-execution.md` 里的 pnpm/vite 端口分配、
`nop-git` 里的 Maven 增量构建服务、`check-doc-references.mjs` 里把本仓三个现行文档列入"退役基线跳过"名单、
`age-drift.mjs` 只认 schema 1——都是同源问题：**模板升级（AGE 0.2）与消费仓适配脱节**，且没有任何 owner doc 描述这些工具。

**(6) 记录格式法很严，执行靠自觉。** 计划格式法由 `plan-status.mjs --check` 机械把关，所以 48 份计划很整齐；但 roadmap 结构、
审计回执配对、standalone 计划、audits 存储位置、日志按日分节这些**没有机械门禁**的地方全部出现了偏差。
pre-commit 对无 frontmatter 的计划是"跳过"而非"拒绝"，等于给绕过格式法留了正门。

## 4. 发现清单

格式：**ID · 级别 · 标题** → 锚点 → 证据 → 影响与 why-new → 实验 → carrier。

### 4.1 验证基线（V）

**V-01 · P0 · 三条文档化门禁当前为红，owner 文档与受保护证据仍声明绿**
- 锚点：`docs/context/project-context.md`（验证命令表 + "Documentation freshness: `fresh`"）↔ `docs/architecture/moonbit-dev-guide.md` §7（"本仓库 `moon test --target all` exit 0"）、§11 清单；`docs/references/moonbit-guide-verification.md`（"验证命令与结果"四行 `exit 0` 与四后端计数表）；`docs/architecture/system-baseline.md`（Stable Rules）；`docs/architecture/project-vision.md`、`docs/requirements/mvp.md`、`docs/requirements/product-scope.md`（均以 `moon test --target all` 为全绿口径）。
- 证据：R1 exit 255；R3 exit 1；`moon check --deny-warn --target wasm-gc` exit 1（51 错）、`--target js` exit 1（20 错）。`.github/workflows/check.yml` 同样跑 `moon fmt` + `git diff --exit-code` 与 `moon test --target all`。
- why-new：`docs/logs/2026/12-24-web-frameworks.md` 如实登记了 wasm-gc/js 编译失败并改用 per-target 口径，`docs/moonbit-guide/08-web-frameworks/06-minimal-http.md` §4 也有记录；但 owner 文档从未同步，没有任何 WI/issue 承接。按 Hard Rule 8，这张表"持有占位/失真命令"期间不得报告任何验证成功——而此后每份 nop 计划都会把 `verify` 绑到这条命令上。
- Carrier：ISS-0001。

**V-02 · P1 · 两个 web 示例包缺 `supported_targets`，令 wasm-gc/js 编译失败、130/132 个测试从未执行**
- 锚点：`examples/web/minimal_http/moon.pkg`（import moonback + core/async，无 targets 声明）、`examples/web/http_router_wasm_probe/moon.pkg`（有意放开上游 native-only 限制）↔ `examples/web/pg_crud/moon.pkg`、`graphql_exec/moon.pkg`（已声明 `supported_targets = "native+wasm"`）；dev guide §1 "只支持部分后端时写 `supported_targets = "native"`"。
- 证据：PA4 两步对照（§2）。修复是两行 `moon.pkg` 改动（受保护区域，plan-first）。
- Carrier：ISS-0001。

**V-03 · P1 · 真库测试混在常规 `moon test` 里：无门控、无连接超时、环境依赖未登记**
- 锚点：`examples/web/pg_crud/pg_crud_wbtest.mbt`（9 个 `async test`）、`examples/web/graphql_exec/gql_exec_wbtest.mbt`（3 个真库测试），默认连接串 `DEFAULT_PG_URL` ↔ `project-context.md`（"Database/model source: none"、"E2E / integration tests: none"）；`docs/moonbit-guide/08-web-frameworks/07-pg-crud.md` §2（登记的是 Homebrew postgresql@17、trust 连接、专用库）。
- 证据：本机 5432 现由 Docker 占用，`moon test --target wasm -p …pg_crud` 与 `--target native` 均 45 秒内无输出被强杀；指向关闭端口则 9/9 报 `AcquireError.AttemptsFailed`。
- 影响：即便修好 V-02，`moon test --target all` 仍需一台文档外的 PostgreSQL 才能绿；环境不符时不是失败而是**无限挂起**。`project-context.md` 的 "Infrastructure And Config Prereqs" 只散落在计划文件里。
- Carrier：ISS-0001。

**V-04 · P1 · `moon fmt --check` 红：3 个原型包未格式化**
- 锚点：`examples/prototypes/delta_merge/{delta,contract,model}.mbt`、`enum_vm/{instr,compiler,vectors,contract,expr}.mbt`、`eql_subset/ast.mbt` ↔ dev guide G22 与 §11 清单。
- 证据：R1；diff 为 `Int` → `Int32` 等规范化改写（PA7）。
- why-new：WI27–WI29 的计划把 `moon test --target all` 与 `moon check --deny-warn` 绑进 `verify`，没有绑 `moon fmt --check`；之后的 WI30–WI32 是干净的。
- Carrier：ISS-0001。

**V-05 · P1 · "Typecheck = `moon check --deny-warn`" 只覆盖 `preferred_target`**
- 锚点：`project-context.md` 验证表 "Typecheck / compile check | `moon check --deny-warn`" ↔ dev guide §2 "全后端检查 | `moon check --target all`"（不在验证表里，且当前为红）。
- 证据：R2-*；`moon check --help` 说明只检查选定 target。
- Carrier：ISS-0001。

**V-06 · P2 · CI 定义存在但从未运行，工具链未钉版本**
- 锚点：`.github/workflows/check.yml` ↔ `git remote -v` 为空；`setup-moonbit` 步骤无版本输入 ↔ dev guide / system-baseline / 验证台账六处一致声明 `moon 0.1.20261207`。
- 影响：门禁只靠本地自觉；CI 一旦接上会直接红（V-01）；lesson 03 记录的正是工具链断代问题。
- Carrier：ISS-0024。

**V-07 · P2 · 验证台账的权威关系自相矛盾，测试计数有三套过期值**
- 锚点：`docs/references/moonbit-guide-verification.md`（"其他文档若复制这些数字，必须与本文件一致（不一致时以本文件为准）" 与 "计数以 `docs/input/project-scan.md` 为准"）↔ `docs/moonbit-guide/07-porting-difficulties/index.md`（115/114+1/117/114+2）↔ `docs/moonbit-guide/08-web-frameworks/11-closeout.md`（46 tests）；`docs/moonbit-guide/08-web-frameworks/06-minimal-http.md` §1 "5" 与 §4 "本包 6 测试全过"。
- Carrier：ISS-0025。

### 4.2 产品身份与 owner docs（X）

**X-01 · P0 · 身份层零 Nop，vision 的 non-goals 与 roadmap 家族正面冲突**
- 锚点：`docs/architecture/project-vision.md`（Product goal "MoonBit 开发工作台"；Explicit non-goals "维护业务领域（无用户/权限/支付/数据删除面）"；Success criteria 只谈 dev-guide 门禁）↔ `docs/roadmaps/nop-data-service-roadmap.md` WI10（`nop-auth`：用户/角色/三层权限）、`nop-engines-formats-roadmap.md` WI18（`nop-credential` 授权判定）；`docs/requirements/product-scope.md`（"Deferred scope: …业务应用功能"）；`docs/design/app-overview.md`（"表面只有四种"）；`README.mbt.md`、`moon.mod` description。
- 证据：对 `docs/requirements/*.md`、`docs/design/*.md`、vision、README 全文检索 "Nop"（排除仓库名）零命中。
- 影响：`docs/architecture/README.md` 把 vision 列为阅读顺序第 1 位；按 vision 的 non-goal，nop-auth 不该立项。"Nop 的 MoonBit 参考实现"这一目标也没有任何可判定的家族级 done 定义。
- Carrier：ISS-0002。

**X-02 · P1 · `ai-autonomy-policy.md` 把权限面标为"本项目不涉及"，且含不可判定条件**
- 锚点：Protected Areas 行 "支付 / 数据删除 / 鉴权权限 | none（本项目不涉及）" ↔ nop-data-service / nop-engines-formats 的权限 WI；"for backlog-selected work, the backlog row is `ready`" ↔ 本仓无 backlog（`roadmap-authoring.md` "Not the backlog"）；"Roadmaps carry no autonomy or blocker columns" ↔ "Use these labels on backlog/roadmap work items"（标签在 roadmap 上没有规定的书写位置）。
- Carrier：ISS-0004。

**X-03 · P1 · owner docs 滞后于已提交代码**
- 锚点：`docs/architecture/system-baseline.md`（"Data access approach: none (no database, no persistence)"、External platforms 未列 postgres/rabbita）↔ `moon.mod` 的 6 个 import；`docs/architecture/module-boundaries.md`（"`cmd/main` is the only executable package"、examples 允许依赖仅 `src/lib` + core）↔ `examples/web/*` 的 4 个 `pkgtype(kind: "executable")` 包与 mooncakes 依赖；`project-context.md`（Optional Layers 漏勾 `docs/analysis/`）；`docs/context/codebase-map.md`（缺 `nop-compat/`、`examples/web/` 6 包、`examples/prototypes/` 7 包、`parser_walkthrough`，全部条目停在 2026-12-21）；`docs/design/feature-inventory.md` 与 `mvp.md`/`product-scope.md`（仍把已交付的 G21 注册表依赖列为 deferred；发布"not started / Requirement source: none"而 nop-first-batch WI1/WI3 已立项）。
- Carrier：ISS-0005。

**X-04 · P2 · 十条 roadmap 没有跨 roadmap 优先序；WI37 与 first-batch WI14 的值谱系裁决抢跑**
- 锚点：`ai-autonomy-policy.md` Next-Work Selection Rule（"the roadmap whose scope best matches the request"）↔ `docs/roadmaps/README.md`（"not a global serialization order"）、`nop-first-batch-roadmap.md`（"顺序见 README"）；porting-difficulties WI37（deps: WI36, WI28=enum_vm）↔ `nop-moonbit-module-map.md` `nop-xlang`（仅当选"收敛到 nop-core Value"方案时 enum_vm 才作来源）。
- Carrier：ISS-0020。

### 4.3 nop 架构设计（A）

**A-01 · P1 · 反射规范 §4 的"独立生成包 + `impl BeanOps for T`"编译不过，三处语言前提未实测**
- 锚点：`docs/architecture/reflection-metadata-codegen.md` §4（"输出 = 每个被描述包一个**独立生成包** `src/<pkg>_reflect/gen_reflect.mbt`…pub-only 保证生成包只触达 owner 包的 pub 面，**独立成包无访问性损失**"、产物 (a) "`impl BeanOps for T with fn get_prop/set_prop`"）；INV-R4（"只允许 `pub` 成员"）；§3.2 constructor（"struct 字面量构造"）。
- 证据：PB1 `[4061]`；PB2a `[4145]`（`BeanOps` 必须是 `pub(open) trait`，否则除定义包外无人能实现）；PB4d `[4036]`（`constructor` 登记要求类型是 `pub(all)`，仅 `pub` 不可跨包构造——而 `.mbti` 能区分二者，INV-R4 却没写这条校验）。
- 影响：WI37 原型一开工就会撞墙并返工设计。可行形状已由 PB1b 证明：生成包内用本地 newtype 包装 owner 类型后 `pub impl`，再以 `&BeanOps` 注册；代价是 `T` 本身不再"是" `BeanOps`，INV-4 的"直取字段"多一跳。
- why-new：评审记录两轮只处理了 priv 折叠与 pub-only 裁决，未覆盖跨包语义。
- Carrier：ISS-0006。

**A-02 · P2 · 同文档的 R-1/R-3 前提过期，WI37 的 roadmap 文本未承载规范指派给它的验证**
- 锚点：§1.1 S4 "挂起（[U]）"、R-1 "原型 WI37 首项实测自定义 derive 宏能力"、R-2 "`&BeanOps` 形状与性能由 WI37 验证"、R-3 "无维护良好的 YAML 解析库时…JSON 形态" ↔ porting-difficulties roadmap 的 WI37 行（只写 reflect_gen 生成器 + 表达式引擎接缝）；头部 "状态：方案" 却位于 `docs/architecture/` 并以现在时叙述。
- 证据：PB5b（自定义 derive 不可行）；PB2b/PB1b（`&Trait` 四后端可行）；PB8（YAML 库存在）。
- Carrier：ISS-0006。

**A-03 · P1 · nop-compat 套件 roadmap 与 first-batch 互不设依赖，"套件是唯一验收权威"的义务无 carrier**
- 锚点：`docs/architecture/nop-compatibility-and-parity-testing.md` §5（"若套件尚无对应 active cases，需先按 §3 纳入 case，不能以无 case 视为通过"）、`nop-first-batch-roadmap.md` Cross-Cutting（"以固定版本 nop-compat 套件的全部适用 active cases 通过为验收"）↔ first-batch 24 个 WI 无一含"向套件贡献 case"，compat-suite WI13（端口侧 adapter）不依赖任何 module 交付。
- Carrier：ISS-0007。

**A-04 · P1 · 命名规范的 `pub using` re-export 规则不可执行**
- 锚点：`docs/architecture/nop-moonbit-naming-and-packaging.md` §0 决策表（"根包可在 `.mbt` 里用 `pub using` 选择性 re-export | 应当"）、§3.3。
- 证据：PB7b/PB7c 解析错误；PB7a/PB7d `using` 只是包内别名且不可 `pub`。
- Carrier：ISS-0010。

**A-05 · P1 · dual-scheduler 互斥（moonback 与 postgres.mbt 不能同进程）没有 carrier**
- 锚点：`docs/moonbit-guide/08-web-frameworks/11-closeout.md`（"同进程装配不可行"）、`05-recommended-architecture.md`（"需要 db 的场景其 HTTP 绑定 deferred…重开条件三条"）、`docs/analysis/2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md`（"前置闸门"）↔ 六条 nop roadmap 无任一 WI 涉及调度器/进程隔离；`nop-compatibility-scope.md` §4.1 要求 REST/GraphQL + 事务的边界兼容。
- 影响：Nop 服务端天然是"HTTP + DB 同进程"；当前选型下结构不可行，套件的 `http` surface 暂无运行时故事。
- Carrier：ISS-0008。

**A-06 · P1 · ORM 裁决两处相反且无取代链**
- 锚点：`docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md`（"需要全功能 ORM 时正确动作是采用 moonorm…不是自研"）↔ `nop-moonbit-module-map.md`（规划自研 `nop-orm`/`nop-dao`）。
- Carrier：ISS-0009。

**A-07 · P2 · YAML 兼容差异未评估：现有库不处理合并键、按 YAML 1.2 解析布尔**
- 锚点：`nop-compatibility-scope.md` §4.4（配置格式兼容："YAML 嵌套键的展开…必须一致"）、kernel roadmap `nop-config` WI22 ↔ PB8 结果。Java 侧 snakeyaml 按 YAML 1.1 处理 `<<:` 与 `yes/no/on/off`。
- 影响：若 Nop 内置 yaml 使用合并键或 1.1 布尔，MoonBit 侧会**静默改义**。需先用 nop-entropy 语料统计用量。
- Carrier：ISS-0021。

**A-08 · P2 · nop-compat / module map 的局部不一致**
- `nop-compat/recorder/nop/README.md` 写 "verify 模式用于 WI18 迁移前…"，编号顺延后迁移前基线是 WI19。
- `nop-compat-suite.md` §2.2 的 `nop-compat-suite` 资源清单漏列 §3.1 与 WI14 定为强制门槛的 `inventories/`；磁盘骨架也没有该目录。
- `docs/moonbit-guide/07-porting-difficulties/index.md` 自称唯一入口但停在 "35 个 WI，M1–M7"，M8 起的 WI 与交付物无行。
- `nop-moonbit-module-map.md` §6.7 表已立项 `nop-code`，脚注却写"另行立项"。
- kernel roadmap WI9 把 `nop-security`（§6.2 核心运行时）归入"数据/序列化 module"。
- 反射规范引用的 INV-F6 定义在 nop-chaos-flux 文档里，无出处；`nop-record-netty` 不含 Netty 代码却以宿主实现命名（违反命名原则 §3.2）；"Delta" 在仓内指三个不同机制（P3）。
- Carrier：ISS-0022。

**A-09 · P2 · CLI 契约的跨后端 argv 偏移未登记**
- 锚点：反射规范 §5 "`moon run cmd/main -- reflect-gen`"；`nop-compatibility-scope.md` §2（"明确声明的外部 CLI/进程契约"）。
- 证据：PB6——js 后端 `@env.args()` 多一个前导项。
- Carrier：ISS-0023。

**A-10 · P2 · 观察：兼容层整体未提交**
- HEAD（`3967159`）里的 parity-testing 文档是已被推翻的旧契约（parity manifest / `docs/registries/` 方案），工作区是新的 nop-compat 套件方案；scope、suite、反射规范、`nop-compat/`、compat roadmap 全部 untracked。克隆 HEAD 得到的是一套已作废的规范，WI36 的勾选证据也未入库。这是在途状态而非缺陷，按 nop-git 由人工决定提交时机；不立 carrier。

### 4.4 指南中的语言事实与代码片段（L）

**L-01 · P1 · `testing.md` §3 的 quickcheck 示例与其下规则互斥且不可编译** — PC1a `[4013]`；同页 "属性必须是单参数" 三行之下就是双参闭包。lesson 01 的复发。Carrier：ISS-0011。

**L-02 · P1 · `xlang-porting.md` L1 AST 枚举整块解析失败** — PC2a；构造器位置参数写了字段名（G7 定为解析错误）且用尾部 `} derive(Debug)`（01-error-model 已记为废弃语法）。这是 xlang 移植路线的第一块代码。Carrier：ISS-0012。

**L-03 · P2 · G26 表述过宽** — PC3a vs PC3b；`examples/errors/errors.mbt` 自己就在实参位置用 `{}`。Carrier：ISS-0026。

**L-04 · P2 · `allow-experimental-packages` 口径不一** — PC4 证明非必需；`async-and-concurrency.md` 无条件给出，`testing.md` 写"可能需要"。Carrier：ISS-0026。

**L-05 · P2 · dev guide §6 "异步测试…包需在 `for "test"` 中导入" 漏了 `for "wbtest"`** — `examples/web/minimal_http/moon.pkg` 正是这一形态。Carrier：ISS-0026。

**L-06 · P2 · 模块元数据卫生** — 根 `moon.mod` 声明了根模块内无人使用的 `moonbitlang/x@0.5.10`（唯一使用者是嵌套模块 `examples/registry`）；模块名 `nop/nop-moonbit` → `entropy-cloud/nop-moonbit` 的改名（受保护区域）发生在 "docs(age): split AGE guides…" 提交里；`README.mbt.md` 标题仍是 `# nop/nop-moonbit`；`examples/registry/moon.mod` 仍是 `nop/registry-example`。Carrier：ISS-0027。

**L-07 · P2 · `06-minimal-http.md` 同一文件 5 与 6 两个计数** — closeout 声称已修正，§4 表格行漏改。Carrier：ISS-0025。

**L-08 · P2 · `docs/moonbit-guide/index.md` §3 登记表缺 `docs/moonbit-guide/08-web-frameworks/00-index.md` 与 `01-ecosystem-matrix.md`** — 违反其自身 "三者缺一即视为索引不完整"；`00-introduction.md` 称"总入口之一"。Carrier：ISS-0028。

**L-09 · P2 · lesson 02 的措辞禁令在 `docs/moonbit-guide/08-web-frameworks/00-index.md` 复发**（"roadmap 勾选由 coordinator 在验收后执行"）— 指南语料没有任何一处引用 `docs/lessons/`。Carrier：ISS-0028。

**L-10 · P3** — dev guide 与 `publishing.md` 的 register/login 顺序相反；`nop-xlang-flux-mapping.md` 建议的 `nop-moonbit-kernel` 与命名规范不一致；`xlang-porting.md` §6 编号重复；`debugging.md` 的 4199 映射未标证据等级。

**L-11 · P3 · 可补充的已验证事实** — 派生 impl 仍需 `extend` 才有点语法（PB5a 的 hint 原文："`impl` cannot be invoked directly as method unless explicitly promoted via `extend`"）；`for a, b in xs` 的首个变量是下标。

### 4.5 证据可复现性（R）

**R-01 · P1 · 20 份难点文档的 `[V]` 验证包在被 gitignore 的 `_tmp/` 里、现已不存在**
- 锚点：`docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md` §5（"scratch 包：`_tmp/error-model-scratch/`（独立 moon 包，gitignore，不入库）"、"核心代码（…节选主干；内联测试 5 个见 scratch 文件）"）及其余 WI6–WI25 文档的同类段落；`_tmp/` 现仅剩 `docs-garbled-check/`。
- 影响：违反 Hard Rule 1 与 plan guide 的 "Every exit criterion has verifiable proof in the repo"；"独立复跑"只能复跑当时，之后无法复核。节选代码含未实现的桩函数（`{ /* match 提取 ctx.loc，见 scratch */ }`），本身不可编译。PC1a/PC2a 说明"看起来对的片段"确实会错。
- Carrier：ISS-0013。

### 4.6 AGE 方法与治理（G）

**G-01 · P1 · "谁勾 roadmap checkbox"：四份指南、两个派别**
- 锚点：`doc-organization.md` Bookkeeping 第 3 条（"The roadmap is written by exactly one step: the closure-audit pass of the delivering plan ticks the checkbox"）、`change-handoff-checklist.md`（"by the audit-pass step"）↔ `plan-authoring-and-execution.md` When Closing 第 9 步（"the coordinator ticks the roadmap work-item checkbox"）、`roadmap-goal-execution.md`、`parallel-roadmap-execution.md`（"written and immediately committed by the coordinator…Subagents never edit shared surfaces directly"）；`roadmap-authoring.md` 把所有权指给 roadmap-goal-execution。
- 影响：按前两份执行的审计代理会在审计中自行改 roadmap，破坏 coordinator 侧的 tick-before-snapshot 与 fast mode 的"plan worktree 永不编辑 roadmap"。
- Carrier：ISS-0014。

**G-02 · P1 · `--roadmap` 承诺的结构校验不存在；lint 命令钉死在已完成的 roadmap 上**
- 锚点：`roadmap-authoring.md`（"structural consistency is checked by `node tools/plan-status.mjs --roadmap`"、"duplicates are rejected by the structural check"、"Column-0 checkboxes outside milestone blocks are structural errors"）↔ `tools/plan-status.mjs` 的 roadmap 分支只做 fence 感知计数；`project-context.md` Lint 行的 `--roadmap docs/roadmaps/moonbit-foundation-roadmap.md` 现在只输出 "8/8 ALL COMPLETE"。
- Carrier：ISS-0015。

**G-03 · P1 · 两份 standalone 计划脱离 ledger 格式，pre-commit 提供静默逃逸**
- 锚点：`docs/plans/standalone/2026-12-25-0900-guides-to-age-guides-migration-plan.md`、`…-1700-age-docs-v2-refactor-plan.md`（无 frontmatter，正文自写"已完成"）与同目录的 `report.md` ↔ plan guide（"`status/mission/work-item` required"、"`completed` is derived and must never be written"）；`.githooks/pre-commit` 对首行非 `---` 的文件 "legacy/non-ledger file skipped"。
- 证据：`plan-status --list` 恒有 3 行 `invalid-yaml`，`--unfinished` 恒 4 条。产出当前整套 AGE 0.2 指南的两次交付本身绕开了格式法。
- Carrier：ISS-0016。

**G-04 · P1 · `nop-git` 技能与工作流指南相反，并携带 Maven 模板内容**
- 锚点：`.agents/skills/nop-git/SKILL.md`（"Default: do not use worktrees"、共享文件 "Default — declare and substantiate"、`ib state import` / `pom.xml` / `-Dtest=` 章节、207 行）↔ `roadmap-goal-execution.md`（"Each active roadmap executes in its own dedicated worktree…The main checkout stays untouched"、"the helper still rejects mixed ownership regardless of justification: …no 'admit and declare' path"）、`.agents/skills/README.md`（约 120 行上限）。
- Carrier：ISS-0017。

**G-05 · P1 · `age-drift.mjs` 实跑 exit 2，而迁移报告声称"origin schema 2 兼容"**
- 锚点：`tools/age-drift.mjs`（`origin.schema !== 1` → "Invalid AGE origin metadata"）↔ `.age-origin.json`（`"schema": 2`）、`AGE_VERSION`（0.2.0）；`docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md` 的兼容声明；全部方法层文档对 `age-drift` / `AGE_VERSION` / `.age-origin.json` 零提及。
- Carrier：ISS-0018。

**G-06 · P2 · 审计记录存储位置四种口径，外加一个空的 `docs/audits/2026/`**
- 锚点：`doc-organization.md` Volume Partitioning 与 `audit-execution.md` Filename Guidance（"`docs/audits/{year}/` from the start"）↔ `docs/audits/README.md`（扁平示例名）、`AGENTS.md` 文档地图（`docs/audits/`，同行却写 `docs/logs/{year}/`）、现实（4 份扁平记录 + 空 `2026/` 目录）。
- Carrier：ISS-0029。

**G-07 · P2 · `docs/analysis/README.md` 两条死链，且该目录不在任何引用守卫范围内**
- 锚点：README 链接 "2026-11-17-0230-goal-roadmap-capability-boundaries.md" 与 "2026-11-17-0100-age-v2-refactor-effectiveness-review.md"（全仓不存在、日期早于首个提交）；实际的 `2026-12-22-moonbit-porting-candidates.md` 未入索引；`tools/check-doc-references.mjs` 的 `DOC_ROOTS` 不含 `docs/analysis`。
- Carrier：ISS-0030。

**G-08 · P2 · 引用守卫把本仓三个现行文档列入"退役基线跳过"名单，且 `examples/` 不在根相对前缀表里** — `check-doc-references.mjs` 的 `RETIRED_BASELINE_DOCS` 含 `project-context.md`、`codebase-map.md`、`module-boundaries.md`，理由文字描述的是模板仓的退役引擎；名单里还有本仓不存在的 dsh-* 等条目。实测：在 `codebase-map.md` 里写反引号路径 `examples/audit_probes/run-all.sh`（文件存在）时，守卫的根相对前缀表只认 `docs`、`tools`、`src`、`.github` 等，于是按文档目录解析失败，再因"退役"被静默计为 `retired`（计数 0 → 1、exit 仍为 0）；同一行放进非退役文件则直接报 `[local]` 失败。Carrier：ISS-0031。

**G-09 · P2 · `doc-organization.md` 两分类表自相矛盾** — `docs/roadmaps/` 同时出现在 Normative 与 Timeliness 两行；`docs/requirements/` 标为 baseline 却有 dated 命名示例；`docs/debt-register.md`、`docs/registered-exemptions.md` 不属任何目录。Carrier：ISS-0032。

**G-10 · P2 · `issue-writing.md` 示例使用非法状态；审计严重级与 issue 严重级无映射** — 示例 `status: routed`，而生命周期只有 `open | triaged | deferred | exited`；P0–P3 ↔ `critical | major | minor | low` 未定义对应。Carrier：ISS-0033。

**G-11 · P2 · age-guides 残留源项目内容与无定义术语** — `parallel-roadmap-execution.md` 的"Per-Worktree Dev-Server Port (mandatory in fast mode)"（pnpm/vite/`~/.age/dev-port-registry.json`、"the mission-driver web dashboard does this already"）；`roadmap-goal-execution.md` 的 `rawStatus`/engine/mission-default/"consumer" 词汇在本仓无定义。违反 age-guides 的 "project-independent" 定位。Carrier：ISS-0034。

**G-12 · P3** — `application-development-workflow.md` Stage 0 把 `doc-organization.md` 列两次；Stage 13 列举的技能都已存在；`nop-grillme` 的注册名无 `nop-` 前缀（违反 `.agents/skills/README.md` 自己的规则）；`plan-audit-prompt.md` 两套严重级并存；`docs/skills/README.md` 注册表一行 5 格挤进 4 列；`START-HERE-after-copy.md` 引用不存在的 `install-age.sh` 与 mvn/dotnet/npm 示例；`check-docs-garbled.mjs` 在所有接线点都不阻断（现存报告 5 个 likely garbled 无载体）；`consumer-ledger.mjs` 接受指南未记载的语法且不校验 `hold`；Hard Rule 5 的目录列表与 timeliness 工具的实际范围不一致；`project-context.md` 含"this replaces the old … gate"的历史叙述。

### 4.7 状态面与记录（S）

**S-01 · P0 · moonbit-guide roadmap 的状态真值缺乏回执支撑**
- 锚点：`docs/plans/moonbit-guide/2026-12-22-1200-moonbit-guide-corpus-plan.md`（`status: draft`，无 Draft Review Record / Closure）↔ `docs/roadmaps/moonbit-guide-roadmap.md`（WI1–WI39 全勾；Deep Audit Record 末行 `dispatch audit #audit-2026-12-22-moonbit-guide-7-0e5a2b71 to guide-auditor-7` 之后没有结论行）↔ `docs/audits/2026/2026-12-22-moonbit-guide-audit.md`（第七轮 "Verdict: reject（无 blocking）"）与 `docs/logs/2026/12-22-moonbit-guide.md`（"协调者裁定收口，未再追加第 8 轮确认审计"）。
- 影响：按 plan guide，执行以激活为前提、闭包以配对审计回执为前提；这是 12-21 closure-audit 已指出（foundation 修复后）的同类问题在别处的复发。`plan-status --unfinished` 永远列出这份计划。
- Carrier：ISS-0003。

**S-02 · P1 · porting-difficulties：已勾 WI 无 plan、roadmap 内嵌过期"完成总结"、回执与计数失真**
- 锚点：roadmap 的 `- [x] WI36`、`- [x] WI39`（`docs/plans/` 下无对应计划，验收回执只在 `docs/audits/*-design-review.md`）；`## 完成总结（2026-12-24，WI35 验收中——总结段按勾选前口径落笔，WI35 勾选后由 coordinator 校准）`（承诺的校准未执行）；frontmatter `audit-rounds: 0` 与已消费的深度审计不符；Deep Audit Record 的 `findings=major:3 minor:6` 不是规定的 `none|items` 且无配对 dispatch 行。
- Carrier：ISS-0019。

**S-03 · P2 · moonbit-guide roadmap 的 M4–M7 整体嵌在 `## Deep Audit Record` 节内**，M 标题带日期括注。Carrier：ISS-0035。

**S-04 · P2 · 日志纪律** — `docs/logs/2026/12-21-moonbit-foundation.md` 的单一 `### 2026-12-21` 节里记录了 12-22 的审计轮次；`12-24-web-frameworks.md` 与 `12-23-porting-difficulties.md` 逐 WI 复述计划进度与验证细节（log guide "What NOT To Log"）。Carrier：ISS-0036。

**S-05 · P2 · `docs/debt-register.md` 与 `docs/registered-exemptions.md` 均为空** — garbled 守卫的 Σ(U+03A3) 误报在日志与审计里被反复"备案"、反复重新解释，却没进登记面。Carrier：ISS-0037。

**S-06 · P2 · web-frameworks：plans 目录 slug 与 roadmap 不一致** — `docs/plans/web-frameworks/` + `mission: web-frameworks` ↔ `moonbit-web-framework-roadmap.md`；行标签 `W1–W11` 偏离 `WI<n>` 惯例；无 Deep Audit Record 节。Carrier：ISS-0038。

**S-07 · P2 · 同一错误模式三度复发而未晋升** — "`.../` 路径缩写导致 check-doc-references 失败" 在 12-22 日志、第六轮与第七轮审计中重复出现，既无 lesson 也无 check。Hard Rule 9 的晋升链在此断链。Carrier：ISS-0039。

**S-08 · P3** — 回执 actor 均为逻辑名（`lead`、`guide-auditor-7` 等，计划内已声明）；`docs/plans/onboarding/` 空目录。

## 5. 核对后确认一致的部分

避免重复劳动，以下面经核对成立：

- 工具链版本六处声明与实机一致（含构建哈希）；G1–G30 的"规则 → 样例"映射逐条属实；7 个原型包 78 个测试、graphql_schema 20 个内联测试与文档一致。
- `src/lib`、`cmd/main` 完全符合受保护区域规则；G23 的 `for "test"`/`for "wbtest"` 写法在全部 moon.pkg 中一致。
- plan guide 的回执文法（`共识` token、verdict 白名单、actor 互异、payload 归一化）与 `plan-status.mjs`/`consumer-ledger.mjs`/`commit-plan.mjs` 实现逐条对得上；48 份 active 计划全部 `deliveryReady=true`。
- nop-* 六条 roadmap：10 + 16 + 7 + 22 + 6 = 61 个 module 各由唯一 WI 承接；跨 roadmap 偏序无环、全部指向存在的 WI；首批 10 个 module 的命名/依赖/后端矩阵在 naming §4.2、module map §2/§3、first-batch WI4–WI17 三方逐字一致。
- 兼容定义、surface 清单、case ID、`pass|fail|not-run|error` 词汇、record 单向权威在 scope/suite/parity 三文档与 `nop-compat/` README 之间无措辞冲突；`nop-compat/` 确为纯文档骨架、非 submodule。
- 四条非 nop roadmap 的勾选状态与日志、git 历史三方一致；08-web-frameworks 文档集内部（00-index、roadmap、11-closeout 的三处修正）互相咬合，并对后端矩阵做了诚实的 scoped 登记。
- 既有审计发现的 carrier 核查：12-21 / 12-22 / 12-24 / 12-26 四份审计的 findings 均已修复或经裁决，`docs/issues/` 此前不存在是合规的。
- lessons 01–03 均引用真实来源；每一天有提交的工作都有日志文件。

## 6. 建议处置顺序

最小、先解阻断的切片（载体均为 `docs/issues/`，按 ID 顺序即优先序）：

1. **ISS-0001 恢复验证基线**（P0）：一个 plan-first 计划内完成——两个 `moon.pkg` 各加 `supported_targets`（PA4 已证明四后端 check 转绿）；给 12 个真库测试加环境门控与有界连接超时，或移到独立的集成目标；对 3 个原型包跑 `moon fmt`；把 `moon check --target all` 与 PostgreSQL 前置条件写进 `project-context.md`；同步 dev guide §7、验证台账、system-baseline。之后每个原型计划的 `verify` 都绑上 `fmt-check`。
2. **ISS-0002 + ISS-0004 身份层改写**（P0/P1，需人工裁决产品定义）：一次性改写 vision / product-scope / mvp / app-overview / `README.mbt.md` / `moon.mod` description，补家族级 done 定义；把权限面改为受控行、删除 backlog 与 payment 残留、规定 autonomy 标签在 roadmap 上的书写位置。
3. **ISS-0003 + ISS-0019 状态真值**（P0/P1）：给 guide corpus plan 补配对回执或转 `superseded`；第 7 轮补结论行；WI36/WI39 补 plan 或把回执落进 Deep Audit Record；删掉 roadmap 内的"完成总结"节（内容已在 12-23 日志）；校准 `audit-rounds`。
4. **ISS-0006 + ISS-0010 反射规范与命名规范按实测修订**（P1，WI37 开工前）：§4 改为 newtype 包装形状（PB1b）或把 impl 生成回 owner 包；INV-R4 增加"`constructor` 要求 `pub(all)`"、"`BeanOps` 必须 `pub(open)`"；S4 由"挂起"改"否决"；R-3 记录 PB8 结果；删除 `pub using` 条款，改为显式包装函数。
5. **ISS-0011 / ISS-0012 / ISS-0013 / ISS-0026**：修两段不可编译的示例；把 `[V]` 验证包迁入仓库（建议 `examples/prototypes/` 或各文档同级的 `verify/` 包，如同本模块的做法）；补 G26 边界、`for "wbtest"`、experimental 选项与派生 impl 需 `extend` 的事实。
6. **ISS-0007 / ISS-0008 / ISS-0009 / ISS-0021**：compat-suite 与 first-batch 互指 deps；为 dual-scheduler 立一个明确的 carrier（进程隔离原型或等上游统一调度器）；给 moonorm 裁决加"被 Nop 兼容目标取代"注记；nop-config 开工前用 nop-entropy 语料统计合并键与 1.1 布尔用量。
7. **ISS-0014 ～ ISS-0018、ISS-0029 ～ ISS-0034（AGE 方法层）**：多数是单行修订；`age-drift.mjs` 需支持 schema 2；`nop-git` 需删 Maven 章节并对齐 worktree 与共享文件规则；audits 目录做一次机械迁移（更新入站引用后跑引用守卫）。
8. 其余 P2/P3 见 §4。

## 7. 局限

- 上游 Nop 行为断言（`NOP_*` 环境变量映射、operationName 体系、内置 ORM 规模）无第二来源可互证，未核。
- `mooncakes` 注册表状态（`entropy-cloud` 已注册、无已发布 module）只有 naming 文档单方记录。
- 分区子代理的报告已做锚点核对（引文逐条 grep 确认存在），但未对其全部结论做独立复跑；行号未逐一复核，故锚点以文件 + 章节 + 原文摘句给出。
- 仓库在审计期间持续变化，本报告描述的是 13:40 的快照；复跑 `examples/audit_probes/run-all.sh` 可判断哪些发现已被修掉（出现 `[DRIFT]`）。
- 真库测试的行为只在"端口被 Docker 占用"与"端口关闭"两种环境下观察；未验证文档所述 Homebrew PostgreSQL 环境下的结果。

## 8. 证据索引

- 探针源码与基线断言：`../../examples/audit_probes/run-all.sh`、`../../examples/audit_probes/scripts/pa4_supported_targets_fix.sh`、`../../examples/audit_probes/scripts/pb8_yaml_library.sh`。
- 一次性命令输出（审计当天的原始日志，位于被 gitignore 的 `_tmp/doc-audit/`，不入库）：`verify-static.log`（fmt/check/build/run）、`verify-test.log`（`moon test --target all` 的 66 条编译错误）、`check-{wasm,wasm-gc,js,native}.log`、`pa4.log`、`run-all-final.log`（41/41）。
- 工具输出：`node tools/plan-status.mjs --list` → `52 plan(s): active=48, draft=1` + 3 行 `invalid-yaml`；`--roadmap` → foundation 8/8、guide 39/39、web-framework 11/11、porting-difficulties 37/42、nop-* 0/24、0/31、0/18、0/37、0/13、0/25；`check-doc-timeliness` exit 0（64 docs）；`check-doc-references` exit 0（160 docs）；`age-drift` exit 2。
- 环境：`git remote -v` 为空；`core.hooksPath=.githooks`；`lsof -iTCP:5432` → `com.docke`。

## 9. carrier 对应表

每个 P0–P2 发现恰有一个 carrier：`docs/issues/ISS-NNNN-*.md`（状态 `open`，等人工 triage；格式见 `docs/age-guides/issue-writing.md`）。
P3 以组的形式记在 §4，其中非纯外观的细项并入 ISS-0040，其余不立 carrier。

| Carrier | 级别 | 承载的发现 | 一句话 |
| --- | --- | --- | --- |
| ISS-0001 | critical | V-01 V-02 V-03 V-04 V-05 | 三条文档化验证门禁为红，owner 文档仍声明全绿 |
| ISS-0002 | critical | X-01 | 身份层零 Nop，vision 的 non-goals 与 roadmap 家族冲突 |
| ISS-0003 | critical | S-01 | moonbit-guide 计划永久 draft、第 7 轮审计无结论 |
| ISS-0004 | major | X-02 | autonomy policy 权限面"不涉及"、backlog 条件不可判定 |
| ISS-0005 | major | X-03 | owner docs 滞后于已提交代码 |
| ISS-0006 | major | A-01 A-02 | 反射规范的语言前提未实测（孤儿规则 / pub(all) / pub(open) / derive / R-3） |
| ISS-0007 | major | A-03 | compat-suite 与 first-batch 互不设依赖 |
| ISS-0008 | major | A-05 | dual-scheduler 互斥无 carrier |
| ISS-0009 | major | A-06 | ORM 裁决两处相反 |
| ISS-0010 | major | A-04 | `pub using` re-export 语法不存在 |
| ISS-0011 | major | L-01 | testing.md quickcheck 示例不可编译 |
| ISS-0012 | major | L-02 | xlang-porting L1 枚举不可编译 |
| ISS-0013 | major | R-01 | `[V]` 验证包不可复现 |
| ISS-0014 | major | G-01 | 谁勾 roadmap checkbox 两派冲突 |
| ISS-0015 | major | G-02 | `--roadmap` 结构校验不存在、lint 钉死单一 roadmap |
| ISS-0016 | major | G-03 | standalone 计划脱离 ledger 格式、hook 静默跳过 |
| ISS-0017 | major | G-04 | nop-git 技能与工作流指南冲突、Maven 残留 |
| ISS-0018 | major | G-05 | age-drift 与 origin schema 2 不兼容 |
| ISS-0019 | major | S-02 | porting-difficulties 状态记录失真 |
| ISS-0020 | minor | X-04 | 无跨 roadmap 优先序、WI37 谱系依赖 |
| ISS-0021 | minor | A-07 | YAML 合并键 / 1.1 布尔兼容差异 |
| ISS-0022 | minor | A-08 | nop-compat / module map / 难点索引局部不一致 |
| ISS-0023 | minor | A-09 | 跨后端 argv 偏移 |
| ISS-0024 | minor | V-06 | CI 无 remote、工具链未钉版本 |
| ISS-0025 | minor | V-07 L-07 | 验证台账权威循环、测试计数三套 |
| ISS-0026 | minor | L-03 L-04 L-05 L-11 | G26 边界、experimental 选项、wbtest 导入、派生 impl 的 extend |
| ISS-0027 | minor | L-06 | 模块元数据卫生 |
| ISS-0028 | minor | L-08 L-09 | moonbit-guide index 缺行、lesson 02 措辞复发 |
| ISS-0029 | minor | G-06 | audits 存储位置四种口径 |
| ISS-0030 | minor | G-07 | analysis README 死链、守卫盲区 |
| ISS-0031 | minor | G-08 | 引用守卫的退役名单含现行文档 |
| ISS-0032 | minor | G-09 | doc-organization 两分类表自相矛盾 |
| ISS-0033 | minor | G-10 | issue-writing 示例非法状态、严重级无映射 |
| ISS-0034 | minor | G-11 | age-guides 源项目残留与无定义术语 |
| ISS-0035 | minor | S-03 | guide roadmap 的 M4–M7 嵌在 Deep Audit Record 内 |
| ISS-0036 | minor | S-04 | 日志纪律 |
| ISS-0037 | minor | S-05 | debt-register 为空 |
| ISS-0038 | minor | S-06 | web-frameworks plans slug 不一致 |
| ISS-0039 | minor | S-07 | `.../` 缩写三度复发未晋升 |
| ISS-0040 | minor | G-12 L-10 S-08 | 守卫行为与规则文本不一致及若干 nit |

未立 carrier 的观察项：A-10（兼容层整体未提交——在途状态，提交时机由人工决定）。
