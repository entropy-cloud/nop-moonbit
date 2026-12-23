---
status: active
mission: porting-difficulties
work-item: M2-WI7
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-0820-wi7-no-reflection-plan 无运行时反射：IoC/bean 模型/注解/xmeta → 显式 trait/registry

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M2-WI7（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D2，已盘点）、`docs/plans/porting-difficulties/2026-12-23-0810-wi6-error-model-plan.md`（已交付，方案文档先例）

## Current Baseline

- M1 已收口，WI6（error model，P0）已交付（commit `c582647`）：方案文档 + 四后端验证样例的先例已建立。
- 平台盘点 D2「no-reflection」严重度=高（P0 级）：Java 反射重度使用点在 `~/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/IClassModel.java` 一带（bean 模型、注解读取、xmeta/xmir 元模型）。
- `07-porting-difficulties/nop-platform/02-no-reflection.md` 尚不存在。
- MoonBit 基线：`moon check --deny-warn`、`moon test --target all` 全绿；语言能力参考 `docs/moonbit-guide/02-language/generics-traits-visibility.md`（trait/泛型）与 `03-engineering/packages-and-build.md`。
- 语料：`/Users/abc/app/nop-entropy`（只读；证据禁取 `_tmp/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) IoC bean 容器：按名/按类型查找、构造注入、注入点（`@Inject`、`InjectValue` 等真实注入面）→ 编译期构造的显式 registry；(b) 运行期类模型（`IClassModel`：属性读写、方法分派、注解查询）→ 显式 trait + 生成的 meta 表；(c) 注解（Java annotation）→ MoonBit 无注解语法下的等价承载（命名约定 / derive 宏 / 显式注册结构；真实面为 `IAnnotatedElement`/`IAnnotationSupport`/`AnnotationProxy`）；(d) xmeta/xmir 元模型与 bean 装配（双容器现实：`NopSpringBeanContainer`/`NopQuarkusBeanContainer` 适配差异）→ 数据驱动模型 + 解释/生成两路线；AOP 代理生成（`reflect/aop/AopCodeGenerator.java`、`nop-codegen/task/GenAopProxy.java`）与 `_gen/` 生成源、GraalVM `ReflectConfigGenerator.java` 反射注册面一并归类。
- P0 原型要求衔接：roadmap「分级标准」规定每个 P0/P1 难点必须有可运行原型**或明确说明为什么无法原型化**；M6 现有原型清单（WI26–WI32）不含反射原型——本 WI 以 §5 scratch 样例（[V]）作为最小可运行验证，§6 必须显式说明完整原型的归置（建议 coordinator 在 roadmap 增补原型 WI，或论证为何该难点的原型推迟到 IoC 容器方案定型后）。
- MoonBit 代码节给出推荐方案最小编译样例：在 `_tmp/no-reflection-scratch/` 独立 moon 包实跑 `moon check`/`moon test` 验证后标 [V]（scratch 不并入根 workspace，根绿在 scratch 后复跑）。
- 同步更新：`nop-platform/README.md`（WI7 行实链 + 状态）、`07-porting-difficulties/index.md`（WI7 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不改 roadmap 勾选（coordinator 验收后执行）。
- 不实现生产级 MoonBit IoC 容器（仅推荐方案 + 最小样例）。
- 不迁移任何调用方代码（语料只读）。
- 不处理 WI8+ 的其他平台难点。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D2 行）、`docs/moonbit-guide/02-language/generics-traits-visibility.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例；语言能力查既有 guide）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/no-reflection-scratch/`（gitignore，不入库，不并入根 workspace）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 反射面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的反射调用点，如 `IClassModel` 实现或 `getProperty` 分派处。）

- [x] Add: 取证：`IClassModel` 及其实现（属性/方法/注解模型）、注解面（`IAnnotatedElement`/`IAnnotationSupport`/`AnnotationProxy`）、IoC 容器装配（`IBeanContainer`/`BeanContainer` 与 `NopSpringBeanContainer`/`NopQuarkusBeanContainer` 适配，bean 定义 XML → 实例化路径）、注入面（`@Inject`、`InjectValue`、`BeanMethod`）、AOP 代理生成（`AopCodeGenerator.java`/`AopProxyHelper.java`；`GenAopProxy.java` 位于 `nop-codegen/task/`）、`_gen/` 生成源与 `ReflectConfigGenerator.java`（`nop-codegen/graalvm/`，GraalVM 反射注册）、xmeta 模型加载与增强（`enhancer/` 内为源生成 `StringBeanModelEnhancer`，非字节码织入——如实区分）。引用前 `ls`/`grep` 核验；禁取副本目录。
- [x] Add: 写 §1 问题、§2 约束与不变量（语义等价：按名查找与依赖注入顺序、属性路径求值、注解驱动的行为开关可保留；性能：热路径（属性读写）不可退化为字符串查找）、§3 候选方案 ≥3 个含否决理由（如：手写全量 meta trait / 宏 derive 生成 meta 表 / 外部 codegen 产 MoonBit 注册文件（对齐既有 biz-gen 思路）/ 数据驱动 runtime 解释；MoonBit 构造以 `docs/moonbit-guide/02-language/` 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（可行性/优雅/效率论证）。
- [x] Proof: 每个子问题 (a)–(d) 在 §3/§4 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的反射调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D2 一致；候选方案有否决理由。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `02-no-reflection.md`（§5、§6）, `_tmp/no-reflection-scratch/`, `nop-platform/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（显式 registry + trait 分派 + meta 表查询 + 内联测试）。在 `_tmp/no-reflection-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后样例与命令、输出摘要写入 §5 并标 [V]；某后端不支持则如实标注。根目录 `moon check --deny-warn` / `moon test --target all` 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行验收（如「registry 按名/按类型查找可单测」「缺失 bean 报错路径有测试」「属性读写路径与直接字段访问同构」），并按 P0 规则显式处理原型归置：M6 现有清单无反射原型——说明完整原型推迟理由（依赖 IoC 方案定型）或建议 roadmap 增补原型 WI；§5 scratch 样例为当前最小可运行验证。
- [x] Fix: `nop-platform/README.md` WI7 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI7 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI7 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi7-executor

## Draft Review Record

- dispatch review #review-20261223-wi7-no-reflection-1-8f3a5d02 to wi7-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi7-no-reflection-1-8f3a5d02
  - blocking ×1 已修复：WI26 链接为 WI6 复制残留（M6 无反射原型 WI）——改为「scratch 样例为最小可运行验证 + §6 按 P0 规则说明完整原型推迟理由/建议 roadmap 增补」。
  - P2 ×3 已采纳：符号名勘误（`IBeanContainer`/`IAnnotatedElement`/`InjectValue` 等，删除不存在的 `IComponentManager`/`IAnnotationManager`/`@Config`）；AOP 代理生成、`_gen/` 生成源、`ReflectConfigGenerator.java` 列为显式取证目标并澄清 enhancer 为源生成非字节码织入；(d) 补 Spring/Quarkus 双容器适配差异。

## Closure Findings

- [x] Fix: B1（audit round 1）— roadmap WI7 勾选先于独立验收出现在 payload 中，与 plan Non-Goals / guide「coordinator 为唯一 roadmap 写手」矛盾；已回退为未勾选，tick 改在 accepted 之后执行。流程教训沉淀为 `docs/lessons/02-accept-before-roadmap-tick.md`。
- [x] Fix: P2（audit round 1）— 执行者偏差报告不准确：`GenAopProxy.java` 实际存在于 `nop-codegen/task/`（非不存在）；plan 取证条目与 `ReflectConfigGenerator`（`nop-codegen/graalvm/`）位置已按实况更正。

## Verification

- pass moon-check 20261223-0828 exit=0 payload=16fc10c2fbf6310b645f6f82b1f9ac0ad514e1e117274b4d4d5edbc7df77063f
- pass moon-test 20261223-0828 exit=0 payload=16fc10c2fbf6310b645f6f82b1f9ac0ad514e1e117274b4d4d5edbc7df77063f
- pass age-docs 20261223-0828 exit=0 payload=16fc10c2fbf6310b645f6f82b1f9ac0ad514e1e117274b4d4d5edbc7df77063f
- payload 16fc10c2fbf6310b645f6f82b1f9ac0ad514e1e117274b4d4d5edbc7df77063f base=c582647fa8f5b836cf37f5791e2ae6b73d879524 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/lessons/02-accept-before-roadmap-tick.md","docs/lessons/README.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-23-0820-wi7-no-reflection-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi7-no-reflection-1-c57e91b3 to wi7-auditor
  - round 1 rejected：B1（roadmap tick 先于独立验收，与措辞矛盾——已回退并沉淀 `docs/lessons/02-accept-before-roadmap-tick.md`）+ P2（GenAopProxy 位置更正，见 `## Closure Findings`）。
- dispatch audit #audit-20261223-wi7-no-reflection-2-a41d6e58 to wi7-auditor
- accepted #audit-20261223-wi7-no-reflection-2-a41d6e58 payload=16fc10c2fbf6310b645f6f82b1f9ac0ad514e1e117274b4d4d5edbc7df77063f ownership=whole-files
  - 结论：八节结构合规，4 候选含否决理由；[V] 独立复跑成立（scratch `moon check` + `moon test --target all` 四后端 6/6）；18 条证据路径与全部行级引用复核；双容器/AOP 源生成/GraalVM 面如实归类；§6 按 P0 规则显式处理原型推迟；状态措辞真实；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI7 tick（新顺序，见 lessons/02）；payload 因 tick 归一化收敛。

## Deferred But Adjudicated
