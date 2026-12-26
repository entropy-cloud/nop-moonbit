# Review Record — 反射元数据规范设计评审（M8/WI36）

> 评审对象：`docs/architecture/reflection-metadata-codegen.md`（设计基线）+ roadmap M8 增补 + 路由/日志/上位文档指针改动 · 评审人：reflect-spec-reviewer（独立子代理，冷启动，只读）· 记录人：lead

## Round 1 — needs-changes（blocking 1 / major 5 / minor 4 / nit 1）

F-1（blocking）INV-R4 的 `.mbti` 校验与「同包访问 priv 字段」矛盾（`.mbti` 将 priv 字段折叠为 `// private fields`，实证 `examples/prototypes/ts_query/pkg.generated.mbti` L47）；F-2 constructor 缺依赖/注入声明（INV-3 无法兑现）；F-3 delta 双排序机制不自洽、合并粒度未定义；F-4 缺候选方案与取舍论证；F-5 depth/reflect 优先级缺口；F-6 方法/构造器匹配语义未定义；F-7 drift 判据不完备；F-8 表达式解析次序层归属缺失；F-9 roadmap 日期括注违反 current-tense、WI38 依赖序矛盾；F-10 验收缺口（注解/序列化投影无断言、grep 易误报）；F-11（nit）schema 形态不统一。

## 修订

全部采纳：INV-R4 改双通道（priv 走同包 `.mbt` 声明级解析 / pub 走 `.mbti`）；constructor 增 `fields`+`inject` 拓扑序依赖声明；delta 只留显式 `after:` 链 + 键路径级整体替换代数；新增 §1.1 五案候选否决表；INV-R7 唯一优先级 + 类型环 fail-fast；成员匹配语义写死（`T::name`、arity 不含 receiver、constructor = struct 字面量字段集）；INV-R3 清单式双向 drift 比对；§4 解析次序映射表；roadmap M8/WI36/WI38 依赖序修正；验收 A-6/A-7/A-8 增补、A-2 改结构断言。

## Round 2 — accepted（blocking 0 / major 0 / minor 2 / nit 1）

逐条核验 F-1..F-11 实质修复；门禁声称独立复跑一致（check-doc-references/timeliness/garbled exit 0）。残留已当场修复：非唯一首 delta fail-fast（§3.1）、`inject` 与 `fields` 等长约束（§3.2）、functions 登记项独立产物标注（§4 表）；范围外既有项 roadmap「Current Baseline」两行过期陈述顺手清理。评审人结论：「规范已达 WI36 基线标准」。

## 裁决

accepted。WI36 按 accept-then-tick 于本记录落盘后勾选；残留 0。WI37（原型）以本文档为设计输入。

## 追加裁决（2026-12-26，用户决定）

登记面收敛为 **pub-only**：撤销 round 1 F-1 引入的双通道校验（priv 走同包 `.mbt` 声明级解析），priv 成员一律不可登记（INV-R4 改写，`.mbti` 成为唯一校验通道；R-4 改记 pub-only 覆盖边界；A-1 priv 负例改验拒绝路径）。该裁决简化生成器（无源码解析），评审已确认的其余结论不受影响。

## 追加裁决（2026-12-26，编译实测驱动，ISS-0006 carrier `local:audit-fix-04`）

§4 生成形状经 PB1/PB1b/PB2a 实测后改为**生成包内本地 newtype 包装**：`impl BeanOps for T` 被孤儿规则拒绝（PB1 `[4061]`），生成包为每个登记类型定义本地 newtype 并 `pub impl BeanOps`，注册走 `&BeanOps` trait object 动态分派（PB1b 四后端通过；`BeanOps` 必须为 `pub(open)` trait，PB2a `[4145]`）。随同一 carrier 修订：INV-R4 增补 `constructor` 登记要求类型为 `pub(all)`（PB4d `[4036]`）；§1.1 S4 由「挂起」改「否决」（PB5b `[4077]`，自定义 derive 不可行）；R-1 宏替代路线关闭；R-2 改记 `&BeanOps` 形状已实测可行、WI37 保留分派性能验证；R-3 改记 `moonbit-community/yaml@0.0.10` 存在、规范文件维持 YAML 形态（PB8，详细兼容性评估归 ISS-0021）。Round 1/Round 2 历史内容不动。
