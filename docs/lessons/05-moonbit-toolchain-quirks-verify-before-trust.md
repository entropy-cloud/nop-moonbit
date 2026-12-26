# Lesson 05 — MoonBit 工具链暗坑须实证后写入规范（本链三实例）

## Problem Context

nop-first-batch（WI1–WI14）与 porting-difficulties M8/M9（WI37–WI42）交付链中，多次出现「按直觉/文档常态写代码 → 工具链静默不按预期执行」的情形。受影响会话：2026-12-26 的 six-module 提升波次、WI14 值谱系收敛、WI37/WI41 reflect_gen 交付。

## Initial Judgment

三处代码按「常识正确」的形态写成，`moon check` 全绿，因此被当作正确交付。

## Why It Looked Plausible

- `Array::sort`/`sort_by`：排序 API 的名字与行为预期一致，编译期无任何信号。
- `moon.pkg` 的 `options(targets: { "file": [...] })`：语法可解析（moon check 不报错），让人以为逐文件后端门控生效。
- receipt 行加括注/漏 `#`：人读完全合法，plan-status 的正则不认。

## Why It Was Wrong

1. **`Array::sort`/`sort_by` 对多字符字符串非字典序**（`String::compare` 语义不符预期）——WI37 生成器对 yaml 键排序输出不确定，被迫自写 `str_cmp` + 插入排序保证确定性（`examples/prototypes/bean_registry/gen/`）。
2. **`options(targets:)` 逐文件门控被静默忽略**——WI40 的 `cmd/main/main_js.mbt` js 壳从未在 js 上编译过（`arguments()` 未绑定），整树 `--target all`/`test --target all` 被染红；正确机制是**包级** `supported_targets = "..."`（corpus 先例 `examples/web/minimal_http`）。
3. **receipt 语法是机器语法不是散文**——`- Executor: <actor>` 行加括注、`- dispatch audit <id>` 漏 `#`、结论行带 `findings=` 都会令 `tools/plan-status.mjs` 解析失败或「unpaired audit conclusion」，已多次红在 pre-commit。

## Decisive Evidence

1. WI37 闭环审计偏差 5 与 `modules/nop-eql` 等生成物确定性断言（审计者独立二次生成字节一致）。
2. `cmd/main` js 红实测 + 修复提交 91b41f2（删 main_js.mbt、包级 supported_targets）。
3. plan-status DENY 日志：WI6（Executor 括注）、WI41（dispatch 漏 `#`）、WI37（pass 行尾括注）各一次。

## Correct Decision Rule

- 需要确定性排序时**不信任** `Array::sort` 的字符串比较语义——自写比较器或先实测。
- 后端裁剪只用**包级** `supported_targets`；任何「逐文件」配置写完必须用一个不匹配目标实测验证其生效。
- 拒选语义要看清：声明 `native+wasm` 的 module 在 js/wasm-gc 后端整体不编译、不计测试——判断某后端缺测试先查 `supported_targets`，再怀疑覆盖；`unsupported` 计数（async 测试按通过口径计入）须对照钉死的四后端基线逐位核对，计数 delta 必须可归因（WI22 O-5 分解法：65 包逐包 probe），归因不了的 delta 是隐藏覆盖缺口的信号。矩阵语义与计数口径的展开见 `docs/moonbit-guide/09-nop-porting-practices.md` §3。
- ledger/回执行写完后**必须跑** `node tools/plan-status.mjs --check <plan>`，把回执行当代码写（单行、精确 token、不带散注）。

## Preventive Checklist

- 生成/排序输出要做「二次执行字节一致」断言（WI37 e2e 已内建，后续生成器沿用）。
- 新 moon.pkg 门控/配置键写完立即构造负向 probe（目标裁剪是否真的裁了）。
- 任何全树测试计数与已钉死基线不一致时，先做逐包 delta 分解再下结论；基线值以最新验证记录为准（当前 G-4：wasm 486 / js 449 / wasm-gc 443+4 / native 489+2）。
- 回执行落盘后 plan-status --check 随手跑；红即修，不带病提交。

## Promotion Trigger

同一「工具链暗坑」模式再复发 ≥2 次，则把对应检查升格为 `tools/` 下的常驻 guard（如排序确定性断言脚本、moon.pkg 门控生效性探针）。

回执机器语法一条的触发条件已达成并升格完毕：Draft Review 结论行格式破坏 plan-status 解析第三次复发（WI20 F-3 → WI21 → WI22 O-2）后，WI23 交付常驻 guard `tools/check-plan-receipt-format.mjs`（扫描 plans 目录的 review conclusion 行形态，非规范形态即非零退出）。后续该面以 guard 承载，不再新增 lesson 文件。
