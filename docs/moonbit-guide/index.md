# moonbit-guide 索引

> 这是 `docs/moonbit-guide/` 的唯一入口。文档按主题分目录，本文件负责四种路由：**任务 → 主题 → 关键词 → 阅读路径**。
> 状态图例：✅ 已完成 · 🚧 编写中 · ⏳ 计划中（见 `docs/roadmaps/moonbit-guide-roadmap.md`）

## 0. 60 秒用法

- 有具体任务：查 §1「按任务路由」。
- 想按主题浏览：查 §2「目录」。
- 已经知道关键词（如 `lexscan`、`extend`、`raise`、`native-stub`）：查 §4「关键词」。
- 第一次让 AI 接手这个仓库：按 §5「阅读路径」走。
- 每条“必须/禁止”结论的证据等级：`[V]` 本仓库实测 · `[S]` 官方文档/源码 · `[U]` 未验证。

## 1. 按任务路由

| 我要… | 读这个 |
| --- | --- |
| 第一次了解 MoonBit / 这套指南 | [00-introduction.md](00-introduction.md) ✅ |
| 写一个解析器（JSON/DSL/配置文件） | [01-parsing/parser-landscape.md](01-parsing/parser-landscape.md) ✅ |
| 写第一个解析器（可运行端到端样例） | [01-parsing/parser-walkthrough.md](01-parsing/parser-walkthrough.md) ✅ |
| 决定手写 RD / moonyacc / tree-sitter / 增量 CST | [01-parsing/parser-landscape.md](01-parsing/parser-landscape.md) ✅ |
| 移植 XLang（nop-xlang / flux-xlang） | [01-parsing/xlang-porting.md](01-parsing/xlang-porting.md) ✅ |
| 建 CST、错误恢复、增量重解析 | [01-parsing/cst-and-incremental.md](01-parsing/cst-and-incremental.md) ✅ |
| 用 moonlex / moonyacc | [01-parsing/parser-generators.md](01-parsing/parser-generators.md) ✅ |
| 写解释器 / 字节码 VM | [01-parsing/vm-and-interpreter.md](01-parsing/vm-and-interpreter.md) ✅ |
| 移植 Delta 结构合并 | [01-parsing/delta-merge.md](01-parsing/delta-merge.md) ✅ |
| 定义类型、枚举、模式匹配 | [02-language/types-and-patterns.md](02-language/types-and-patterns.md) ✅ |
| 处理错误、`raise`、`suberror`、`noraise` | [02-language/errors-and-effects.md](02-language/errors-and-effects.md) ✅ |
| 写 trait / 泛型 / 控制可见性 | [02-language/generics-traits-visibility.md](02-language/generics-traits-visibility.md) ✅ |
| 搞清 `mut`、视图、集合语义 | [02-language/mutability-views-collections.md](02-language/mutability-views-collections.md) ✅ |
| 处理 String/Bytes/JSON/XML | [02-language/strings-bytes-json-xml.md](02-language/strings-bytes-json-xml.md) ✅ |
| 组织包、写 moon.mod / moon.pkg | [03-engineering/packages-and-build.md](03-engineering/packages-and-build.md) ✅ |
| 写测试（黑盒/白盒/快照/属性/文档测试） | [03-engineering/testing.md](03-engineering/testing.md) ✅ |
| 做 FFI、选后端、导出 wasm | [03-engineering/ffi-and-backends.md](03-engineering/ffi-and-backends.md) ✅ |
| 写 async / 并发代码 | [03-engineering/async-and-concurrency.md](03-engineering/async-and-concurrency.md) ✅ |
| 优化性能、跑 benchmark、看 profile | [03-engineering/performance.md](03-engineering/performance.md) ✅ |
| 调试编译错误 / 运行期 panic | [03-engineering/debugging.md](03-engineering/debugging.md) ✅ |
| 打包、发布到 mooncakes.io | [03-engineering/publishing.md](03-engineering/publishing.md) ✅ |
| 把 Java/Spring 代码映射到 MoonBit | [04-porting/java-to-moonbit.md](04-porting/java-to-moonbit.md) ✅ |
| 把 TS/React 代码映射到 MoonBit | [04-porting/ts-react-to-moonbit.md](04-porting/ts-react-to-moonbit.md) ✅ |
| 看 nop-xlang / flux kernel 的具体映射 | [04-porting/nop-xlang-flux-mapping.md](04-porting/nop-xlang-flux-mapping.md) ✅ |
| 做 nop 平台 / flux / ERP / IoT 的移植难点调研与方案 | [07-porting-difficulties/index.md](07-porting-difficulties/index.md) 🚧 |
| 调研 MoonBit Web/服务框架生态、做 HTTP/数据库/GraphQL 服务方案 | [08-web-frameworks/00-index.md](08-web-frameworks/00-index.md) 🚧 |

## 2. 目录

```
docs/moonbit-guide/
├── index.md                          ← 你在这里
├── 00-introduction.md                ✅ MoonBit 使用介绍（移植视角）
├── 01-parsing/                       解析与语言实现
│   ├── parser-landscape.md           ✅ JSON/XML/tree-sitter/增量/生成器全景
│   ├── parser-walkthrough.md         ✅ 端到端可运行样例（算术表达式 RD）
│   ├── xlang-porting.md              ✅ XLang 移植分析
│   ├── cst-and-incremental.md        ✅ CST、错误恢复、增量解析
│   ├── parser-generators.md          ✅ moonlex / moonyacc
│   ├── vm-and-interpreter.md         ✅ Executable 层次 → enum VM
│   └── delta-merge.md                ✅ Delta 结构合并
├── 02-language/                      语言与类型系统
│   ├── types-and-patterns.md         ✅
│   ├── errors-and-effects.md         ✅
│   ├── generics-traits-visibility.md ✅
│   ├── mutability-views-collections.md ✅
│   └── strings-bytes-json-xml.md     ✅
├── 03-engineering/                   工程与工具链
│   ├── packages-and-build.md         ✅
│   ├── testing.md                   ✅
│   ├── ffi-and-backends.md           ✅
│   ├── async-and-concurrency.md      ✅
│   ├── performance.md                ✅
│   ├── debugging.md                  ✅
│   └── publishing.md                 ✅
└── 04-porting/                       生态对标
    ├── java-to-moonbit.md            ✅
    ├── ts-react-to-moonbit.md        ✅
    └── nop-xlang-flux-mapping.md     ✅
└── 07-porting-difficulties/           移植难点文档集（🚧 骨架已建立）
    ├── index.md                      🚧 唯一入口：状态/证据图例、按项目路由、35 个 WI 映射
    ├── template.md                   🚧 难点文档八节固定模板
    └── nop-{platform,chaos-flux,app-erp,app-iot}/README.md 🚧 项目子目录入口
└── 08-web-frameworks/                 Web/服务框架调研与实现（🚧 调研中）
    ├── index.md                      🚧 唯一入口：状态图例、W1–W11 全量 WI 映射、复用资产指针
    └── 01-ecosystem-matrix.md        🚧 生态能力矩阵（API 形态 × 后端可用性 × 活跃度 × 证据）
```

## 3. 文档登记表

| 文档 | 主题 | 何时读 | 证据 |
| --- | --- | --- | --- |
| [00-introduction.md](00-introduction.md) | 总览、工具链、生态、移植心智模型 | 第一次进入 | [V]/[S] |
| [01-parsing/parser-landscape.md](01-parsing/parser-landscape.md) | 解析器实现的四条路线与选型 | 写/移植解析器 | [S] + 语料实测 |
| [01-parsing/parser-walkthrough.md](01-parsing/parser-walkthrough.md) | 算术表达式的 RD 解析器：词法→AST→求值（不是 JSON/XML/tree-sitter 实现） | 第一次写解析器 | [V] |
| [01-parsing/xlang-porting.md](01-parsing/xlang-porting.md) | XLang 分层移植顺序与方案 | 移植 XLang | [S] + 源码实测 |
| [01-parsing/cst-and-incremental.md](01-parsing/cst-and-incremental.md) | 绿色树、interner、事件流、错误恢复、增量 | 建 CST/编辑器 | [S] |
| [01-parsing/parser-generators.md](01-parsing/parser-generators.md) | moonlex/moonyacc 用法与取舍 | 用生成器 | [S] |
| [01-parsing/vm-and-interpreter.md](01-parsing/vm-and-interpreter.md) | 类层次 → enum + match、解释器循环、性能 | 移植 exec/VM | [S] |
| [01-parsing/delta-merge.md](01-parsing/delta-merge.md) | DeltaDiffer/Merger 算法与顺序规则 | 移植 delta | [S] |
| [02-language/types-and-patterns.md](02-language/types-and-patterns.md) | struct/enum/模式匹配/derive/整数宽度 | 写代码 | [S]/[V] |
| [02-language/errors-and-effects.md](02-language/errors-and-effects.md) | checked errors、raise/catch/try!/noraise、raise?、Java 对照 | 写错误处理 | [S]/[V] |
| [02-language/generics-traits-visibility.md](02-language/generics-traits-visibility.md) | 泛型约束、trait、extend、可见性 | 设计 API | [S]/[V] |
| [02-language/mutability-views-collections.md](02-language/mutability-views-collections.md) | `let mut`、`mut` 字段、视图、Array/Map | 处理数据 | [S]/[V] |
| [02-language/strings-bytes-json-xml.md](02-language/strings-bytes-json-xml.md) | UTF-16 String、Bytes、@json、XML | 文本/数据 | [S]/[V] |
| [03-engineering/packages-and-build.md](03-engineering/packages-and-build.md) | module/package/import/pkgtype/targets/依赖/后端 | 建项目 | [S]/[V] |
| [03-engineering/testing.md](03-engineering/testing.md) | 黑盒/白盒/快照/属性/文档测试/覆盖率/移植 | 写测试 | [S]/[V] |
| [03-engineering/ffi-and-backends.md](03-engineering/ffi-and-backends.md) | extern C/JS、native-stub、foreign_library、四后端 | 接宿主 | [S]/[V] |
| [03-engineering/async-and-concurrency.md](03-engineering/async-and-concurrency.md) | async/await-free、task group、取消、Java/TS 对照 | 写并发 | [S]/[V] |
| [03-engineering/performance.md](03-engineering/performance.md) | bench、profile、wasm-opt、数据结构选择 | 优化 | [S]/[V] |
| [03-engineering/debugging.md](03-engineering/debugging.md) | moon explain、moon ide、最小复现、错误码表 | 修错 | [S]/[V] |
| [03-engineering/publishing.md](03-engineering/publishing.md) | moon package/publish、版本、mooncakes | 发布 | [S]（发布未执行 `[U]`） |
| [04-porting/java-to-moonbit.md](04-porting/java-to-moonbit.md) | Java/Spring/Jackson/JDBC/JUnit → MoonBit | 从 nop 移植 | [S]/[V] |
| [04-porting/ts-react-to-moonbit.md](04-porting/ts-react-to-moonbit.md) | TS/Zustand/Vitest/pnpm → MoonBit、kernel+UI 分层 | 从 nop-chaos 移植 | [S]/[V] |
| [04-porting/nop-xlang-flux-mapping.md](04-porting/nop-xlang-flux-mapping.md) | nop-xlang 与 flux 的概念映射、共享 kernel | 两项目对照 | [S]/[V] |
| [07-porting-difficulties/index.md](07-porting-difficulties/index.md) | 移植难点文档集唯一入口：四项目路由 + 35 个 WI→交付物映射 | 做移植难点调研 | [S] |
| [07-porting-difficulties/template.md](07-porting-difficulties/template.md) | 每个难点文档的固定八节模板与填写指引 | 新建难点文档 | [S] |
| [07-porting-difficulties/nop-platform/README.md](07-porting-difficulties/nop-platform/README.md) | nop 平台难点（WI2、WI6–WI12）占位与状态 | 移植 nop 平台 | [U] |
| [07-porting-difficulties/nop-chaos-flux/README.md](07-porting-difficulties/nop-chaos-flux/README.md) | flux 难点（WI3、WI13–WI17）占位与状态 | 移植 flux | [U] |
| [07-porting-difficulties/nop-app-erp/README.md](07-porting-difficulties/nop-app-erp/README.md) | ERP 难点（WI4、WI18–WI21）占位与状态 | 移植 ERP | [U] |
| [07-porting-difficulties/nop-app-iot/README.md](07-porting-difficulties/nop-app-iot/README.md) | IoT 难点（WI5、WI22–WI25）占位与状态 | 移植 IoT | [U] |
| [08-web-frameworks/00-index.md](08-web-frameworks/00-index.md) | Web/服务框架文档集唯一入口：W1–W11 WI→交付物映射 + 复用资产指针 | 做 Web/服务框架调研 | [S] |
| [08-web-frameworks/01-ecosystem-matrix.md](08-web-frameworks/01-ecosystem-matrix.md) | 生态能力矩阵：async/http、moonback、http_router、postgres.mbt 等的 API 形态与后端可用性（语料实证） | 选服务骨架/数据访问组件 | [S]/[V] |

## 4. 关键词

| 关键词 | 文档 |
| --- | --- |
| `lexscan` / `lexmatch` / 正则字面量 | 01-parsing/parser-landscape.md |
| 递归下降 / lookahead / AST / 求值 | [parser-walkthrough.md](01-parsing/parser-walkthrough.md) |
| ANTLR / 递归下降 / LL(k) / LR(1) | [parser-landscape.md](01-parsing/parser-landscape.md), [parser-generators.md](01-parsing/parser-generators.md) |
| tree-sitter / 增量 / CST / 绿色树 | [parser-landscape.md](01-parsing/parser-landscape.md), [cst-and-incremental.md](01-parsing/cst-and-incremental.md) |
| `moonlex` / `moonyacc` | [parser-generators.md](01-parsing/parser-generators.md) |
| `raise` / `suberror` / `catch` / `noraise` / `try!` | [errors-and-effects.md](02-language/errors-and-effects.md) |
| `#derive` / `extend` / `pub(all)` / `internal` | [generics-traits-visibility.md](02-language/generics-traits-visibility.md) |
| `StringView` / `Bytes` / `to_owned` | [mutability-views-collections.md](02-language/mutability-views-collections.md) |
| `moon.mod` / `moon.pkg` / `pkgtype` / `supported_targets` | [packages-and-build.md](03-engineering/packages-and-build.md) |
| `_test.mbt` / `_wbtest.mbt` / `inspect` / `--update` | [testing.md](03-engineering/testing.md) |
| `extern "C"` / `extern "js"` / `native-stub` / `foreign_library` | [ffi-and-backends.md](03-engineering/ffi-and-backends.md) |
| `async` / `with_task_group` / `nocancel` | [async-and-concurrency.md](03-engineering/async-and-concurrency.md) |
| HTTP 服务 / moonback / http_router / WebSocket / TLS | [08-web-frameworks/00-index.md](08-web-frameworks/00-index.md), [01-ecosystem-matrix.md](08-web-frameworks/01-ecosystem-matrix.md) |
| PostgreSQL / pgpool / sqlite3 / wasm-gc 无 socket | [01-ecosystem-matrix.md](08-web-frameworks/01-ecosystem-matrix.md) |
| Spring / IoC / JDBC / Jackson / JUnit | [java-to-moonbit.md](04-porting/java-to-moonbit.md) |
| React / zustand / Vitest / pnpm | [ts-react-to-moonbit.md](04-porting/ts-react-to-moonbit.md) |

## 5. 阅读路径

- **AI 新会话第一次接手**：[00-introduction.md](00-introduction.md) → 本索引 → [docs/guides/moonbit-dev-guide.md](../guides/moonbit-dev-guide.md)（G1–G30）→ 任务相关专题。
- **移植 XLang**：[parser-landscape.md](01-parsing/parser-landscape.md) → [xlang-porting.md](01-parsing/xlang-porting.md) → [vm-and-interpreter.md](01-parsing/vm-and-interpreter.md) → [delta-merge.md](01-parsing/delta-merge.md) → [java-to-moonbit.md](04-porting/java-to-moonbit.md)。
- **移植 flux kernel**：[parser-landscape.md](01-parsing/parser-landscape.md) → [ts-react-to-moonbit.md](04-porting/ts-react-to-moonbit.md) → `02-language/*` → [testing.md](03-engineering/testing.md)。
- **写一个新的 MoonBit 库**：[packages-and-build.md](03-engineering/packages-and-build.md) → `02-language/*` → [testing.md](03-engineering/testing.md) → [publishing.md](03-engineering/publishing.md)。
- **调试一次失败**：[debugging.md](03-engineering/debugging.md) → [docs/guides/moonbit-dev-guide.md](../guides/moonbit-dev-guide.md) §10。


## 6. 维护规则

- 新增文档必须在 §2 目录、§3 登记表、§1/§4 路由中出现（三者缺一即视为索引不完整）。
- 一个主题只有一个 owner 文档；其它文档只链接，不复制正文。
- 删除/重命名文档时，同一改动内更新本索引与所有引用（`node tools/check-doc-references.mjs` 必须通过）。
- 状态只写在 §3 的“证据”列或目录树图例里，不写第二套状态表。
