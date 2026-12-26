---
status: active
mission: nop-compat-suite
work-item: M1-WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-runner, validate-suite, age-docs, plan-check]
---

# 2026-12-27-0630-wi3-runner-core-plan MoonBit suite runner 核心（解析/comparator/assertion/report/embed 表）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M1-WI3；Owner: `docs/architecture/nop-compat-suite.md` §3.2（runner 定位）、§4–§5（格式/比较/断言）、§7（报告）；格式基准：WI2 冻结的 `nop-compat/suite/schema/{suite-1,case-1,report-1}.json` + `suite.json` v0.1.0（suiteDigest `adca8d57…`，算法已冻结）
> Related: WI2（格式已冻结）；WI4（首期纵切 + recorder，消费本 runner core）；WI13（adapter 接入与 CI 报告，复用本 core）

## Current Baseline

- `nop-compat/runner/` 仅有 README；MoonBit 侧无任何 suite 消费代码。已实测（本轮 probe，已清理）：`nop-compat/runner/<pkg>/` 连字符路径可作根 module（`entropy-cloud/nop-moonbit`，无 `source` 键）内普通 package 被 moon 发现编译。
- 格式面：suite.json v0.1.0（surface 9 枚举、comparators 4、drivers/cases 空清单、suiteDigest 冻结算法）；case schema nop-compat-case/1（steps、JSON Pointer 显式绑定、8 类断言词汇、codeChecks→checks/ 说明）；report nop-compat-report/1（pass|fail|not-run|error、reason 3 枚举、聚合 fail>error>not-run>pass、suiteVersion/digest）。validator（node）与 digest 算法已冻结可作语义基准。
- MoonBit JSON 面：根 module 已 import `moonbitlang/core`（含 core/json）；nop-core 的 `Json::number(_, repr=…)` 用法表明 Json 数字可携带源词面 repr——`json-normalized` 的「精确有理数比较」需以数字词面字符串比较实现（不经 Double），执行者须先实测解析侧 repr 保留行为并注记。
- 全树门禁基线 G-4：wasm 486 / js 449 / wasm-gc 443+4 / native 489+2（本轮实跑后按实际记录）。

## Goals

- **runner 包落位**：`nop-compat/runner/` 下建 MoonBit 包（单包起步，`moon.pkg` 按需 import `moonbitlang/core/json`；不 import 任何 nop-* 运行时 module——runner 是独立消费方，仅 stdlib；如实现确需 `@value`/`Dec` 做精确数值，裁决允许 import `entropy-cloud/nop-core`（root moon.mod 已声明），在 Execution 注记理由）。文件按职责拆分（lower_snake_case）：`suite_model.mbt`（suite.json 解析+校验：surface/comparators/drivers/cases 清单、digest 字段）、`case_model.mbt`（case.json 解析+校验：ID/目录一致性规则、steps、绑定、断言词汇、codeChecks 引用）、`compare.mbt`（json-normalized：键序无关/数组有序/精确数值（词面有理数比较，`1`=`1.0`=`1e0`、`null`≠缺失≠""≠[]、无隐式转换）；text-exact/bytes-exact；numeric-close 按 absolute/ulp/relative + nanEqualsNan/signedZero profile）、`assert.mbt`（8 类断言求值）、`report.mbt`（step/case 结果模型、状态词汇、聚合优先级、suiteVersion/digest 字段）、`adapter_spi.mbt`（driver 执行 SPI trait/action 分发接口 + suite 文件读取抽象：`FsReader` trait——文件模式与 embed 模式同接口）。
- **embed 表机制**：`nop-compat/tools/embed-suite.mjs`（node，沿 validate-suite 风格）：从 `suite/` 生成 MoonBit embed 表源文件（文件路径→内容字节/字符串 + 每 case ID + suiteDigest），**输出由 suite 生成、含 digest/ID，不手改**；runner 侧 `embed.mbt` 提供 embed 数据装载与 digest/ID 校验（校验失败 = error 报告）。生成器与 WI2 摘要算法同源（文件拼接口径一致，Execution 注记实现复用/对齐方式）。工具自测（node --test 或与 validate-suite.test 合并）覆盖生成确定性。
- **runner 单元测试**（离线四后端，内联字符串夹具，不读运行期文件）：suite.json/case.json 合法解析、违例拒绝（ID 不一致、路径逃逸、断言词表外、非法状态/reason）、三类 comparator 正/负例（含精确数值等价 `1`/`1.0`/`1e0`、键序无关、数组有序负例）、8 类断言正/负例、聚合优先级 fail>error>not-run>pass、embed digest/ID 校验正/负例、JSON Pointer 绑定抽取。测试数如实记录（预期较 G-4 有增量，逐后端注记）。
- 严格性：不实现 record/写回；不定义第二套格式；不引第三方 MoonBit 依赖。

## Non-Goals

- 真实 FS/HTTP adapter 与 CI 报告夹具（WI13）；首期 case 与 recorder（WI4）；drivers 契约内容（WI9/WI10/WI14）；embed 生成器不负责执行用例（只生成表）。

## Task Route

- Type: `implementation-only change`（MoonBit runner 核心 + node embed 生成器 + 测试）
- Owner Docs: `docs/architecture/nop-compat-suite.md` §3.2/§4/§5/§7；格式以 WI2 冻结件为准

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-runner` | `export PATH="$HOME/.moon/bin:$PATH" && moon test -p entropy-cloud/nop-moonbit/nop-compat/runner --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-0630-wi3-runner-core-plan.md` |

## Phase 1 — runner 包 + embed 生成器 + 测试

Targets: `nop-compat/runner/**`（moon.pkg + 8 类源文件 + 测试）, `nop-compat/tools/embed-suite{,.test}.mjs`, 本计划

- [x] Add: runner 包七类源文件 + adapter SPI + embed 装载/digest/ID 校验。
- [x] Add: embed 生成器（node）+ 自测；对现 `suite/`（空 cases）生成确定性表。
- [x] Proof: `moon-test-runner` 四后端全绿（计数注记）；`validate-suite`（含新自测）exit 0；数字词面 repr 行为实测结论注记。

Exit Criteria:

- [x] 四后端 runner 测试全绿；无行为面越权（不写 expected/不定义第二格式）；公开面（pkg.generated.mbti）与冻结格式一致。

## Phase 2 — 文档同步与回执

Targets: `nop-compat/runner/README.md`, `nop-compat/README.md`（当前状态节）, `docs/roadmaps/nop-compat-suite-roadmap.md`（Baseline 首条）, `docs/logs/2026/12-27.md`, 本计划

- [x] Fix: runner README 落实现口径；根 README/roadmap Baseline 刷新（runner core 已落地、cases 仍空）。
- [x] Proof: 全部 verify 命令 exit 0；计划回执；日志一节。

Exit Criteria:

- [x] `plan-check` exit 0；全树门禁不回退（增量=runner 新测试，如实记录）。

## Verification

- pass moon-check exec-wi3cs-1-1 exit=0 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5
- pass moon-check-all exec-wi3cs-1-2 exit=0 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5
- pass moon-fmt exec-wi3cs-1-3 exit=0 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5
- pass moon-test-all exec-wi3cs-1-4 exit=0 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5
- pass moon-test-runner exec-wi3cs-1-5 exit=0 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5
- pass validate-suite exec-wi3cs-1-6 exit=0 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5
- pass age-docs exec-wi3cs-1-7 exit=0 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5
- pass plan-check exec-wi3cs-1-8 exit=0 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5
- payload 30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5 base=eee1b06b7bf3bdd6f9f871394bfd588f65c9cf29 paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-0630-wi3-runner-core-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/runner/README.md","nop-compat/runner/adapter_spi.mbt","nop-compat/runner/assert.mbt","nop-compat/runner/case_model.mbt","nop-compat/runner/compare.mbt","nop-compat/runner/embed.mbt","nop-compat/runner/moon.pkg","nop-compat/runner/report.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/suite_model.mbt","nop-compat/tools/embed-suite.mjs","nop-compat/tools/embed-suite.test.mjs"]

## Independence Record

- Plan author: lead · Plan review: wi3cs-plan-reviewer · Executor: wi3cs-executor · Closure audit: wi3cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0630-wi3-runner-core-plan-1-98d3c4e2 to wi3cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0630-wi3-runner-core-plan-1-98d3c4e2
  （零必需修正。复核证实：WI3 行全项覆盖；连字符路径 runner 包可落位（评审者独立 re-probe `moon test -p` exit 0 后清理）；root moon.mod 无 source 键、包 id `entropy-cloud/nop-moonbit/nop-compat/runner` 正确；精确数值机制证实可行——core/json `parse(..., preserve_number_repr?)` + `Number(repr~)` 解析保留词面（nop-core value.mbt 先例四后端在用），无 Double 回退风险；离线内联夹具四后端策略与 repo 先例一致；`-p` 包 id 形态与 receipts 先例吻合；严格性（仅 stdlib+或 nop-core、不写回、不定义第二格式）成立。非阻塞注记：Targets「8 类源文件」计数口径已统一为 7 类。）

## Execution

- Executor: wi3cs-executor
- Executed: 2026-12-27（冷启动独立执行）

- **repr 实测结论（precision mechanism）**：`@json.parse(text, preserve_number_repr=true)` 四后端把源词面保留进 `Json::Number(d, repr~)`（`repr` 为 `String?`，程序化构造的节点可为 None——此时 fallback `d.to_string()`）。`json-normalized` 据此完全不经 Double：两侧取词面 → `normalize_number_lexeme` 规范化（剥符号/前导零/尾零/指数归并）为 `<sign><digits>e<exp10>` 三元组 → 字符串相等即数值相等，任意长度（`10000000000000000000000001` vs `10000000000000000000000000` vs `1e25` 实测区分）。`numeric-close`（规范明示的 IEEE-754 域）词面→Double 用整数累加（mantissa ≤2^53 内精确）+ 单次除以精确可表示的 10^k（IEEE 中 10^0..10^22 精确）；实测 `"1.0000000000000003"` 经偶舍入解析为 1.0 上方 2 ULP 处，ULP 语义按 IEEE 邻步逐走（上限 65536 步，超出应改 absolute/relative——README 注记）。未 import nop-core `Dec`：词面三元组比较已满足精确有理数语义，无需定点。
- **MoonBit 落位注记**：`moon.pkg` 为 DSL 形式（`import { "moonbitlang/core/json", }`，非 JSON）；`*_test.mbt` 后缀会被 moon 编译为 blackbox 测试包（需 @-限定），故测试文件为 `runner_tests.mbt`（whitebox，无 限定 直接同包引用）；枚举无内建 Eq/Debug，需 `#derive(Eq)`/`#derive(Debug)` 分行声明；`Json` 变体只读，测试侧期望值一律 `@json.parse` 构造；MoonBit 内建 String 比较非字典序（`"cases/..." < "suite.json"` 实测 false），embed 顺序校验自实现码点比较 `lex_less`。
- **文件清单**：新增 `nop-compat/runner/{moon.pkg, suite_model.mbt, case_model.mbt, compare.mbt, assert.mbt, report.mbt, adapter_spi.mbt, embed.mbt, runner_tests.mbt, README.md}`、`nop-compat/tools/{embed-suite.mjs, embed-suite.test.mjs}`；修改 `nop-compat/README.md`、`docs/roadmaps/nop-compat-suite-roadmap.md`（Baseline 首条）、`docs/logs/2026/12-27.md`、本计划。`validate-suite.mjs` 未触碰。
- **测试计数/后端**：runner 包 56 例 × 4 后端全绿；全树 `moon test --target all` wasm 542/542、js 505/505、wasm-gc 503+4 unsupported、native 547+2 unsupported（相对 G-4 基线 wasm 486/js 449/wasm-gc 443+4/native 489+2 各 +56，即 runner 新增，live gate-off 面不变）；`validate-suite.test.mjs` 16/16、`embed-suite.test.mjs` 7/7。
- **embed 生成器裁决**：digest 算法与 validate-suite **duplicate-in-verified-sync**（validate-suite.mjs 为脚本无导出面，不改动其行为；`embed-suite.test.mjs` 每次实跑断言两工具 digest 一致）；生成物只含字符串内容（UTF-8 编解码往返校验，拒绝二进制——binary embedding 归 WI4）；suite.json 自排除（digest 已覆盖其内容）；case ID 取自 suite.json 注册清单，runner 侧 `validate_embed_table` 另校验每 ID 的 case.json 在表中；输出按文件相对路径字典序确定性排序。真实现（空 cases）suite regenerate-and-verify 通过（0 case id、9 文件、digest `adca8d57…` 与 validate-suite --digest 一致）；生成表文件未加入 runner 包（遵守计划指令）。
- **偏差**：无实质偏差。注记 ①：`moon.pkg` 格式按 moonc 实际为 DSL 而非计划文中 `{ "import": [] }` JSON 形态（语义等价，仅 `moonbitlang/core/json` 一个 import）。注记 ②：exit code 口径——embed-suite 对缺 suite.json/不可读 corpus 沿 validate-suite 返回 exit 2（文档注记），语料内容错误 exit 1。
## Closure

- dispatch audit #audit-20261227-2026-12-27-0630-wi3-runner-core-plan-1-02fcdebc to wi3cs-closure-auditor
- accepted #audit-20261227-2026-12-27-0630-wi3-runner-core-plan-1-02fcdebc: 2026-12-27：closure audit PASS（wi3cs-closure-auditor，冷启动独立审计，非 executor/plan-reviewer）。全树复核：16 路径与计划 Execution 清单逐一吻合（git status vs HEAD eee1b06）；runner 仅 import moonbitlang/core/json、无 record/写回、无第二格式、全 Result 诊断无 panic；json-normalized 词面精确比较全程不经 Double（1=1.0=1e0、任意长度区分、键序无关、数组有序、类型严格）经源码逐行复核 + 56 例测试覆盖确认；embed-suite digest 算法与 validate-suite duplicate-in-verified-sync，实测三方一致 adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423（0 case、9 文件）；门禁全部实跑复现 exit 0：moon check --deny-warn（+--target all）、moon fmt --check、moon test --target all（wasm 542/js 505/wasm-gc 503+4/native 547+2）、runner 56/56 ×4、validate-suite 16/16 + embed-suite 7/7、age-docs 三检查、check-plan-receipt-format、plan-status --check。回执 8 条 exec-wi3cs-1-1..8 payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5 与实跑吻合。发现 3×P3（numeric-close 多容差仅取首个、NaN/signed-zero=true 分支无直测、>9 位指数词面报 error），均 nit 级不阻塞、无需 carrier。accepted: payload=30d05d96a21e6fe4bb2342833e9a4ed4be7867d15d73e0e90a1029489eaca9b5 ownership=whole-files

（审计 provenance：auditor wi3cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi3cs-executor、wi3cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（FS/HTTP adapter、CI 报告夹具 → WI13；首期 case + recorder → WI4；runner 精确数值实现形态（词面比较 vs import nop-core Dec）由执行者实测后裁决并注记）
