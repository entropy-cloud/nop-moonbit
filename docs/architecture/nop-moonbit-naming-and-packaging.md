# Nop 平台 MoonBit 移植：命名与包管理规范

> 本文是 **Nop 平台移植到 MoonBit** 的命名、包/module 组织、GitHub 仓库组织与 mooncakes.io 发布规范。
> 适用读者：新增或重构 `entropy-cloud` 命名空间下的 MoonBit 代码、决定"这段代码该放哪个 module/仓库"、准备首次发布到 mooncakes.io 的人（含 AI 代理）。
> 依据：官方 `moon` 文档（`~/ai/moonbit/official/moonbit-docs/next/toolchain/moon/{module,package,workspace,package-manage-tour}.md`、`~/ai/moonbit/official/moonbit-docs/next/language/packages.md`）、本机工具链 `moon 0.1.20261207 / moonc 1.0.0-rc2` 实测、本地生态语料 `~/ai/moonbit` 统计与实例。证据等级：`[S]` 官方文档/源码；`[V]` 本仓库/本机实测；`[U]` 待确认。
> 相关文档：[nop-moonbit-module-map.md](nop-moonbit-module-map.md)（目标 module/package 清单与依赖图）、[nop-compatibility-scope.md](nop-compatibility-scope.md)（外部兼容范围）、[nop-compatibility-and-parity-testing.md](nop-compatibility-and-parity-testing.md)（外部边界的双仓对照测试）、[moonbit-dev-guide.md](moonbit-dev-guide.md)（语言与工具链规则 G1–G30）、`docs/moonbit-guide/03-engineering/packages-and-build.md`、`docs/moonbit-guide/03-engineering/publishing.md`、`docs/moonbit-guide/index.md`。

## 0. 决策速览（先看这张表）

| 问题 | 规范结论 | 级别 |
| --- | --- | --- |
| GitHub 账号/仓库 | 账号 `entropy-cloud`（**User**，非 Organization）；目标仓库 `entropy-cloud/nop-moonbit` **待创建**（无 git remote，GitHub 404）；不另建账号 | 必须 |
| 是否拆多个 GitHub 仓库 | **起步阶段：单仓（monorepo）**；文档、可发布 module、示例都留在这个仓库。达到拆分条件（§5.3）再拆 | 必须 |
| 一个 module 还是多个 | 发布代码按**多个 module** 组织（一个 module = 一个发布/版本单位）；同一 module 内允许任意多个 package | 必须 |
| 仓库内 module 放哪 | `modules/<name>/`（各含 `moon.mod` + `src/`）；仓库根 `moon.work` 统一管理（members 含 `"."` 与各 `modules/*`） | 必须 |
| 根 module `entropy-cloud/nop-moonbit` | 保留为**参考/示例 module**（原型、web 示例、指南示例），**不发布**到 mooncakes | 必须 |
| mooncakes 账号 / 命名空间 | **已注册 `entropy-cloud`**（2026-12-24）；无组织账号模型 → 项目共享账号持有（凭据保管人登记），不以个人账号发布；发布 module 名第一段必须是 `entropy-cloud` | 必须 |
| module 名格式 | `entropy-cloud/nop-<kebab-case>`：统一 `nop-` 产品前缀（`entropy-cloud` 是账号不是产品名），如 `entropy-cloud/nop-core`；全局唯一、发布后不改名。清单见 [nop-moonbit-module-map.md](nop-moonbit-module-map.md) | 必须 |
| package 名格式 | 目录名即包名（不可配置）：`lower_snake_case`（`[a-z][a-z0-9_]*`）；**禁止 `-`、禁止大写开头、禁止通用名**；私有实现放 `internal/` | 必须 |
| module 内布局 | `source = "src"`；**主包在 `src/`**（`src/moon.pkg` + 实现）；子包放 `src/<pkg>/`；跨包访问一律显式——消费方 `import` 全路径后用 `@短名` 限定访问；需要门面时由根包手写显式 re-export 包装函数（`pub fn hi() -> @sub.Hi { @sub.hi() }`），类型层面用 `pub type` 别名或显式 newtype 包装；`pub using` 不是合法语法，不用作 re-export 手段 `[V]` | 应当 |
| 版本号 | SemVer 2.0.0；MoonBit 1.0 发布前**禁止** `>= 1.0.0`，一律 `0.x.y`；每个 module 独立版本；破坏性改动在 `0.x` 下 bump MINOR | 必须 |
| 后端声明 | I/O 模块显式 `supported_targets`（`native` + classic `wasm`），纯算法模块不限制；每 module 写 `preferred_target`；矩阵落 README | 必须 |
| License | **首次发布前**给仓库加 `LICENSE` 并在每个发布 `moon.mod` 写 SPDX `license`；owner 已确认 MIT（2026-12-26）；仓库 `LICENSE` 与每个发布 `moon.mod` 的 SPDX `license` 必须与之一致 | 必须（人类决定） |
| 第三方搬运代码 | 未核实许可证的 vendored 代码（如 `examples/web/http_router_wasm_probe/`）**禁止发布** | 必须 |
| 稳定度标记 | 未定型的公开包标 `experimental = true`（消费者需显式 opt-in）；仅供内部使用的 module 才设 `moon.mod` 的 `private = true` | 应当 |
| 发布前门禁 | `moon check --deny-warn`、支持后端测试矩阵全绿、`moon fmt --check`、`moon package --list` 审阅、`moon publish --dry-run`；CI 只从 tag 发布 | 必须 |

## 1. MoonBit 包模型与发布约束（事实基线）

### 1.1 三层单位与命名推导 `[S]`

```
module   = 有 moon.mod 的目录（发布、依赖解析、版本、文档打包的单位）
package  = 有 moon.pkg 的目录（编译单元 & 命名空间；文件名不是命名空间）
file     = .mbt / .mbt.md 源文件
```

- `moon.mod` 的 `name = "user/project"`：可含字母、数字、`_`、`-`、`/`。**发布到 mooncakes.io 的 module 名必须以注册用户名开头**（`user` = mooncakes 用户名）。`[S]`
- **package 名不可配置**：= module 名 + 相对**源码根**（`source` 字段，默认 `.`）的路径。默认别名 = 包路径最后一段；可用 `import { "owner/module/pkg" @alias }` 覆盖。`[S]`
- `source = "src"` 时，`src/<pkg>` 的包名是 `owner/module/<pkg>`（路径中**不出现** `src`）；`src/` 自身有 `moon.pkg` 时它是 module 的根包。`[S]`（`module.md` §source；语料 `moonbitstack/moongql/moon.mod` 即 `source = "src"`）
- 包级依赖在 `moon.pkg` 的 `import { ... }` 声明；测试专用依赖用 `for "test"` / `for "wbtest"`；包类型 `pkgtype(kind: "library" | "executable" | "foreign_library")`（默认 library）；`supported_targets` 限制后端（module 级也可写）；`experimental = true` 让消费者显式 opt-in。`[S]`
- `internal/` 规则：`a/b/c/internal/...` 下的包只对 `a/b/c` 及以下可见（私有实现用）。`[S]`
- 测试文件：`*_test.mbt` 黑盒（只能访问 `pub` API）、`*_wbtest.mbt` 白盒（可访问包内私有）；内联 `test { ... }` 也属于包。`[V]`（仓库先例）

### 1.2 module 元数据与发布规则 `[S]`

`moon.mod` 常见字段：`name`（必需）、`version`（发布必需，SemVer 2.0.0）、`readme`、`repository`、`license`（SPDX）、`keywords`、`description`、`private`、`source`、`import { "owner/mod@x.y.z", }`、`preferred_target`、`supported_targets`（模块级，可选；亦可写在其 `moon.pkg`）。完整字段以官方 `module.md` 为准。（官方 tour 文档还提到 `homepage`，但 `moon 0.1.20261207` 的 schema 不接受该键——`moon check` 报 `Unexpected key 'homepage'`——不要写它。）

- **MoonBit 1.0 之前，不支持发布 `1.0.0` 及以上版本**（`module.md`：`Publishing version 1.0.0 or later is not supported before MoonBit 1.0`）；要用 1.x 能力需等 1.0 正式版。
- 主版本路径：`owner/library/v2`（过 1.0 后大版本 ≥2 的约定；当前不适用）。
- 已发布版本不可变、不可删除（发布后只能升版本修复）；整模块弃用用 `moon deprecate <module> --reason ...`（`moon deprecate` 不影响版本解析，只会告警）。`[U]`
- `moon publish --help`：`--dry-run` 只校验不创建 release；`private = true` 请求受限可见性（由 registry 检查权限），省略/false 为公开。
- 打包内容：默认遵循 `.gitignore`；目录内出现 `.moonignore` 时**替代**该目录的 `.gitignore`（不合并）；`_build/`（module 根）永远排除；默认排除所有以 `.` 开头的文件/目录（可在 `.moonignore` 用 `!` 重新包含）；`moon package --list` 是唯一可信的清单检查。`[S]`
- 约定：`moon add <module>@<version>` / `moon remove` 维护**已发布 registry module** 的依赖声明，不手抄版本号（无本地路径参数；未发布成员见 §4.3）；**已存在的依赖要升版本必须加 `-u`/`--upgrade`**（`moon add -u <module>@<new-version>`；不带 `-u` 的 `moon add <module>@<ver>` 会提示 already exists、不改声明；`moon add -u <module>` 升到最新）。`moon update` **不改写 `moon.mod`**（默认只同步 Git registry index；`MOON_REGISTRY_API=1` 时才查询并报告可用更新）。版本解析是 **Minimal Version Selection**。`[S]`

### 1.3 workspace（`moon.work`）`[S]`+`[V]`

- `moon.work` 的 `members = [ "相对路径", ... ]` 列出一个仓库内的多个 module；工作区命令在仓库根运行（`moon check --target all`、`moon test --target all`、`moon info`、`moon clean`）。
- 成员 module 间依赖：`@version` 被忽略，直接解析工作区本地源码；`moon work sync` 把成员 `moon.mod` 里的版本对齐到工作区成员版本；`moon work init` / `moon work use` 维护成员表。
- **`publish` 等命令是 module-only**：在具体成员目录执行 `moon -C modules/nop-<component> publish`。`[S]`
- 仓库根可同时保留根 module 与子目录 module：**members 里加 `"."` 即把根 module 纳入工作区**——实测 `members = [".", "modules/a"]` 时根目录 `moon check --target all` 同时检查两者。未列入 members 的根 module 会得到警告。`[V]`

## 2. 生态惯例（实证调查）

调查对象：本地语料 `~/ai/moonbit/{official,community,ecosystem}`（2026-12-24 快照）。`[V]`

### 2.1 数字与形态

- 语料共有 **2,791 个唯一 module 名**；**约 690 个新格式 `moon.mod` 条目有 ≥5 个自有 package 目录**（占约 3.15k 条目 ≈22%；单包 module 约 52%；计数脚本 ±1）——多包 module 大量存在，但并非唯一形态。口径：遍历 `~/ai/moonbit/{official,community,ecosystem}`（跳过 `_build`/`node_modules`/`.git`/`target`，仅新格式 `moon.mod`）解析 `name`；包数 = 同 module 内 `moon.pkg` 数（遇嵌套 `moon.mod` 即停）；约 3.15k 个 `moon.mod`（含 fixture 副本，随快照微动）。
- `-` 与 `_` 在 module 名/目录中都实际被大量使用（含 fixture），两种字符都合法；但 **module 前缀=用户名** 是硬约束。
- 大 module 实例：`moonbitstack/moongql` 55 个包目录（`source = "src"`，单一 `moon.mod`）；`moonbitstack/moonorm` 47；`moonbitstack/moonhttp` 35；`moonbitlang/async` 33（`official/async`；语料另有一份 24 包副本）；`moonbit-community/rabbita` 23；`moonbit-community/postgres`（仓库名 `postgres.mbt`）11 个包（顶层 `client`/`pgpool`/`protocol` + `protocol` 子包与 `tests`）。

### 2.2 三种并存的仓库组织模式

| 模式 | 实例 | 做法 |
| --- | --- | --- |
| A. 单仓库 = 单 module（多 package） | `moonbitstack/moongql`、`moonbitstack/moonorm`、`moonbit-community/postgres.mbt` | 一个 `moon.mod`，包放 `src/...` 或直接子目录；**最主流** |
| B. 单仓库 = 多 module（workspace） | `moonbit-community/rabbita` 仓库 | 根 `moon.work` members 含 `rabbita`（`moonbit-community/rabbita` 0.19.0）、`warren`（`moonbit-community/warren` 0.5.0）、`rui`（`moonbit-community/rui` 0.5.4）、`doc`、`examples/*`、`e2e/apps/*`、`website/*`；每个成员独立 `moon.mod` 与版本；**同一仓库发布至少 4 个已发布 module（`rabbita`、`warren`、`rui` 与 `Yoorkin/shiki`）** |
| C. 每 module 一个仓库 | 组织 `moonbitstack`：`moongql`、`moonorm`、`moonhttp`、`moonasgi`、`moondi`… 各自一个 GitHub 仓库 | 每个仓库一个 `moon.mod`；适合独立演进/独立维护者的库 |

补充事实：**GitHub 仓库名不必等于 module 名**（`postgres.mbt` 仓库 → `moonbit-community/postgres` module；二者用 `moon.mod` 的 `repository` 字段关联）。module 名与仓库名一致是常见但非强制。`[V]`

### 2.3 package 命名与文档惯例

- 语料里绝大多数包目录是 `lower_snake_case` 或单数小词（`lang`、`schema`、`exec`、`server`、`pgpool`、`client`、`protocol`、`html`、`vdom`）。
- **带 `-` 的 package 目录存在但会丢失默认别名**：本机实测（`/tmp`）包目录 `foo-bar`，`import { "t/nametest/foo-bar" }` 后写 `@foo_bar.hi()` 报 `Cannot use @foo_bar: package foo_bar is not imported`；必须显式别名 `@fb` 才能用。→ 规范禁止包目录用 `-`。`[V]`
- **包级文档**：公共子包放 `README.mbt.md`（可含被 `mbt check`/doctest 检查的 MoonBit 代码块；如 `~/ai/moonbit/community/rabbita/rabbita/html/README.mbt.md`、`~/ai/moonbit/community/postgres.mbt/client/README.mbt.md`、`~/ai/moonbit/community/postgres.mbt/pgpool/README.mbt.md`）；module 根 README 用 `README.mbt.md`。`[V]`
- `*.mbti`（`pkg.generated.mbti`）是 `moon info`/`moon check` 生成的接口快照：**不手改、不入库**（本仓库 `.gitignore` 已含 `*.mbti`）。`[V]`

## 3. 命名规范

### 3.1 组织、账号与命名空间

| 项 | 规范 |
| --- | --- |
| GitHub 账号 | `entropy-cloud`（nop-entropy 所在账号；GitHub API 类型为 **User**，不是 Organization；`entropy-cloud/nop-entropy` 存在且为 Apache-2.0，README badge 指向它） |
| 仓库 | `entropy-cloud/nop-moonbit`（**待创建**；2026-12-24 查 GitHub 404；本仓库本地 checkout 无 git remote，需 owner 建仓并配 remote 后推送） |
| mooncakes 用户名 / 命名空间 | **`entropy-cloud`**（已注册）—— 所有发布 module 形如 `entropy-cloud/nop-<component>` |
| 账号归属 | 账号由项目维护组持有（共享凭据/CI secret），禁止用个人账号发布 `entropy-cloud` 命名空间；账号所有者与凭据保管人在 `docs/context/` 或仓库 `MAINTAINERS.md` 登记（owner 人工确认） |

依据与注意：
- module 名必须以用户名开头是 registry 规则（`module.md`）→ **先注册/确认用户名，再定首批发布名**。`[S]`
- 用户 2026-12-24 注册用户名 **`entropy-cloud`**；`moon view entropy-cloud` 可查（暂无已发布 module）；mooncakes 只有用户账号模型 → 用共享项目账号并在仓库登记凭据保管人。`[V]`（用户确认）
- **禁止**使用 `moonbitlang`、`moonbit-community`、`moonbitstack` 等他人命名空间发布 nop 代码。

### 3.2 module 命名

**格式：`entropy-cloud/nop-<kebab-case>`**（`nop-` 为产品前缀），如 `entropy-cloud/nop-core`、`entropy-cloud/nop-eql`、`entropy-cloud/nop-graphql-exec`。

- `entropy-cloud` 是 mooncakes 注册用户名（命名空间），**不是产品名**；发布 module 统一带 `nop-` 前缀，使 `moon search nop`/包列表一眼识别为 Nop 平台组件、避免 `value`/`delta` 之类泛名被误认为通用库；根参考 module `entropy-cloud/nop-moonbit` 已符合同一规则。不要重复 `nop-nop-`，也不再套 `entropy-cloud-`。
- 只用小写字母、数字、`-`；不用大写（统一小写，避免大小写混用带来的歧义）；不用 `_`（把 `_` 留给 package 目录与代码标识符，避免在 import 路径中混淆两种分隔符）；单段短名优先（如 `nop-eql` 而不是 `nop-eql-subset`；`nop-graphql-schema` 而不是 `nop-graphql-schema-subset`）。
- module 名是**长期身份**：改名等于发布一个新 module 并把旧 module `moon deprecate`；定名前按 §4.1 过一遍拆分准则并对照 [nop-moonbit-module-map.md](nop-moonbit-module-map.md)。
- 名字表达"领域/能力"，不表达实现细节或版本（不要 `v2` 之类，除非走 `/vN` 主版本路径）。
- 仅当**同类能力需要并存多个切入面**时才建子名（如 `nop-graphql-schema` = 纯 schema 面，`nop-graphql-exec` = executor 面；前者四后端零外部依赖，故必须拆分）。
- 因 module 名末段含 `-` 不是合法 MoonBit 标识符：**导入该 module 的根包时必须写显式别名**（`import { "entropy-cloud/nop-eql" @eql }`）；子包（如 `entropy-cloud/nop-core/value`）默认别名可用（`@value`）。

### 3.3 package 命名与目录布局

**格式：`lower_snake_case`**（`[a-z][a-z0-9_]*`，不得以数字开头、不得含 `-`/`.`/空格/大写）。

- 名字是名词或角色：`value`、`errors`、`ast`、`lexer`、`parser`、`sql_gen`、`registry`、`executor`、`adapter`、`validate`、`state_table`、`mqtt`…；
- **禁止**通用占位名：`core`、`lib`、`util`、`utils`、`common`、`misc`、`types`（import 后 `@core`、`@util` 无信息量且易与标准库/他库冲突）；确实共享的工具要起领域名（`value`、`dec`、`error_model`）；
- 私有实现放 `internal/<area>/`（可含 `src` 内子路径），不对外暴露；
- **module 布局**：发布 module 用 `source = "src"`，**主包就是 `src/` 本身**（`src/moon.pkg` + 实现 `*.mbt`；此时包 id 是 `entropy-cloud/nop-<component>`（如 `entropy-cloud/nop-eql`），不会出现 `entropy-cloud/nop-eql/eql` 这种重复段）；需要拆子包时再放 `src/<pkg>/moon.pkg`；跨包访问一律显式——消费方 `import` 全路径后用 `@短名` 限定访问（现有约定）；需要门面/facade 时由根包手写显式 re-export 包装函数（如 `pub fn hi() -> @sub.Hi { @sub.hi() }`：跨包函数调用用点语法委托，探针 `@facade.hi()` 形态 `[V]`）；类型层面的跨包别名用 `pub type` 别名或显式 newtype 包装。语法事实 `[V]`：`pub using` 不是合法语法（实测解析错误 "No 'public' visibility for \`using\`"，PB7b/PB7c）；合法的 `using @pkg { … }` 只是包内别名、不产生 re-export，下游访问报 `[4021]`（PB7a/PB7d）。示例/基准放 `examples/`（是否作为 workspace member 视需要）；
- 参考/演示 module（根 `entropy-cloud/nop-moonbit`）保持现状：`src/lib`、`cmd/main`、`examples/...`。

`moon.pkg` 写法约定：
- import 一律写全路径 `"module 名/包路径"`（如 `"entropy-cloud/nop-core/value"`、`"entropy-cloud/nop-eql"`）；跨包用显式 `@短名`（`@value`、`@eql`）；
- 仅测试用依赖写 `for "test"` / `for "wbtest"`；`[V]`
- 需要限定后端时写 `supported_targets = "native+wasm"`（模块级/包级均可）；需要消费者显式 opt-in 的实验 API 写 `experimental = true`；
- 不要手改生成的 `*.mbti`。

### 3.4 文件与测试命名

- 源文件：`lower_snake_case.mbt`，按职责命名（`lexer.mbt`、`parser.mbt`、`ast.mbt`、`printer.mbt`、`errors.mbt`、`contract.mbt`）；一个包可以多文件（文件名不是命名空间）。
- 测试：黑盒 `*_test.mbt`，白盒 `*_wbtest.mbt`，可多个文件（`parser_test.mbt`、`roundtrip_test.mbt`）；
- 契约/不变量注释沿用现有 INV 风格（`INV-S6` 等）放在 `contract.mbt` 或类型定义上方；`[V]`
- README：module 根 `README.mbt.md`；包级 `README.mbt.md` 只给有独立公开 API 的包；
- 自定义脚本/工具脚本用 `.mbtx`（`moonx` 直接跑；`moonbit-dev-guide.md` 先例）；非发布脚本放 module 目录外，或在该 module 的 `.moonignore` 里排除（module 根下未被 ignore 的文件默认会被打包进 archive——本机 `moon package --list` 实测）。

### 3.5 代码标识符与领域命名

沿用 MoonBit 语言规范（`moonbit-dev-guide.md` G13）：值/函数/变量 `lower_snake_case`，类型/枚举构造器 `UpperCamelCase`，trait 用名词/形容词，错误类型用 `*Error` / `suberror`。补充规范：

- 移植 nop（Java）概念时**保留领域语义**但按 MoonBit 惯例改写形态：`BizModel` → MoonBit 类型名可用 `BizModel`（与 Java 同名可对照）；函数用 `lower_snake`（`find_by_id`、`save`、`validate`）；
- 不再给每个符号加 `Nop`/`XLang` 前缀——命名空间已由 module 名隔离（moonbit-dev-guide G13 派生）；
- 缩写按「词」处理：`eql`、`mqtt`、`http`、`sql`、`ast`、`id`、`uri`（`parse_eql`、`AstNode`、`MqttFrame`）；
- 公开 API 用 `///` doc 注释；`///|` 是空的文档注释行，只用于显式分隔顶层条目、本身不承载文档内容。文档注释里标 `mbt check` 的代码块会被 `moon check` 与 `moon test` 检查/运行（doctest）。`[S]`

## 4. 包管理规范

### 4.1 module 拆分准则（何时一个 module，何时新建）

MoonBit 的**发布、依赖、版本、文档单位都是 module**（`moon add entropy-cloud/nop-x` 拖入整个 module 及其 `moon.mod` 里声明的全部依赖）。因此拆 module 的判断标准是：

1. **依赖重量/后端面不同** → 拆。无外部依赖的四后端纯算法（`entropy-cloud/nop-core`、`entropy-cloud/nop-eql`）不能与依赖 `postgres.mbt`/`async`/`moonback` 的库塞进同一个 module；否则纯库消费者被迫解析异步运行时/I/O 依赖。`[V]`（本仓库 `moon.mod` 现 import 6 个外部依赖即反例；这些 I/O 库实际运行面是 native+classic wasm——wasm-gc/js 下 `@http.ServerConnection` 等类型不在编译面，见 `docs/moonbit-guide/08-web-frameworks/11-closeout.md` §3）
2. **消费者会只要其中一个** → 拆。判断句：「需要 A 的人是否总是需要 B？」否则同 module 多包即可（包不单独发布）。
3. **发布节奏或贡献者/治理不同** → 拆（独立 module 可独立发版、`moon deprecate`）。
4. 否则 → **同 module 内加 package**，不要为每个小包建 module。

配套规则：
- 依赖方向必须无环；基础 module 不依赖上层。分层（权威依赖图见 [nop-moonbit-module-map.md](nop-moonbit-module-map.md) §3）：L0 零依赖 `nop-core`/`nop-delta`/`nop-mqtt-codec`/`nop-graphql-schema`；L1 依赖 `nop-core` 的 `nop-eql`/`nop-xlang`/`nop-state-machine`；目标态 L2 `nop-timeseries-query`（→`nop-core`+`nop-eql`）、`nop-postgres`（→`nop-core`+`nop-eql`）、`nop-graphql-exec`（→`nop-core`+`nop-graphql-schema`）。`[V]`
- **纯算法 module 的 `moon.mod` `import` 块只允许声明对其他 nop 纯算法 module 的依赖，不得引入外部 I/O 依赖**（无 nop 依赖的 module 如 `entropy-cloud/nop-core` 的 `import` 块为空；`entropy-cloud/nop-eql → entropy-cloud/nop-core` 这类依赖必须在 `moon.mod` 声明——包级 `moon.pkg` import 不算 module 依赖）；`[V]`（`examples/prototypes/*` 的包级 `moon.pkg` 只 import core 或兄弟原型；这些原型目前没有自己的 `moon.mod`；提升为独立 module 时，兄弟原型的包级 import 要转成 `moon.mod` 的 `import` 声明）
- 每个发布 module 的 `preferred_target` 按其主用法设置：纯算法 `wasm`（沿用本仓库根 `moon.mod` 现状）、I/O 集成 `native`。

### 4.2 目标 module 清单与依赖（定稿）

权威清单、包布局、依赖图与源码核对见 [nop-moonbit-module-map.md](nop-moonbit-module-map.md)（§2–§3、§7）。首批 10 个发布 module（统一 `entropy-cloud/nop-<component>`）：

- 零 nop 依赖（四后端）：`nop-core`、`nop-delta`、`nop-mqtt-codec`、`nop-graphql-schema`
- 依赖 `nop-core`（四后端）：`nop-eql`、`nop-xlang`（目标态）、`nop-state-machine`
- 依赖 `nop-core` + `nop-eql`：`nop-timeseries-query`（四后端，目标态；原型现零依赖、自持 SqlDesc，提升时统一）、`nop-postgres`（native+wasm）
- 依赖 `nop-core` + `nop-graphql-schema`（native+wasm，经 postgres）：`nop-graphql-exec`

模块来源、抽取清单与测试可移植性见 map §2/§7：`graphql_exec`/`pg_crud` 的既有测试多数属示例级（`users.mbt`/`db.mbt`/live），不能直接当作 `nop-graphql-exec`/`nop-postgres` 的模块测试基线；`nop-xlang` 以 §4 方案①为前提。

- `examples/web/graphql_exec/users.mbt` 等应用级 resolver/CRUD 演示不发布；`examples/web/{minimal_http, fullstack_notes, http_router_wasm_probe}` 属参考示例，不发布为 module；`http_router_wasm_probe` 是 vendored 第三方代码（§4.6）。
- 根参考 module `entropy-cloud/nop-moonbit` **不发布**：它 import 全部 I/O 依赖（moonback/postgres/rabbita/bundle/async/x），发布只会给消费者增加负担；保留为仓库内参考示例与端到端验证面。
- **这 10 个只是已验证首批，不是 nop 平台全部功能**。完整平台目标模块版图（元模型/序列化/VFS/IoC/ORM/BizModel/权限/规则/工作流/任务/批处理/流处理/文档格式/AI/工具链等 + 规划依赖）见 map §6；未立项者只列规划名、不发布。

### 4.3 版本与依赖规则

- **SemVer 2.0.0**（`module.md` / `package-manage-tour.md`）；当前（MoonBit < 1.0）**只能发布 `0.x.y`**：`PATCH` = 不改变公共 API 的修复；`MINOR` = 任何公共 API/语义变更（0.x 下允许破坏性，但需在 release notes 标明）；`MAJOR` 不用（`moon check` 接受 `version = "1.0.0"`，但 MoonBit 1.0 之前 `moon publish` 拒绝发布 `1.0.0` 及以上——`module.md`）。`[S]`
- 每个 module **独立版本、独立 bump**；不要求所有 module 同版。
- 依赖声明：已发布模块用 `moon add <module>@<version>` 写入 `moon.mod` 的 `import`（精确版本，MVS 解析）；升级版本用 `moon add -u <module>@<new-version>`（`--upgrade`）并记录 API 断代核对（`docs/lessons/03-mooncakes-coordinate-upgrade-api-break-check.md`）；`moon update` 不改写声明（见 §1.2）。**尚未发布的同工作区成员不能被 `moon add`**（实测 `moon add t/a` → `Module 't/a' not found in registry`，exit 255）→ 在依赖方 `moon.mod` **手写** `import { "entropy-cloud/nop-core@0.1.0", }`（以 `nop-eql` 依赖 `nop-core` 为例；版本号=成员 version，`moon work sync` 对齐）；工作区构建忽略 `@version` 用本地源码；成员首发后改用 `moon add -u`。`[V]`
- **发布时** `moon -C modules/nop-<component> publish` 的依赖版本号必须与 registry 中存在的版本对应（本地未发布的新版本需先发布依赖方）。
- 不发布前置未发布依赖；不引入 `path`/本地路径依赖到发布 module（`module.md`：新 `moon.mod` 格式已弃用本地 path 依赖，推荐 `moon.work`，而 `moon.work` 只在仓库内生效）。`[S]`
- 破坏性 API 迁移：新增版本 → 旧 module 若整体淘汰则 `moon deprecate entropy-cloud/nop-<old> --reason "use entropy-cloud/nop-<new>"`；不删版本、不覆盖发布。

### 4.4 元数据、许可证与打包内容

每个发布 module 的 `moon.mod` 必须填齐：

```moonbit
name = "entropy-cloud/nop-<component>"
version = "0.x.y"
readme = "README.mbt.md"
repository = "https://github.com/entropy-cloud/nop-moonbit"   // 模块所在仓库（含子目录时可注明路径）
license = "MIT"                   // SPDX；owner 已确认 MIT（2026-12-26），与仓库 LICENSE 一致
keywords = ["nop", "..."]
description = "一句话用途"
preferred_target = "wasm"         // 或 native，按 §4.1
supported_targets = "native+wasm" // 仅 I/O 模块按需写；纯算法模块省略（= 不限制）
```

- **许可证**：仓库采用 **MIT**（owner 2026-12-26 确认），根目录 `LICENSE` 已落盘，根 `moon.mod` 已写 `license = "MIT"`；各发布 module 的 `moon.mod` 同样写 `license = "MIT"`。`[V]`（仓库实测）
- 搬运/派生代码：来自 nop-entropy（Apache-2.0）的移植代码保留版权/许可声明；**vendored 第三方代码未核实许可证前不得进发布 module**（`http_router_wasm_probe/http_router.mbt` 来自语料 `http_router`，只作 probe 留在参考 module）。`[V]`
- 打包：在发布 module 目录执行 `moon package --list` 审阅（`_build/`、`.gitignore` 规则生效；`.moonignore` 若存在则替换同目录 `.gitignore`）；确认 `docs/`、`_tmp/`、`*.mbti`、测试大 fixture 均不在包内（或必要的小 fixture 保留）；必要时为 module 添加 `.moonignore`。
- README：module 根 `README.mbt.md`（含安装/导入片段），公开子包可加 `README.mbt.md`；mooncakes 页面展示 `README` 与 `moon.mod` 元数据。`[S]`

### 4.5 发布流程（CI 与人工门）

1. 本地/CI 门禁（无 `publish` 权限者也能跑）：
   - `moon check --deny-warn`（module 根 / 工作区）
   - `moon test --target all`：支持后端全绿；用 `-p <pkg>` 圈定包级验证范围，并在验证记录中登记 unsupported 计数；对声明 `native+wasm` 的 module 显式跑两目标
   - `moon fmt --check`、`age-docs`（`node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs`；`node tools/check-docs-garbled.mjs` 默认只是诊断（exit 0），要作硬门需加 `--blocking`——`.github/workflows/check.yml` 的 age-docs job 以 `--blocking` 运行该脚本，与 references/timeliness 同为硬门）
   - `moon package --list` 人工审阅
2. 版本号 bump 与 release notes；git tag 约定（多 module 单仓）：`<module-short>-v<version>`，如 `nop-core-v0.1.0`。`module-short` = module 名最后一段 = `modules/<dir>` 目录名（`modules/nop-core` ↔ `nop-core-v…`）；根 `nop-moonbit` 不在发布 tag 空间内。新增的发布 workflow 必须实现：对解析不到成员的 tag 显式失败，并校验 tag 版本与成员 `moon.mod` 的 version 一致。
3. 发布（仅在 CI 中、仅在 tag 时、仅有 token 的 job）：publish job 先 `moon work sync` 并以 `git diff --exit-code` 断言 pin 一致（不一致即 fail），随后 `moon -C modules/nop-<component> publish --dry-run` → `moon -C modules/nop-<component> publish`。
4. 发布后：`moon view entropy-cloud/nop-<component>@<version> --versions` 复核；出问题按 §4.3 发新 PATCH 或 MINOR，必要时 `moon deprecate`。
5. 未定型前的选项：`moon.pkg` 的 `experimental = true` 标记（消费者需 `options("allow-experimental-packages": true)`）；或 `moon.mod` 的 `private = true`（受限可见性，registry 权限检查通过才可见）。默认公开发布。`[S]`
6. 人工纪律：tag 只打在主 CI（`check.yml`）全绿的 commit 上；publish job 自身以 check + sync/pin + dry-run 守门，test 矩阵由 §4.5 第 1 条在主 CI 承载，不重复进 publish job。

**CI 认证（必须）**：`moon login` 把 API token 写入 `~/.moon/credentials.json`（`moon login` 无 token 参数）；`moon publish` 与 `--dry-run` 都要求已登录（未登录实测 `Registry login is required; run moon login`，exit 255）。CI：凭据 JSON 存 GitHub Actions secret（如 `MOON_CREDENTIALS`），publish job 写入 `~/.moon/credentials.json`（`chmod 600`）后执行 `moon -C modules/nop-<component> publish`；`--dry-run` 也在有凭据 job，PR 门禁不跑 publish。当前 `.github/workflows/check.yml` 承载 check、fmt、test、package 清单与 age-docs 硬门（push main / PR 触发）；`.github/workflows/publish.yml` 为发布 workflow，仅由发布 tag（`nop-*-v*`）触发，sync/pin 守门 + `moon check --deny-warn --target all` + 凭据落盘 + dry-run + publish 同 job 顺序执行。

### 4.6 示例、原型与参考 module 的管理

- `examples/prototypes/*`（7 个验证原型）与 `examples/web/*`（6 个示例目录，内含 8 个包——`fullstack_notes/` 下有 `browser`、`notes`、`server` 三个包）留在根参考 module `entropy-cloud/nop-moonbit`，**不单独发布**；待某个原型按 §4.1 准则被提升（port 到 `modules/nop-<component>`、补 README/许可证/测试/API 稳定）后才发布。
- 根 `moon.mod` 的 `import` 列表只服务参考/示例；不为它发版本。
- `examples/registry/` 是嵌套独立 module（有自己 `moon.mod`）的隔离先例：它演示「独立 module 可嵌套在仓库中」，但**不是** workspace 成员（`moon check`/`moon build` 会跳过嵌套 module；**`moon package` 的归档 walk 仍会纳入它**——本机实测根 module `moon package --list` 含嵌套 `modules/a/` 文件）；新 module 一律走 `moon.work` 成员或独立仓库，不再用嵌套 module 作隔离。根参考 module 不发布；若为任何原因打包它（或发布），需先加根 `.moonignore` 排除 `modules/`、`examples/registry/`、`docs/`、`tools/`——注意同目录的 `.moonignore` **会替代** `.gitignore`（不合并），所以必须同时带上原 `.gitignore` 里的 `_tmp/`、`tmp/`、`target/`、`*.mbti`，并用 `moon package --list` 逐项核对。`[V]`

## 5. GitHub 仓库组织

### 5.1 推荐：单仓 `nop-moonbit`（monorepo + `moon.work`）

**结论：起步用一个 GitHub 仓库 `entropy-cloud/nop-moonbit`，不拆多个仓库。**

理由：
1. 本仓库已有完整知识资产（`docs/`：调研、指南、roadmap、计划、日志、证据）与治理流程；拆分会割裂文档与代码。`[V]`
2. `moon.work` 让「单仓多 module、独立版本/发布」成立——`moonbit-community/rabbita` 同仓发布至少 4 个 module（`rabbita`/`warren`/`rui`/`Yoorkin/shiki`）并含文档/示例等成员。`[V]`
3. nop 的 MoonBit 工作处于早期：API 边界还在收敛（见 W1–W10 的裁决与重开条件）；过早拆仓放大版本联动/跨仓 PR/标签同步成本。`[U]`

**目标布局**（迁移步骤见 §5.4，共 7 步）：

```
entropy-cloud/nop-moonbit/             # 仓库根
├── moon.work                          # members = [".", "modules/nop-core", ...]（根参考 module 也纳入）
├── moon.mod                           # 根参考 module：entropy-cloud/nop-moonbit（不发布）
├── moon.pkg, src/lib, cmd/main        # 现状保留（参考/演示）
├── examples/                          # 原型与 web 示例（不发布；含 examples/registry 嵌套 module）
├── modules/                           # 可发布 module（每个一个独立 module 目录）
│   ├── nop-core/
│   │   ├── moon.mod                   # name = "entropy-cloud/nop-core"; source = "src"
│   │   ├── src/value/{moon.pkg, value_numeric.mbt, contract.mbt, *_test.mbt ...}
│   │   ├── src/error/{moon.pkg, error_model.mbt, ...}
│   │   └── README.mbt.md
│   ├── nop-eql/                       # name = "entropy-cloud/nop-eql"；根包 src/ 单包
│   └── ...                            # 其余 module 与包见 nop-moonbit-module-map.md
├── docs/  tools/  .github/
└── README.mbt.md
```

- 目录名与 module 名最后一段**保持一致**：`modules/nop-core/` ↔ `entropy-cloud/nop-core`（tag `nop-core-v…` 与 CI 目标解析直接由名字得到）；工具链本身不强制（`moon.mod` 的 `name` 才是身份），本仓库按此约定。
- 把根参考 module 纳入 workspace：`moon.work` members 加 `"."`（本机实测支持），或把根内容整体移到 `examples/`/`reference/` 子目录（也可；**推荐保留根 module + `"."`**，改动小、文档链接不动）。`[V]`
- 发布时在成员目录 `moon -C modules/nop-core publish`，不在根目录 publish。`[S]`

### 5.2 不推荐的方案（列出备选与否决理由）

| 方案 | 否决/暂缓理由 |
| --- | --- |
| 全部放根 module `entropy-cloud/nop-moonbit` 直接发布 | 根 `moon.mod` import 全部 I/O/展示依赖（6 个），纯算法消费者会被迫拉全套；且与 `examples/` 共用同一版本号。`[V]` |
| 每个 package 一个 module（过度拆分） | 多包大 module 常见（约 690 个 ≥5 包条目）；过度拆分让依赖/版本/发布成本爆炸，违背 §4.1 第 4 条 |
| 立即拆成多 GitHub 仓库（每 module 一仓） | 现阶段 API 未稳定、贡献者少、文档一起维护；等 §5.3 的条件出现再拆 |
| 每 module 独立仓库但共用 entropy-cloud 命名空间 | 未来可选（moonbitstack 模式）；namespace 由 mooncakes 账号 `entropy-cloud` 持有，与 GitHub 仓库数无关，可后续迁移（§5.3） |

### 5.3 何时才拆出独立仓库

满足任一条再拆（否则留 monorepo）：
- 某 module 出现**独立的外部维护团队**或需要独立的 GitHub 权限/治理；
- 许可证或合规边界不同；
- 仓库体量/CI 时长已成为瓶颈（单仓构建拖垮 PR 反馈）；
- 某 module 成为**与 nop 无强绑定**的通用库，需要独立品牌/仓库（例：通用 GraphQL schema parser 可独立为 `entropy-cloud/nop-graphql-schema` 仓）。

拆仓时保持：module 名不变（`entropy-cloud/nop-<component>`，命名空间 `entropy-cloud` 不变，由原账号/CI token 发布）；`moon.mod` 的 `repository` 更新为新仓 URL；若有工作区引用改为版本依赖；在旧仓 README 留指针。

### 5.4 从现状到目标布局的迁移步骤（首次发布前完成）

1. owner 确认许可证 → 仓库加 `LICENSE` 与发布 module 的 `license` 字段（§4.4）。
2. 选定首批发布 module（建议 `entropy-cloud/nop-core` 先；§4.2）。
3. 新建 `modules/nop-<component>/`：`moon.mod`（§4.4 元数据）+ `source = "src"` + `src/` 包；把原型提升为正式包（补 README、INV 注释、单元测试）；`git mv` 保持历史。
4. 在仓库根 `moon.work` 写 members（`"."` + `modules/nop-<component>`…）；`moon check --target all` + `moon test --target all` 根级验证；更新示例 import（`entropy-cloud/nop-core` 等）。
5. 依赖：外部 registry 依赖用 `moon add <module>@<version>`；未发布的同工作区成员依赖在依赖方 `moon.mod` 手写 `import { "entropy-cloud/nop-<component>@0.1.0", }`（不能用 `moon add`，会报 not found in registry）；`moon work sync` 对齐成员版本后 `moon check --target all`；审阅 `moon package --list`。
6. 加 CI：workspace check/test 每 PR；tag 触发 `moon -C modules/nop-<component> publish --dry-run` + `publish`。
7. 首个 tag 发布；随后把 `docs/moonbit-guide/index.md` 与相关文档的"原型"表述更新为"已发布 module"。

## 6. 检查清单（新增/修改发布代码时逐项核对）

- [ ] module 名 `entropy-cloud/nop-<kebab-case>`，以 `nop-` 为产品前缀且不重复 `nop-`/`entropy-cloud-`；module 拆分符合 §4.1 三条准则并对照 `nop-moonbit-module-map.md`
- [ ] 发布 module 目录有 `moon.mod`（元数据齐全：name/version/readme/repository/license/keywords/description/preferred_target）、`README.mbt.md`
- [ ] package 目录 `lower_snake_case`，无 `-`/大写/通用名；私有实现放 `internal/`
- [ ] 包在 `source = "src"` 下，import 用完整 module 路径；无跨 module 循环依赖
- [ ] `supported_targets`/`experimental`/`private` 标记正确；无未核实许可证的第三方代码
- [ ] 版本号 `0.x.y`、bump 符合 §4.3；`moon work sync` 已对齐；未涉及修改已发布版本
- [ ] `moon check --deny-warn`；支持后端 `moon test`（`-p` 包级或全量口径对齐）；`moon fmt --check`；doc gates 通过
- [ ] 供包外消费者使用的 trait impl 写 `pub impl`：非 `pub` 的 trait impl 是包私有实现，包外消费者不能把该类型当该 trait 用（`moon info` 的 mbti 也不含它；WI18 `nop-postgres` codec 实证）
- [ ] `moon package --list` 无 `_build/`、`_tmp/`、`*.mbti`、大 fixture、密钥
- [ ] 发布流程只走 CI（`--dry-run` → `publish`），tag 命名 `<module-short>-v<version>`；发布 job 从 secret 落 `~/.moon/credentials.json`；tag 能映射到成员且版本一致

## 7. 未决点（需 owner 人类决定 / 后续验证）

| 项 | 现状 | 需要的决定/验证 |
| --- | --- | --- |
| mooncakes 用户名 | 已注册 `entropy-cloud`（2026-12-24） | 已解决；本机 `moon whoami` 为 Not logged in，发布前维护者 `moon login`（`~/.moon/credentials.json`）或 CI 凭据 |
| GitHub 仓库与 remote | 本地 checkout 无 git remote；`entropy-cloud/nop-moonbit` 当前 404（未创建）；`entropy-cloud` 是 User 账号 | owner 建仓、配 remote、推 main；若要组织级权限/团队治理，需把 `entropy-cloud` 升级/转为 GitHub Organization（或改用其他 Org） |
| 许可证 | 仓库无 `LICENSE`；nop-entropy 为 Apache-2.0 | 已收口：owner 确认 MIT，`LICENSE` + `license = "MIT"` 已落盘（2026-12-26） |
| 首批发布 module 清单 | **已定稿**：10 个 module 见 `nop-moonbit-module-map.md` §2（`entropy-cloud/nop-core` 先行） | 按模块地图波次提升；`nop-xlang` 发布前先定值谱系（map §4） |
| 拆仓时机 | 单仓起步 | 出现 §5.3 任一条件时评估 |
| `moon.work` 成员发布行为（本地依赖版本解析） | 文档声明 workspace 忽略 `@version`；`moon publish` 以当前 `moon.mod` 版本为准 | 首次 dry-run 时实测：依赖方与本地成员版本一致性要求（`moon work sync` 先行） |

## 8. 证据索引

- 官方文档：`~/ai/moonbit/official/moonbit-docs/next/toolchain/moon/` 下 module.md（字段/import/`.moonignore`）、package.md（包配置/`experimental`/`#cfg`）、workspace.md（`moon.work`/`moon work sync`）、package-manage-tour.md（SemVer/MVS/发布元数据）；`~/ai/moonbit/official/moonbit-docs/next/language/packages.md`（包模型/别名/internal）。
- 本机工具链实测：`moon 0.1.20261207 / moonc 1.0.0-rc2`；`moon publish --help`（`--dry-run`、`private`）；`moon view entropy-cloud` 可查（暂无已发布 module）；`/tmp` 探针（hyphen 包目录默认别名失败；`moon.work` 成员含 `"."` 成立；未发布 workspace 成员 `moon add` 报 not found、手写 `import` 可构建）。
- 语料统计与实例（`~/ai/moonbit`，2026-12-24 快照）：2,791 个唯一 module 名、约 690 个条目有 ≥5 个自有包；`moonbitstack/moongql`（55 包、`source = "src"`）、`moonbitstack/moonorm`（47）、`moonbitstack/moonhttp`（35）、`moonbitlang/async`（33）、`moonbit-community/rabbita`（23；仓库 `moon.work` members：`rabbita`/`warren`/`rui`/`utils/shiki`（module `Yoorkin/shiki`）/`doc`/`examples/*`/`e2e/apps/*`/`website/*`）、`moonbit-community/postgres`（11；仓库 `postgres.mbt`，顶层 `client`/`pgpool`/`protocol` + 子包）。
- 本仓库现状：根 `moon.work`（members `[".", "modules/nop-core", "modules/nop-eql", "modules/nop-delta", "modules/nop-state-machine", "modules/nop-mqtt-codec", "modules/nop-graphql-schema", "modules/nop-xlang", "modules/nop-timeseries-query", "modules/nop-graphql-exec", "modules/nop-postgres"]`，11 成员）；根 `moon.mod`（`entropy-cloud/nop-moonbit` 0.1.0、`preferred_target = "wasm"`、11 个 import（6 外部 + 5 成员）、`repository = ""` 为空、`license = "MIT"`）；首批 10 个发布 module 已全部提升（`entropy-cloud/nop-{core,eql,delta,state-machine,mqtt-codec,graphql-schema,xlang,timeseries-query,graphql-exec,postgres}` 0.1.0、`source = "src"`、`license = "MIT"`；`nop-graphql-exec`/`nop-postgres` `supported_targets = "native+wasm"` 落 `src/moon.pkg`，其余四后端；包级计数与四后端基线见 `docs/analysis/2026-12-27-nop-first-batch-release-readiness.md`）；`git remote` 为空（未配 remote）；`.gitignore`（`_build/`、`.mooncakes/`、`_tmp/`、`*.mbti`）；`examples/registry/` 嵌套 module；`docs/moonbit-guide/03-engineering/publishing.md`（发布命令先例，未实际发布）。
- 关联交付：`docs/moonbit-guide/08-web-frameworks/11-closeout.md` §4（重开条件/残留）、`docs/analysis/2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md`（价值与阶段）、`docs/lessons/03-mooncakes-coordinate-upgrade-api-break-check.md`（依赖升级断代核对）。
