# WI37/WI38 Closure Audit — reflect_gen 生成器原型 + bean_registry 表达式消费（M8）

> 审计对象：`docs/plans/porting-difficulties/2026-12-26-2210-wi37-reflect-gen-prototype-plan.md`（WI37 交付）· 审计者：wi37-closure-auditor（actor audit-wi37-1，冷启动，独立于 exec-wi37-1 与 wi37-plan-reviewer）· 记录人：lead（本文件为该闭口审计的 `docs/audits/` 存档形态，WI38 Deliverable）· 状态：accepted

## Verdict

**accepted**（P0 0 / P1 0 / P2 2 均已裁决带 carrier）。收口回执同形状落于计划 `## Closure`（id `audit-20261226-2026-12-26-2210-wi37-reflect-gen-prototype-plan-1-e98e2456`，dispatch 行已由 coordinator 配对，`plan-status --check` exit 0 delivery-ready）。

## Measured Gates（审计者冷复验，`moon clean` 先，`NOP_PG_LIVE_TESTS` 未设，全 exit 0）

- reflectgen-e2e 钉死链（`moon info -p …/bean_registry` → `moon run cmd/main -- reflect-gen …` → `moon fmt` → `node tools/check-reflect-drift.mjs`）exit 0；审计者独立二次「生成→fmt」与入库 `gen_reflect.mbt` **字节一致**。
- `check-reflect-drift.mjs` exit 0；`--selftest` 四负例（删除/清单外残留/未生成×2）全检出（真实临时树构造，非自满足）。
- `moon check --deny-warn` 0；`--target all` 0；`moon fmt --check` 0。
- `moon test --target all` 0：wasm 475/475、js 455/455、wasm-gc 449+4 unsupported、native 478+2（各较 WI14 基线 +34）。
- moon-test-bean（coordinator 修正后 key，含 `-p …/bean_registry/gen`）：34/34 × wasm/wasm-gc/js/native 实测 exit 0。
- age-docs 三检查 0；冷探针：真实 CLI 注入不存在成员 spec → 非零退出并报条目路径 `types.Device.props.ghost_field`（A-1 fail-fast 活证）。

## Spec Fidelity（INV-R3/R4/R5/R7、§3/§4、A-1..A-9）

- INV-R4 单通道：校验仅消费 `.mbti` 解析面；A-1 ≥10 个 fail-fast 负例块断言条目路径（priv 成员、arity、raises、非 mut write、after 缺失/成环/断裂、类型环、inject 等长、bean 引用、非 pub(all) ctor）。
- INV-R5：恰一首 delta、after 链 fail-fast、键路径整体替换保兄弟键、`access: none` 剔除；A-7 golden 排除 delta-none 字段。
- INV-R7：`reflect: none` 不可穿透、类型环 fail；**depth 超层降级 read 投影未实现**（P2-2，carrier WI38 后续原型轮）。
- §4 四类产物在 `gen_reflect.mbt`：BeanOps newtype 包装 pub impl、t_meta（注解）、t_bindings+t_functions、拓扑序 build_iot_device_registry；依赖方向 owner 零出边 / engine 无 owner import / bean_reflect → {owner, engine}（§4 零编译依赖成立）。
- INV-F6 求值次序 frame→$ns→functions→resolve 实现，A-4 向量 4 正 4 负；A-5 直取字段、A-6 注解按名查询、A-7 golden、A-8 drift 三负例、A-9 文档门禁全过。
- R-2 分派开销：bench 全四后端（审计者复跑 native ≈28.4x、wasm ≈7.3x，与交付 NOTE 同量级；单机样本、量级级结论，如实框定）。

## Findings（已裁决）

- P2-1：pinned `moon-test-bean` 不前缀匹配 `gen` 子包，原 NOTE「前缀匹配 34/34」失实 → **已修**：verify key 显式补 `-p …/gen`，coordinator 重跑四后端 34/34 exit 0（本文件上方 Measured Gates 即修正后实测）。
- P2-2：depth 降级投影缺位 → carrier WI38 后续原型轮（不阻断：depth 已解析/校验 ≥0）。
- 偏差 1–7（fmt 入链、Binding struct 形状、engine 零 owner import、inject 字面量文法、str_cmp 插入排序、drift 允许清单 pb1 探针、规范 §5 无需更新）逐项裁决 accepted。

## WI38 收口裁决

本文件即 WI38 Deliverable（闭口审计存档）：WI37 交付按本审计 accepted 收口，P2-2 与 G-2/G-4 类（WI19 已载）随 WI19/后续原型轮处置，无未带 carrier 的 findings。
