# nop-validate

`entropy-cloud/nop-validate` 是 nop 平台 MoonBit 移植的分层校验 module：结构化校验错误
（`ValidationError{code,message,path}`）+ 显式校验收集器（collect-all 缺省 / fail_fast
开关，fail-fast 经 nop-core ErrCtx/suberror raise 风格桥接）+ 内置规则库（required/range/
min_max 长度/pattern 子集/enum/custom）+ 组合与条件（and/or/not + when 条件触发）+ 声明式
校验 schema 与 schema 驱动执行器（对 nop-core Value 字段树）。依赖 `entropy-cloud/nop-core`
（Value 域 + error 域）。

上游来源：`nop-api-core` validate 包（`IValidationErrorCollector` 族——探针证实
`ThrowValidationErrorCollector.addError` = fail-fast 语义、`ListValidationErrorCollector`
= collect-all 语义）+ `nop-xlang` xmeta validate（字段/字典/范围/必填职责的最小通用面）+
record-mapping `field.when + mandatory` 条件校验语义的通用化。Evidence：
`docs/moonbit-guide/05-nop-platform/validation-and-invariants.md`。

## 包布局（`source = "src"`）

- `error`（`entropy-cloud/nop-validate/error`）：INV-V1/V2——`ValidationError{code,
  message,path}` 结构化错误（非字符串）+ `ValidationCollector` 显式收集器
  （collect-all 缺省、`fail_fast` 首错即 raise）+ 嵌套路径前缀栈（push/pop/full_path
  点分拼接）+ 桥接 API（`to_err_ctx` collector 汇总 → ErrCtx 同形面转换、`raise_if_any`
  显式检查点）+ Evidence §4 草图向量（`validate_required`/`validate_order` collects 2）。
- `rules`（`entropy-cloud/nop-validate/rules`）：INV-V3——内置规则库（required/range
  min/max/min_max（Value 跨型数值比较）/MinLen/MaxLen/MinMaxLen/pattern 子集
  （literal/prefix `^x`/suffix `x$`/full `^x$`/contains，元字符字面匹配降级）/enum/
  custom fn）+ 组合子（AllOf=and、AnyOf=or、NotOf=not）+ 条件 when 触发
  （`field.when + mandatory` 通用化：条件读 record context 兄弟字段，条件成立才校验）。
- `schema`（`entropy-cloud/nop-validate/schema`）：INV-V3 数据化第二步——声明式校验
  schema（`FieldSchema` 字段→规则列表、`ObjectSchema` 字段列表 + 嵌套对象 schema
  挂载）+ schema 驱动执行器（`validate_object`/`validate_root` 对 Value/VMap 字段树，
  嵌套对象递归推进点分路径前缀；嵌套缺失以空字段表承载）。

依赖方向：`rules`/`schema` → `error` → `nop-core`；四后端可用。

## 分层校验面（Evidence §1 七层表：本 module 可移植核心面 + 各层 owner 归属/降级）

| 层 | 上游机制 | 本 module 面 / owner 归属 | 判定 |
| --- | --- | --- | --- |
| API 参数 | `IValidationErrorCollector`（Throw=fail-fast / List=collect-all） | `ValidationCollector` 双模式显式化 + `ValidationError` 结构化（error 包） | ✅ 本 module 保真核心面 |
| 元数据/实体 | xmeta validate（字段、字典、范围、必填） | `rules` 内置规则库最小通用面（required/range/pattern/enum） | ✅ 最小通用面；xmeta 本体 = nop-xlang/nop-xdefs 对接（Deferred） |
| XML/JSON DSL | xdef schema 校验 | 不落——owner nop-xlang/nop-xdefs | ⬇ owner 对接面降级声明 |
| 记录/消息映射 | `record-mapping` 条件校验（`field.when + mandatory + schema`） | `rules::When` 条件触发 + `schema` 声明模型 = 语义通用化 | ✅ 语义通用化；record-mapping 本体 = 对接 WI（Deferred） |
| 业务服务 | BizModel 参数/返回值约定 | 不落——owner BizModel 面 | ⬇ owner 降级声明 |
| 数据库 | unique-key `constraint=`、外键、非空 | 不落——owner ORM 面（非空约束语义由 `Required` 通用承载） | ⬇ owner 降级声明 |
| 页面 | AMIS/Flux 表单校验 | 不落——owner 渲染面 | ⬇ owner 降级声明 |
| **不变式门禁** | 可执行 CI 检查（见下节裁决） | **不落运行时框架**（见门禁裁决节） | ⬇ 脚本面指引承载 |

## 门禁裁决（Draft Review 裁决①，airtight）

Evidence §2 的「可执行不变式门禁」沉淀思想**不在本 module 建运行时框架**：门禁跑在
CI 上，属脚本面非库面（上游实证：api-core validate 包零门禁框架，门禁在 nop-metadata
脚本侧 `run-nop-metadata-invariants.sh` 聚合、`set -e` 任一非零即失败；本仓 tools/ 仅
doc/meta 门禁，无 baseline-对账脚本族——baseline-对账子句已登记 plan Deferred）。
复用指引（复发失败模式 → check 脚本）：① 反复发红的失败模式族先落
`docs/lessons/`（lesson 写作指南）；② 升格为 `docs/skills/common/` 可复用检查提示；
③ 持续复发则固化为 `tools/check-*.mjs` CI 门禁（Node 静态扫描/参数化测试形态，
对齐上游 `check-silent-swallow.mjs`/`TestLimitNegativeValueInvariant` 两类形）；
④ 门禁语义对齐「模式 b（baseline 快照对账）」——不是零命中，而是不得比基线更差。
INV-V1~V3 主题：结构化错误（error）/collect-all 显式化（error）/条件数据化
（rules+schema）。

## 保真 / 降级表

| 面 | 上游 Java 形态 | 本 module 形态 | 判定 |
| --- | --- | --- | --- |
| 错误形态 | `IValidationErrorCollector` 传递结构化校验信息 | `ValidationError{code,message,path}` 结构化（Evidence §4 逐字） | ✅ 保真 |
| 收集器双模式 | Throw=首错即抛 / List=collect-all | `ValidationCollector`（collect-all 缺省 + `fail_fast` 显式开关） | ✅ 双模式显式化 |
| fail-fast 桥接 | NopException/ErrCtx 域错误 | suberror raise 风格桥接：`ValidateError::Failed(ValidateErrCtx)`（ErrCtx 同形面） | ⚠ ErrCtx/SourceLoc 字段私有（`pub struct` 非 `pub(all)`，跨 module 不可构造）→ 同形子错误承载 + `@error.classify` 归 Other 域宽化互通（降级声明） |
| 嵌套路径 | 上游错误携带属性路径 | collector 路径前缀栈 + 点分拼接（`order.customer.name`） | ✅ 语义保真（形态适配显式栈） |
| xmeta validate 本体 | xlang xmeta validate 全量 | rules 最小通用面 | ⬇ 本体 → nop-xlang/nop-xdefs 对接（Deferred） |
| record-mapping 条件校验 | `field.when + mandatory + schema` 表达式 DSL | `When` 条件 fn + `schema` 声明模型（数据化） | ✅ 语义通用化；表达式 DSL 本体 Deferred |
| 完整 regex | Java `Pattern` 正则 | pattern 子集（literal/prefix/suffix/full/contains），元字符字面匹配、不构造正则引擎 | ⬇ 降级声明（nop-jpath 同款先例，`pattern_has_regex_meta` 显式判定面） |
| BizModel/AMIS/DB/DSL 校验本体 | 各 owner 面 | 不落 | ⬇ 各 owner 对接（Deferred） |
| 不变式运行时框架 / baseline-对账 | nop-metadata 脚本侧门禁族 | 不落（脚本面指引承载） | ⬇ 裁决① Deferred 登记 |

## 契约来源

- Draft Review Record 裁决：`docs/plans/nop-kernel-runtime/2026-12-28-0800-wi7-nop-validate-plan.md`。
- Evidence 设计草图与 §1 分层表 / §6 AI 错误表：`docs/moonbit-guide/05-nop-platform/validation-and-invariants.md`。
- 包命名与发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §3/§4；module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §6.1 行 `nop-validate`。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                 # workspace 全树四后端
cd modules/nop-validate && moon test --target all   # 成员级四后端
```
