# Development Log - 2026-12-23

### 2026-12-23

- User decision: 启动「移植难点」roadmap——为 nop 平台、nop-chaos-flux、nop-app-erp、nop-app-iot 移植到 MoonBit 建立逐难点的调研/方案/原型文档集（35 个 WI，M1–M7）。
- AI decision: 文档根定为 `docs/moonbit-guide/07-porting-difficulties/`，骨架按「一个 index 唯一入口 + 一个固定模板 + 四个项目子目录 README」组织：index 负责路由与全量状态聚合（35 个 WI→交付物映射表），README 只做项目内清单，不复制状态。
- AI decision: `template.md` 采用 roadmap「Difficulty Doc Template」的八节固定结构，头部保留「源项目 · 影响面 · 证据 · 状态」四行元信息；每节补充填写指引（写什么、什么算完成），让 WI2 起的盘点/方案写作可以机械复制。
- AI decision: 状态图例四档（⏳ 计划中 / 🚧 调研 / 📐 方案 / ✅ 原型已验证）与证据等级三档（`[V]` 本仓库实测 / `[S]` 官方文档·源码 / `[U]` 未验证）沿用 `moonbit-guide` 主索引既有惯例，不另起一套。
- AI decision: 尚不存在的 WI 交付物（WI6–WI25 难点文档、`examples/prototypes/`）在表格中以代码路径占位、不加 markdown 链接，避免悬空引用打挂 `check-doc-references`；WI 文档落盘时再改为实链。
- Bookkeeping: `docs/moonbit-guide/index.md` §1 任务路由与 §2 目录树已登记 `07-porting-difficulties/`（🚧，与主索引图例一致）。WI1 骨架待验收后由 coordinator 勾选 roadmap。
- Verification: `moon check --deny-warn` exit 0；`check-doc-references` / `check-doc-timeliness` / `check-docs-garbled` exit 0。

### WI2 nop-platform 盘点

- WI2 完成 nop-platform 移植难点盘点（[00-inventory.md](../../moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md)）：共 10 项难点（7 项 roadmap 已知 + 3 项新发现待立项）。严重度分布：高 ×5（error model、无反射、值与数值、并发事务、持久化），中 ×4（语言前端、序列化资源、依赖缓存、Office 格式栈），低 ×1（ThreadLocal 上下文）。全部难点均附 `~/app/nop-entropy` 只读取证的绝对路径与关键类名（未引用 `_tmp/` 副本），并附 5 条证据抽查记录。
- 关键发现：① 反射层（`nop-core/reflect` 的 `IClassModel` 体系）是序列化/IoC/ORM 实体访问的共同地基，其替代范式（静态注册 vs 元描述驱动）会约束 D2/D5/D7 三个难点的 API 形状，应在 WI7 尽早锁定；② MoonBit 十进制库与 Java `BigDecimal` 的逐操作语义对齐是数值难点的最大未决风险，建议差分测试先行。
- 状态同步：`nop-platform/README.md` WI2 行改实链 🚧 并新增「待立项候选」小节；`07-porting-difficulties/index.md` §3 WI2 行 ⏳→🚧 加实链（roadmap 勾选由 coordinator 验收后执行）。

### WI3 nop-chaos-flux 盘点

- WI3 完成 nop-chaos-flux 移植难点盘点（[00-inventory.md](../../moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md)）：共 7 项难点（5 项 roadmap 已知 + 2 项新发现待立项）。严重度分布：高 ×4（kernel/UI 分层与 wasm 互操作、zustand 状态模型、TS 类型系统映射、表达式编译器与差分测试），中 ×3（测试迁移、动态值 ValueAdapter、globalThis 全局注册表）。全部难点均附 flux 语料仓库（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`，只读）的绝对路径与关键导出名，未引用 `_tmp/`/`tests/e2e/artifacts/`/`dist/`/`node_modules/` 副本，并附 5 条证据抽查记录。
- 关键发现：① `flux-core` 全目录零 `from 'react'`（kernel 无 UI 依赖），但契约层（renderer-definition/prop-contracts/capability-contract-drift）类型面大，wasm ABI 定型后难返工，应在 WI13 最先锁定；② `flux-runtime/src/scope-store.ts` 把写观察者注册表挂 `globalThis`（`__NOP_FLUX_STORE_WRITE_REGISTRY__`）以支撑宿主多模块副本共享——MoonBit/wasm 无等价宿主全局单例，需显式注入（新发现 N2）。
- 状态同步：`nop-chaos-flux/README.md` WI3 行改实链 🚧 并新增「待立项候选」小节；`07-porting-difficulties/index.md` §3 WI3 行 ⏳→🚧 加实链（roadmap 勾选由 coordinator 验收后执行）。
