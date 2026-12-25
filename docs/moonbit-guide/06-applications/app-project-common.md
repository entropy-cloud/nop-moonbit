# 应用项目共性：AGE、Nop 开发闭环与实战铁律

> 何时读我：要在一个大型 Nop 应用项目（ERP/IoT/类似项目）里工作或移植，想先知道“通用规则 + 真实返工教训”时。
> 证据：`~/app/nop-entropy/docs-for-ai/00-start-here/{application-project-defaults,application-project-pitfalls-backend,application-project-pitfalls-frontend}.md`、`~/app/nop-app-erp/AGENTS.md`、`~/app/nop-app-iot/AGENTS.md`。`[S]` 官方文档。

## 1. 两个应用项目的共性

| 维度 | nop-app-erp | nop-app-iot |
| --- | --- | --- |
| 基础平台 | Nop 2.0 | Nop 2.0 |
| 宿主 | Quarkus | Quarkus |
| 工作流 | AGE（文档唯一事实来源） | AGE |
| 模块结构 | 每域 Maven 工程 + 标准 Nop 分层 | 同 |
| 前端 | AMIS/Flux | AMIS/Flux |
| 数据库 | 关系库（见项目配置） | PostgreSQL + 时序库 |
| 验证 | 156 reactor 模块 / 3,789 测试 | Maven + Playwright + Flux 门禁 |
| 文档树 | `docs/{context,design,architecture,backlog,plans,audits,logs,...}` | 同 |

结论：**大型 Nop 应用 = 平台能力 + 标准分层 + 模型驱动 + AGE 文档纪律**，业务代码只占其中一部分。

## 2. AGE 文档纪律（应用项目默认）

`application-project-defaults.md` 的规则 `[S]`：

- `docs-for-ai/` 负责所有 Nop 应用项目通用的平台使用规则；应用本地文档负责该应用自己的业务事实、计划、日志、验证命令。
- 不要把某个应用的业务 baseline 上移到平台文档；也不要在每个应用重复维护通用 Nop 规则，本地引用即可。
- 默认决策顺序：本地 requirement/design/architecture/backlog/plan → `docs-for-ai/` → 改源模型/Delta/保留层 → 最后才写 Java → 更新 owner docs 与日志。
- 常见反模式：本地复制平台规范、业务 baseline 写进平台文档、从原型直接写代码、因为“外部应用”就改平台源码、在稳定设计文档里维护实施状态。

## 3. 开发闭环

1. 读本地 owner docs 确认业务语义。
2. 用 `~/app/nop-entropy/docs-for-ai/INDEX.md` 路由到平台 guide/runbook。
3. 改源模型、Delta、保留层页面、BizModel 或 Processor。
4. 跑本地定义的验证命令。
5. 更新本地日志与 owner docs。
6. 只有通用规则被澄清时才回补 `docs-for-ai/`。

## 4. 后端铁律（源自 nop-app-erp 真实返工，摘要）

`application-project-pitfalls-backend.md` 的根源判断很值得记住：**模型驱动架构把“省略”静默化**——缺标注→平台猜默认、缺注册→不可达、缺声明→不检查、缺写点→死状态、缺重验→伪事实。所有规则都是为了“在静默处制造显式信号”。

10 条铁律（原文摘要）`[S]`：

1. `_` 前缀 / `_gen/` / `__XGEN_FORCE_OVERRIDE__` 产物永不手改。
2. 新实体建模即补 tagSet 五件套：`disp` / `clock` / `var` / 主键 seq 策略 / `parent`。
3. 主键/命名选型前通读平台 ORM 强制规则（如 BIGINT 主键 `stdDataType="string"`）。
4. 权限按 enforcement=ON 假设工作：xbiz `<auth permissions>`、FNPT 权限点、菜单 roles、角色种子四层补齐。
5. 跨层删除字段/契约前，生产侧和消费侧都要 grep。
6. VFS delta 覆盖平台 beans 必带 `x:extends="super"`。
7. “代码没变测试变红”先查兄弟仓 SNAPSHOT。
8. 快照禁止内嵌日历派生字面值。
9. Plan completed = 内部一致 + 独立子代理 fresh-session closure audit。
10. 文档事实断言（“零 X / 计数 N”）引用前必须实仓重验，计数指针化到权威源。

## 5. 前端铁律（摘要）

`application-project-pitfalls-frontend.md` `[S]`：

1. `_gen/` 生成视图永不手改，用 bounded-merge 覆盖。
2. 页面取数优先平台声明式范式，不手写 GraphQL 字符串。
3. 范式迁移必须同步扫全部消费端（E2E 等待谓词、渲染器 key 契约、打包配置、视觉基线）。
4. 核心 UI 库锁单实例（`pnpm.overrides`），用 realpath 验证。
5. 触及 `*.view.xml` / `*.page.yaml` 时验证必须含页面模型校验组。
6. 快照/像素基线禁止日历派生字面值与跨月漂移。

## 6. 对 MoonBit 项目的启示

| Nop 实践 | MoonBit 对应 |
| --- | --- |
| 生成物永不手改 | 代码生成产物与源分离（MoonBit codegen） |
| 模型是真相源 | `moon.mod`/schema struct，而不是散文 |
| 显式信号对抗静默 | 编译期穷尽 match、`--deny-warn`、类型系统 |
| 独立 closure audit | 独立子代理审计 |
| 计数指针化 | 单一 owner 文档 + 引用，不复制数字 |
| 快照不许日历字面值 | 测试确定性 |
| 权限四层 | 显式检查函数 + 路由表 |
| 单实例依赖 | `moon tree` 检查依赖解析 |

## 7. 证据

- `~/app/nop-entropy/docs-for-ai/00-start-here/application-project-defaults.md`
- `~/app/nop-entropy/docs-for-ai/00-start-here/application-project-pitfalls-backend.md`
- `~/app/nop-entropy/docs-for-ai/00-start-here/application-project-pitfalls-frontend.md`
- `~/app/nop-app-erp/AGENTS.md`、`~/app/nop-app-iot/AGENTS.md`
- 应用全景：`erp-landscape.md`、`iot-landscape.md`
