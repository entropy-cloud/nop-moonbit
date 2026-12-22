# Development Log - 2026-12-23

### 2026-12-23

- User decision: 启动「移植难点」roadmap——为 nop 平台、nop-chaos-flux、nop-app-erp、nop-app-iot 移植到 MoonBit 建立逐难点的调研/方案/原型文档集（35 个 WI，M1–M7）。
- AI decision: 文档根定为 `docs/moonbit-guide/07-porting-difficulties/`，骨架按「一个 index 唯一入口 + 一个固定模板 + 四个项目子目录 README」组织：index 负责路由与全量状态聚合（35 个 WI→交付物映射表），README 只做项目内清单，不复制状态。
- AI decision: `template.md` 采用 roadmap「Difficulty Doc Template」的八节固定结构，头部保留「源项目 · 影响面 · 证据 · 状态」四行元信息；每节补充填写指引（写什么、什么算完成），让 WI2 起的盘点/方案写作可以机械复制。
- AI decision: 状态图例四档（⏳ 计划中 / 🚧 调研 / 📐 方案 / ✅ 原型已验证）与证据等级三档（`[V]` 本仓库实测 / `[S]` 官方文档·源码 / `[U]` 未验证）沿用 `moonbit-guide` 主索引既有惯例，不另起一套。
- AI decision: 尚不存在的 WI 交付物（WI6–WI25 难点文档、`examples/prototypes/`）在表格中以代码路径占位、不加 markdown 链接，避免悬空引用打挂 `check-doc-references`；WI 文档落盘时再改为实链。
- Bookkeeping: `docs/moonbit-guide/index.md` §1 任务路由与 §2 目录树已登记 `07-porting-difficulties/`（🚧，与主索引图例一致）。WI1 骨架待验收后由 coordinator 勾选 roadmap。
- Verification: `moon check --deny-warn` exit 0；`check-doc-references` / `check-doc-timeliness` / `check-docs-garbled` exit 0。
