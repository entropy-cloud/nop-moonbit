# Lesson 14: canonical 序合同面禁用平台 sort——包内排序承载字节稳定合同

> Date: 2026-12-29
> Severity: medium（合同面静默错序；ISS-0053 记录，nop-engines-formats WI33/WI37 复盘确认全量守规后提炼）

## 场景 / Scenario

WI15 nop-stream 指纹 canonical 序窗口内，平台 `Array::sort`/`sort_by` 在 wasm 后端对 4 元素 String 数组确定性失效（黑盒可复现，非时序噪声）；同期发现 Int32 移位计数静默取模 32（`>> (56-i*8)` 当 i≥4 错位）。两者叠加会产出错误指纹而不报错。记录于 `docs/issues/ISS-0053-moon-array-sort-nondeterminism.md`。

## 根因 / Root Cause

- 平台 `sort` 是实现行为不是语言合同：跨后端/版本可变，wasm 轨存在确定性失效实例。
- 排序输出一旦进入指纹/canonical 序/字节稳定交换面，平台行为差异直接变成静默数据错误。
- Int32 移位计数取模 32 是静默语义陷阱的同类面：数值合同面同样不能依赖平台默认。

## 正确做法 / Correct Practice

本 roadmap 22 module 已全量守规（WI33 复盘实证），先例面固化为模式：

- 合同面一律包内排序：`modules/nop-stream/src/model/sortutil.mbt`（指纹 canonical 序）、`modules/nop-jq/src/eval/eval.mbt` `sorted_keys`（键序合同）、`modules/nop-orm-model/src/ddl/diff.mbt` `stable_sort_by_rank`（rank 稳定序）——各自携带包内 insertion sort / 显式比较器。
- 残余 `.sort()` 仅允许在非合同面：nop-serialization `poly.mbt` 错误消息成员序、nop-code `analysis.mbt` SCC 展示序、nop-rpc 测试断言序（WI33 逐处核实）。
- 移位/位操作处显式守卫循环界，不假设计数范围（nop-stream 编解码先例）。

## 判定规则 / Decision Rule

凡排序结果构成合同（canonical 序、指纹、哈希输入、字节稳定输出、跨端/跨实现对账），必须用包内排序 + 显式比较器，禁用平台 `Array::sort`；写代码前先问「这个序被谁消费」——被序列化、被哈希、被断言即合同面。非合同面（错误消息、人类展示、单测断言）可用平台 sort。语言面事实见 `docs/moonbit-guide/02-language/mutability-views-collections.md` §4。

## Related Files / Docs

- `docs/issues/ISS-0053-moon-array-sort-nondeterminism.md`（现象与最小面记录；最小复现沉淀仍开放）
- `docs/moonbit-guide/09-nop-porting-practices.md` §11（port 模式面）
- `docs/audits/2026/2026-12-29-0400-wi33-engines-formats-final-deep-audit.md` §6 候选 3（守规实证）
