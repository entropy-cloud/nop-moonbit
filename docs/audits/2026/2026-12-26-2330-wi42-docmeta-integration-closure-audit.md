# WI41/WI42 Closure Audit — doc-meta 物化产物接入 reflect_gen（feature 清单 + docmeta delta 消费集成）

> 审计对象：`docs/plans/porting-difficulties/2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan.md`（WI41 集成交付）· 审计者：wi41-closure-auditor（actor audit-wi41-1，冷启动，独立于 exec-wi41-1 与 wi41-plan-reviewer）· 记录人：lead（本文件为该闭口审计的 `docs/audits/` 存档形态，兼作 WI42 Deliverable——集成交付的闭环审计）· 状态：accepted

## Verdict

**accepted**（无 blocking findings）。收口回执落于计划 `## Closure`（id `audit-20261226-2026-12-26-2300-wi41-docmeta-reflectgen-integration-plan-1-c7e21a90`，dispatch 行已由 coordinator 配对，`plan-status --check` exit 0）。

## Measured Gates（审计者冷复验，`moon clean` 先，`NOP_PG_LIVE_TESTS` 未设，全 exit 0）

- `moon check --deny-warn`（239 tasks）；`--target all`（433 tasks）；`moon fmt --check`。
- `moon test --target all`：wasm 480/480、wasm-gc 454+4 unsupported、js 460/460、native 483+2 unsupported（各较 WI37 基线 +5，与交付 NOTE 一致）。
- 钉死集成链两轮全跑 exit 0 且字节幂等（gen_reflect.mbt 与 iot.device.docmeta.delta.reflect.yaml 双产物 diff 空）：`moon info examples/prototypes/bean_registry` → doc-extract（`--module iot.device` → reflect/）→ reflect-gen（`--spec --mbti --delta` docmeta 产物）→ `moon fmt`。
- `docmeta-e2e`（WI40 面）全断言过，无回退；`reflect-drift --selftest` 5 负例类（含新增 stray-docmeta）全检出。
- 主 drift 运行提交前 exit 1 = INV-R3 已提交面语义（porcelain 恰报两个 manifest 产物，无第三条目）；**两产物随本 WI 提交后预期 exit 0**（coordinator 提交后实测见下）。
- age-docs 三检查 0；`plan-status --check` receipt integrity PASS。

## Integration Trace（集成面逐点）

- `gen/docmeta.mbt` 适配器：`key`→`types.<key>.reflect`、granularity 受限 props|full、access 受限 read、逐 `.mbti` pub prop 展开；priv/不存在 key 经同一 `Mbti::struct_sig` 通道拒绝（INV-R4 单通道保持）。
- `gen/merge.mbt order_documents`：首 delta 位单点强制——docmeta+手写、docmeta+docmeta 冲突均 fail-fast 且报双路径（§4.2/INV-R5 两口径单点实现）。
- `merge_type_entry` 仅替换被设置的类型级键 → docmeta Device(full) 保留 WI37 基线 methods/annotations/ctor；手写 delta 仍关闭 hidden_note（生成 ops/meta 中验证缺席）；A-7 golden 更新含 shadow.reported/desired 的 map_projection。
- 产物 `reflect/iot.device.docmeta.delta.reflect.yaml` 符合 §4.2 命名与 module 面；`bean.mbt` 样例仅用真实 pub(all) 字段；`docmeta-e2e` 不回退。

## Deviation Adjudications（1–5 全 accepted）

① Device granularity=full（保 WI37 A-4 bindings 面；§4.2 允许 props|full；Config/DeviceShadow 演示 props+read）② extract.mbt first_delta 改「每产物一次」（对齐 §4.2，向量更新）③ drift 手改检测 git diff→porcelain（对未跟踪生成面更严；提交后 exit 0）④ MapOps→map_projection 接缝（真实发射器缺口修复，priv struct + pub fn 返回 &BeanOps）⑤ stale-check 依赖冷重建（全门禁已冷复验）。

## WI42 收口裁决

本文件即 WI42 Deliverable：原型（WI37）与集成（WI41）交付的闭环审计一并收口，accepted；无未带 carrier 的 findings。doc-meta 链（WI39 设计 → WI40 提取器 → WI41 集成 → WI42 闭环审计）至此完整闭环。
