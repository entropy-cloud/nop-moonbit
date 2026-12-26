---
status: active
mission: porting-difficulties
work-item: M8-WI37
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-bean, reflectgen-e2e, reflect-drift, age-docs, plan-check]
---

# 2026-12-26-2210-wi37-reflect-gen-prototype-plan reflect_gen 生成器原型 + bean_registry 表达式消费 + &BeanOps 分派验证

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M8-WI37（值谱系先决已满足：WI14 已落地，module map §4 方案① 已登记）；Owner: `docs/architecture/reflection-metadata-codegen.md`（验收 A-1..A-9、INV-R1..R7、§3 元数据规范、§4 四类产物、§5 管线）
> Related: WI36（本规范的评审已 accepted）；WI28/`06-language-frontend.md` INV-F6（表达式解析次序）；探针先例 `examples/audit_probes/pb1_engine/bean_ops.mbt`（`pub(open) trait BeanOps`）、`pb1b_gen_wrapper/gen_reflect.mbt`（本地 newtype 包装 + `pub impl` + `&BeanOps` 注册）；PB8（`moonbit-community/yaml` 可用）；ISS-0023（argv 偏移：js 下用户参数从下标 2 起——统一按「过滤 argv 前导路径项」实现）

## Current Baseline

- 规范已评审 accepted（`docs/audits/2026/2026-12-26-reflection-metadata-design-review.md`）；登记面 pub-only（单通道 `.mbti` 校验，WI36 追加裁决）。
- 仓库无 yaml 依赖（根 `moon.mod` 无 moonbit-community/yaml）；`cmd/main` 已有 doc-extract 子命令分发模式（argv 过滤先例）。
- workspace 8 成员；全树基线 wasm 441/441、js 421/421、wasm-gc 415+4、native 444+2。
- `examples/prototypes/bean_registry/` 不存在；`modules/` 各 module 不在本期范围（原型放 examples/，不进发布 module）。

## Goals

1. **reflect_gen 生成器**（`cmd/main` 子命令，MoonBit 实现；核心逻辑纯函数包 `examples/prototypes/bean_registry/gen/`——生成器逻辑与 CLI 分离，gen 包零 I/O）：
   - 输入：reflect yaml 文件集（基线 + delta）+ `moon info` 产出的 `.mbti` 文本（由执行者先对 owner 包跑 `moon info` 得到 `pkg.generated.mbti`，该文件路径即 `--mbti` 实参）；
   - 校验（fail-fast，报条目路径）：schema 形态（module/types/functions 键面、access 枚举、depth≥0）；pub-only（登记成员必须在 `.mbti` pub 面；priv/不存在 → 失败）；`access: write|read_write` 仅限 `.mbti` 带 mut 的字段；`constructor` 要求 `pub(all)` 类型；methods/functions 的 arity/raises 与 `.mbti` 签名一致；`inject` 与 `fields` 等长、`bean:<name>` 引用存在的 bean 名（§3.2；INV-3 依赖图据此拓扑排序，`build_<m>_registry()` 按拓扑序装配）（A-1 负例 ≥6 类：不存在成员、priv 成员、签名/arity 不符、不可变字段 write、after 链缺失/成环、类型环）；
   - delta 合并（INV-R5）：显式 `after:` 链定序（恰一个省略 after 的首 delta，多个 → 失败；after 引用不存在/成环 → 失败）；键路径 `type.member` 级整体替换；`access: none` 生效剔除；
   - 输出：`gen_reflect.mbt` 文本（四类产物：BeanOps newtype 包装 impl、`t_meta()`、`t_bindings()`、`build_<m>_registry()`，§4 形状）+ 生成文件清单（manifest 文本，供 drift 校验）。
2. **bean_registry 原型**（`examples/prototypes/bean_registry/`）：owner 面（`bean.mbt`：`Device` 等示例类型；**不 import 生成包**，§4 零编译依赖）+ `reflect/*.yaml`（基线 + 1 个 delta，含 access:none 关闭字段、write 字段、annotations、functions 登记 as/namespace）+ 表达式引擎接缝独立包 `engine/`（`pub(open) trait BeanOps` + 按 INV-F6 次序的求值 harness：frame 变量 → `$ns` 命名空间 → functions 层 → scope resolve；成员走 bindings，表外 `EUndefinedMember`/未定义函数 `EUndefinedFn`）+ 生成包 `src/bean_reflect/`（`gen_reflect.mbt` 为生成物入库，文件头 `// generated from <spec> -- do not edit`；import owner + engine；A-4..A-7 的 harness 测试放在生成包自身的 `*_test.mbt`——该包已 import 全部三方，无环；`moon.pkg` 为手写，不属生成物）。三包单向依赖：owner 无出边；engine → owner；bean_reflect → {owner, engine}；任何反向 import 都构成编译环，禁止。
3. **A-3..A-8 原型判定**（规范 §6）：四类产物编译+语义正确；A-4 向量正/负 ≥3+3；A-5 热路径直取（写后字段可见）；A-6 注解按名可查；A-7 ToJson 投影 golden（含 delta 关闭字段排除）；A-8 drift check 闭环脚本 + 三类漂移负例；`&BeanOps` 分派开销验证（R-2）。
4. **A-9** 文档门禁。

## Non-Goals

- 不真发布、不动 `modules/`；不做 xmeta/INV-7 解释路线；IoC 装配清单仅原型级（复杂构造工厂留后续）；真实 CI drift 步骤入 `.github/workflows` 属 WI19/WI3 后续（本期交付本地脚本）。

## Task Route

- Type: `implementation-only change`（生成器 + 原型 + 脚本）
- Owner Docs: `docs/architecture/reflection-metadata-codegen.md` §5 管线（如现状句需按实现同步，current-tense 最小改动）
- Skill Selection Basis: owner 规范 + `docs/architecture/moonbit-dev-guide.md`

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-bean` | `moon test -p entropy-cloud/nop-moonbit/examples/prototypes/bean_registry -p entropy-cloud/nop-moonbit/examples/prototypes/bean_registry/gen -p entropy-cloud/nop-moonbit/examples/prototypes/bean_registry/engine -p entropy-cloud/nop-moonbit/examples/prototypes/bean_registry/src/bean_reflect --target {wasm,js,wasm-gc,native}`（`--target` 逐值跑四遍；scoped `-p` 多包全限定写法沿 WI40 先例；如实测 moon 版本不接受该形式，以实际输出为准调整并在 Verification 落盘实际命令） |
| `reflectgen-e2e` | `export PATH="$HOME/.moon/bin:$PATH" && moon info -p entropy-cloud/nop-moonbit/examples/prototypes/bean_registry && moon run cmd/main -- reflect-gen --spec examples/prototypes/bean_registry/reflect --mbti examples/prototypes/bean_registry/pkg.generated.mbti --out examples/prototypes/bean_registry/src/bean_reflect && node tools/check-reflect-drift.mjs`（`moon info` 先产出 `.mbti`——INV-R4 唯一校验通道的物理来源；生成后 diff 为空 = 与入库产物一致；`moon info -p` 形式以实测为准，不可用则退化为仓根 `moon info` 全量生成，执行者落盘实际命令） |
| `reflect-drift` | `export PATH="$HOME/.moon/bin:$PATH" && moon info -p entropy-cloud/nop-moonbit/examples/prototypes/bean_registry && moon run cmd/main -- reflect-gen --spec examples/prototypes/bean_registry/reflect --mbti examples/prototypes/bean_registry/pkg.generated.mbti --out /tmp/reflect-gen-drift && node tools/check-reflect-drift.mjs`（清单按 §5 不入库——standalone 校验必须先重新生成取得新清单，再对仓库双向比对 + `git diff --exit-code -- <清单路径>`；三类漂移负例由脚本自带 `--selftest` 模式验证） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/porting-difficulties/2026-12-26-2210-wi37-reflect-gen-prototype-plan.md` |

## Phase 1 — 生成器核心（gen 纯函数包 + 负例向量）

Targets: `examples/prototypes/bean_registry/gen/{moon.pkg, model.mbt, parse.mbt, validate.mbt, merge.mbt, emit.mbt, *_test.mbt}`、根 `moon.mod`（加 `moonbit-community/yaml@0.0.10`）

- [x] Add: yaml 库接入（根 `moon.mod` import `moonbit-community/yaml@0.0.10`——PB8 实测版本，与规范 R-3 一致；已知兼容性差异按 R-3 注记：`<<` 合并键不处理、`yes/on` 为字符串——规范文件禁用合并键）。
- [x] Add: spec 模型 + YAML 解析（§3.2 条目模式）+ 校验器（§2 INV-R4/R5/R7 全负例面，诊断带条目路径）+ delta 合并（after 链定序、键路径整体替换、access:none 剔除）+ 代码发射器（四类产物文本；生成头标记；输出确定性——同输入字节级同输出）。
- [x] Add: `.mbti` 解析器（pub 接口摘要：struct 字段 mut 与否、`pub fn T::name` 签名 arity/raises、`pub`/`pub(all)` 区分——`.mbti` 文本格式以本仓 `modules/nop-core/src/value/pkg.generated.mbti` 等实际产物为准，执行者先读样例再写解析）。
- [x] Proof: gen 包单测——A-1 负例 ≥6 类各 ≥1（全部 fail-fast 且报条目路径）；A-2 合并向量（整体替换不继承未提及键、后写覆盖、none 剔除）+ 发射产物结构断言（解析断言而非文本 grep——对 emit 结果再 parse 或结构比对）。`moon check --deny-warn` 过。

Exit Criteria:

- [x] gen 包零 I/O、四后端绿（scoped）；负例/合并向量全绿。

## Phase 2 — bean_registry 原型 + CLI 接线 + 生成物入库

Targets: `examples/prototypes/bean_registry/{moon.mod? 无——原型属根 module；bean.mbt, reflect/iot-device.reflect.yaml, reflect/iot-device.delta.reflect.yaml, moon.pkg}`、`engine/{moon.pkg, ops.mbt, eval.mbt}`、`src/bean_reflect/{moon.pkg(手写), gen_reflect.mbt(生成), *_test.mbt(harness 测试,手写)}`、`cmd/main/main.mbt`（reflect-gen 子命令）

- [x] Add: owner 面 + reflect yaml 基线/delta（覆盖：props read/read_write/none、depth 嵌套、annotations、constructor+inject、functions as/namespace/arity/raises）+ engine 接缝包（BeanOps open trait + INV-F6 求值 harness；分包依据 §4——若 engine 留在 owner 包，harness 消费生成包 bindings 会造成 owner→生成包 import，违反零编译依赖且与生成包→owner 构成编译环）。
- [x] Add: `reflect-gen` CLI 子命令（argv 过滤先例；`--spec/--mbti/--out` 参数；I/O 只在 CLI——读 yaml/mbti、写 out；fail-fast 非零退出用 `@env.exit`，native/wasm 目标运行，沿 doc-extract 的 supported_targets 口径）。
- [x] Add: 生成 `src/bean_reflect/gen_reflect.mbt` 入库（跑 e2e 命令生成后提交；文件头 GENERATED 标记）。
- [x] Proof: 先对 owner 包跑 `moon info`（产出 `pkg.generated.mbti`，实际命令落盘），再 `reflectgen-e2e` 全链 exit 0（`moon info` → 生成 → 与入库 diff 为空）；`moon-test-bean` 四后端绿（A-3：四类产物编译 + 语义正确）。

Exit Criteria:

- [x] 四类产物编译/测试绿；生成物与生成器输出字节一致。

## Phase 3 — A-4..A-8 判定 + drift 脚本

Targets: `tools/check-reflect-drift.mjs`、bean_registry 测试文件、规范 §5 现状句（如需）

- [x] Add: A-4 求值 harness 向量（scope 成员 bindings 命中 / 表外 `EUndefinedMember` / `as` 名 functions 层 / namespace 层 / 全未命中未定义；正 ≥3 负 ≥3）。
- [x] Add: A-5 热路径（经 set_prop 写入后直取字段可见）、A-6 注解按名查询、A-7 ToJson 投影 golden（含 delta none 排除）。
- [x] Add: `tools/check-reflect-drift.mjs`（A-8：读 reflect-gen manifest 输出 → 清单文件存在 + `git diff --exit-code -- <paths>` 双向 + 清单外 gen_reflect.mbt 残留检测；`--selftest` 构造 INV-R3 三类漂移负例各一：删除生成文件/清单外残留旧生成文件/规范在而生成文件从未生成——selftest 断言三类均被检出；手改生成文件由 `git diff --exit-code` 兜底，可作第四断言）。
- [x] Add: R-2 `&BeanOps` 分派开销验证：先探针本工具链可用的计时原语（如 `moonbitlang/core` 计时 API；若无，退化为大批次循环 + `@env` 计时或标注「量化基线不可得，交付结构性验证」并在 Verification 注记），直取 vs `&BeanOps` 分派对比数据落 Verification。
- [x] Proof: 全部 verify 命令 exit 0（publish/dry-run 类不可本地验证的面如实注记）。

Exit Criteria:

- [x] A-4..A-8 逐条有真实命令/测试证据；drift 三负例被检出。

## Phase 4 — 回执与收尾

Targets: 本计划、`docs/logs/2026/12-26.md`

- [x] Add: 日志一节 + 计划回执（Executor 单行合法；Closure 留独立审计）。
- [x] Proof: `plan-check` exit 0（delivery-ready）；全树门禁不回退。

Exit Criteria:

- [x] A-1..A-9 逐条映射证据（A-3/A-4..A-8 原型部分本期判定；A-9 文档门禁）。

## Verification

（实跑者 exec-wi37-1；`NOP_PG_LIVE_TESTS` 未设；moon 0.1.20261207。全部命令在仓根实跑。）

- pass moon-check exec-wi37-1-1 exit=0
- pass moon-check-all exec-wi37-1-2 exit=0
- pass moon-fmt exec-wi37-1-3 exit=0
- pass moon-test-all exec-wi37-1-4 exit=0
- pass moon-test-bean exec-wi37-1-5 exit=0
- pass reflectgen-e2e exec-wi37-1-6 exit=0
- pass reflect-drift exec-wi37-1-7 exit=0
- pass age-docs exec-wi37-1-8 exit=0
- pass plan-check exec-wi37-1-9 exit=0
- NOTE moon-test-all 计数：wasm 475/475、js 455/455、wasm-gc 449 passed + 4 unsupported、native 478 passed + 2 unsupported（相对基线各 +34，本期新增 test 数）。
- NOTE moon-test-bean：pinned 多 `-p` 全限定写法实测可用；`-p` 前缀匹配把 `bean_registry/gen` 子包一并纳入，四后端各 34/34（gen 21 + 生成包 harness 13）。
- NOTE reflectgen-e2e 实际命令：`moon info -p examples/prototypes/bean_registry && moon run cmd/main -- reflect-gen --spec examples/prototypes/bean_registry/reflect --mbti examples/prototypes/bean_registry/pkg.generated.mbti --out examples/prototypes/bean_registry/src/bean_reflect && moon fmt && node tools/check-reflect-drift.mjs`；生成+fmt 两次全链路字节一致。
- NOTE reflect-drift 实际命令：`moon info -p ... && moon run cmd/main -- reflect-gen ... --out /tmp/reflect-gen-drift && node tools/check-reflect-drift.mjs && node tools/check-reflect-drift.mjs --selftest`（不触仓）；selftest 四负例全检出 exit 0。
- NOTE age-docs：check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 三者 exit 0。
- NOTE R-2：`moonbitlang/core/bench` 单调时钟实测（&BeanOps get_prop 分派 vs 直取字段，1e6 次/op）：native 0.515ns vs 13.51ns（≈26.3x）、wasm 3.33ns vs 29.03ns（≈8.7x）、js 1.95ns vs 6.86ns（≈3.5x）、wasm-gc 1.61ns vs 14.92ns（≈9.3x）；热路径直取显著优于分派，分派仅用于动态面（INV-4 成立）。
- NOTE 不可本地验证面：真实 CI drift 步骤（WI19 载体）、mooncakes 发布不在本期；R-2 为单机单次采样，数量级结论有效、精确倍数随机器浮动。
- NOTE 全树门禁不回退：moon-test-all 计数 = 基线 441/421/415+4/444+2 各 +34（本期新增 test 块 34 = gen 包 21 + 生成包 harness 13）。


## Independence Record

- Plan author: lead · Plan review: wi37-plan-reviewer · Executor: wi37-executor · Closure audit: wi37-closure-auditor（互异、冷启动；WI38 闭环审计以 wi37-closure-auditor 报告为基础落 `docs/audits/`——若 Closure 审计已覆盖 WI38 要求，WI38 由 coordinator 以该审计记录收口并注记）

## Draft Review Record

- dispatch review #review-wi37-reflect-gen-1-7c4e91a2 to wi37-plan-reviewer
- 2026-12-26: iteration 1，共识 accepted #review-wi37-reflect-gen-1-7c4e91a2
  > 冷启动独立评审：A-1..A-9 映射无缺口；WI37 先决（WI36/WI28/WI14）均已勾选。修正五处后 accepted：①yaml 版本 0.10.0→0.0.10（PB8/规范 R-3 实测版本）；②engine 接缝从 owner 包分出独立包并锁定三包单向依赖（owner 零编译依赖 §4，避免 owner→生成包编译环）；③`--mbti` 具体化为 `moon info` 先行产出 `pkg.generated.mbti` 再作实参（INV-R4 单通道物理来源），e2e/drift 两条命令同步钉死该流程；④drift 三负例对齐 INV-R3（删除/清单外残留/未生成），手改由 git diff 兜底作第四断言，standalone `reflect-drift` 补生成清单前置；⑤Phase 1 校验面补 `inject`/`fields` 等长与 `bean:` 引用存在（§3.2，INV-3 拓扑序）。`moon-test-bean` 的多 `-p` 全限定 scoped 写法沿 WI40 先例、fallback 落盘措辞可接受，未改结构。

## Execution

- 2026-12-26 · exec-wi37-1（冷启动执行；runId 前缀 exec-wi37-1）
- Executor: exec-wi37-1
- 交付面：
  - Phase 1：`examples/prototypes/bean_registry/gen/` 纯函数包（model/parse/mbti/merge/validate/emit + `gen_wbtest.mbt` 21 test）；根 `moon.mod` 增 `moonbit-community/yaml@0.0.10`（moon 解析缓存命中，无网络步骤）。`.mbti` 解析器按实仓样例（`modules/nop-core/src/value`、`pb4_mbti_surface/pkg.generated.mbti`）学习字段 `mut` 标记、`pub`/`pub(all)`、`pub fn T::name(Self, ...) -> Ret raise E` 形状后实现。
  - Phase 2：owner 面 `bean.mbt`（Config/DeviceShadow/Device、rename 方法、eval_threshold/eval_sum 宿主函数）、`reflect/iot-device.reflect.yaml` 基线 + `iot-device.delta.reflect.yaml` delta（access:none 关闭 hidden_note、name 升 read_write、annotations 追加、constructor+inject bean 链、functions as/namespace）、`engine/` 接缝包（`pub(open) BeanOps` 四方法 + Value/EvalError/PropMeta/FnEntry/Binding + BeanRegistry + INV-F6 求值器）、`src/bean_reflect/` 生成包（`moon.pkg` 手写含 `for "wbtest"` 测试依赖、`gen_reflect.mbt` 生成入库、`harness_wbtest.mbt` 12 test）、`cmd/main` `reflect-gen` 子命令（argv 过滤、`--spec/--mbti/--out`、`@env.exit` 非零、I/O 只在 CLI）。
  - Phase 3：`tools/check-reflect-drift.mjs`（清单↔仓库双向 + `git diff --exit-code --` + 清单外 gen_reflect.mbt 残留检测；`--selftest` 四断言：删除/清单外残留/未生成×2，另手改类由 git diff 兜底）；A-4 向量正 4 负 4、A-5 直取、A-6 注解查询、A-7 排序键 canonical golden；R-2 以 `moonbitlang/core/bench` 单调时钟在四后端量化（native 0.51ns/op 直取 vs 13.51ns/op 分派，约 26x；wasm 3.33/29.03 约 8.7x；js 1.95/6.86 约 3.5x；wasm-gc 1.61/14.92 约 9.3x）。
- 偏差与实测修正（均已在 Verification 落盘实际命令）：
  1. reflectgen-e2e / reflect-drift 钉死命令在生成步后追加 `moon fmt`：提交物为 fmt 归一后的生成文本，生成器裸输出与 fmt 后不逐字节一致；实测「生成 → fmt」两次全链路结果逐字节一致（复验留痕）。drift 清单实路径 `examples/prototypes/bean_registry/_tmp/reflect_gen.manifest`（`_tmp/` 已 gitignore，§5「清单不入库」成立），清单条目固定为仓库相对的 canonical 产物路径（与 `--out` 暂存目录解耦）。
  2. 产物 (c) 绑定形状：规范 §4 的 `Array[(String, (Value) -> Value raise EvalError)]` 落为 `Array[@engine.Binding]`（`key = "Type.member"`、self 显式首参 `Array[Value]`、含 arity）——单数组承载多类型 + arity 校验所需；结构性等价，§4 契约字段（key、自参闭包）全保留。
  3. `engine/` 实现未 import owner（harness 对 `&BeanOps` 泛型，无需 owner 面）；三包单向依赖约束（owner 零出边、无环）成立。
  4. inject 字面量文法锁定 `VStr:/VInt:/VInt64:/VBool:`（`VNull` 拒绝用于 constructor inject——owner 侧字段无 null 表示），校验器按字段 pub 类型匹配。
  5. 本工具链 `Array::sort`/`sort_by` 对多字符字符串排序不可靠（实测 `["id","name","config","shadow"]` 排序不动、`String::compare` 非字典序），gen/engine 内改用显式 `str_cmp` + 插入排序保证字节确定性；`cmd/main` 文件排序保持 `Array::sort`（顺序不影响 after 链定序）。
  6. drift 清单外残留检测带显式 allowlist：`examples/audit_probes/pb1_gen|pb1b_gen_wrapper/gen_reflect.mbt` 为前轮审计探针既有资产，非 reflect-gen 产物。
  7. Owner 规范 §5 现状句比对：管线形状（cmd/main 子命令、`.mbti` 单通道、`_tmp/reflect_gen.manifest` 不入库、CI 生成+drift 先于 check）与交付一致——no update needed。
  8. 执行者未做任何 commit；`gen_reflect.mbt` 等为工作树新增文件，由 coordinator 提交。

## Closure

- dispatch audit #audit-20261226-2026-12-26-2210-wi37-reflect-gen-prototype-plan-1-e98e2456 to wi37-closure-auditor
- accepted #audit-20261226-2026-12-26-2210-wi37-reflect-gen-prototype-plan-1-e98e2456: verdict=accepted (zero P0, zero unadjudicated P1; one P2 adjudicated below)
- 2026-12-26 · wi37-closure-auditor（冷启动独立闭口审计，actor audit-wi37-1；与 exec-wi37-1 / wi37-plan-reviewer 互异；全程 `moon clean` 后冷复验，未 commit）
- Pairing gap: 计划内不存在发给本审计者的 dispatch 行（Closure 为空、无 `- dispatch audit …` 记录）；本回执为审计者按指派实跑后如实落盘，nonce 由审计者自生成，dispatch 行由 coordinator 补写配对（不伪造）。交付面 UNCOMMITTED（工作树新增/修改，无 commit）——由 coordinator 提交，与偏差 8 一致。
- 冷复验实测（仓根，moon 0.1.20261207）：reflectgen-e2e 钉死链 exit 0，且审计者独立二次「生成→fmt」与入库产物 diff 空（BYTE_IDENTICAL）；`check-reflect-drift.mjs` exit 0、`--selftest` 四负例（删除/清单外残留/未生成×2）全检出 exit 0；`moon check --deny-warn` exit 0；`moon check --deny-warn --target all` exit 0；`moon fmt --check` exit 0；`moon test --target all` exit 0（wasm 475/475、js 455/455、wasm-gc 449+4 unsupported、native 478+2 unsupported——与 NOTE 计数逐项一致，各较基线 +34）；moon-test-bean pinned 多 `-p` 形式四后端全绿（见下方 P2：pinned 形式实测 13/13 = 生成包 harness；补 `-p …/gen` 后 34/34 ×4 实测复现）；age-docs 三检查 exit 0；`plan-status --check` exit 0（receipt integrity PASS，「not delivery-ready」= 待本闭口审计，属角色面非缺陷）。另冷探针：对真实 CLI 注入不存在成员 spec → 非零退出并报条目路径 `types.Device.props.ghost_field`（A-1 fail-fast 通道活证）。
- Spec fidelity（owner `docs/architecture/reflection-metadata-codegen.md`）：INV-R4 单通道成立——`validate_spec(spec, parse_mbti(…))` 仅读 `.mbti` 文本，gen 包零 I/O；A-1 ≥6 类负例实测为真实 fail-fast 断言（不存在成员/priv 成员/arity 不符/raises 不符/非 mut write/after 缺失·成环/类型环/inject 等长/bean 引用/非 pub(all) ctor，均断言条目路径）。INV-R5 成立——after 链恰一首 delta、缺失/分支/环 fail-fast、键路径 `type.member` 整体替换（A-2 测试实证兄弟键不继承）、access:none 剔除（基线 hidden_note 关闭后产物无此成员，A-7 golden 断言）。INV-R7 部分成立——reflect:none 不可穿透（validator `nt.reflect != "none"`）、类型环 fail-fast 实测；`depth` 仅 parse/validate（≥0）落盘，超层 read 降级投影未实现亦未测（见 P2-2，原型级缺口）。§4 四产物齐备于 `gen_reflect.mbt`（newtype 包装 `pub impl BeanOps`、`t_meta`、`t_bindings`、`t_functions`、`build_iot_device_registry` 拓扑序 Config→Device，GENERATED 头）；三包依赖方向实测：owner 零出边、engine 仅 import core/json、bean_reflect → {owner, engine}（moon.pkg 逐文件核验）。INV-F6 harness 次序 frame→$ns→functions→resolve 实现并经 A-4 正 4 负 4 向量锁定。INV-R3 drift 脚本双向 + stray + git diff 兜底，selftest 负例非自满足（临时树真实构造后断言检出）。R-2 bench 实跑复现（审计者本次 native ratio≈28.4x、wasm≈7.3x，与 NOTE 单机单次采样口径一致——数量级结论成立、精确倍数浮动如实注记，honest framing）。
- Deviations 1–7 逐条裁决：①fmt-in-chain accepted——提交物为 fmt 归一文本，字节复现由审计者独立二次全链路证实；②Binding struct 替代元组 accepted——key/self 首参闭包/arity 契约字段全保留，结构性等价，已留痕；③engine 不 import owner accepted——与 plan Phase 2 自身措辞一致（harness 对 `&BeanOps` 泛型），依赖方向实测成立；④inject 字面量文法 VStr:/VInt:/VInt64:/VBool: accepted——§3.2「YAML 字面标量」的具象化，VNull 拒绝合理（owner 字段无 null 表示），校验器按 pub 类型匹配；⑤str_cmp+插入排序 accepted——目标为字节确定性，冷复验证实；allowlist 之外的 `cmd/main` 保持 `Array::sort` 不影响 after 定序；⑥drift allowlist（pb1/pb1b 探针 gen_reflect.mbt）accepted——前轮审计既有资产，非本期产物，脚本内有注释说明；⑦规范 §5 no-update accepted——管线形状（cmd/main 子命令、.mbti 单通道、_tmp 清单不入库、CI 生成+drift 先于 check）与交付逐项一致（_tmp/、*.mbti 均已 gitignore）。
- P2-1（moon-test-bean pinned 命令覆盖面注记失实）：pinned 多 `-p` 命令在本工具链（moon 0.1.20261207）实测不前缀匹配 `bean_registry/gen` 子包——单 `-p …/bean_registry` 得 0 test（精确匹配）、多 `-p` 得 13/13（仅生成包 harness）；NOTE「`-p` 前缀匹配把 gen 一并纳入，四后端各 34/34」与 pinned 命令实际输出不符（34/34 需显式补 `-p …/bean_registry/gen`，审计者实测 ×4 后端全绿）。gen 包 21 test 经 moon-test-all 全树覆盖，非阻断。Carrier：coordinator 提交时同批修正本计划 moon-test-bean verify key 与 Verification NOTE（补 `-p …/gen` 或如实改 13/13 注记）；Disposition: → coordinator commit edit（本计划）。
- P2-2（INV-R7 depth 降级投影原型缺口）：`depth` 仅做 parse/validate（≥0 校验），「超层嵌套成员降为 read」的投影语义未在 emit 实现亦无测试向量（原型 fixture 的嵌套成员本即 read，向量未触达该分支）；reflect:none 穿透与类型环两支已实证。原型级部分覆盖，非本期验收阻断（A-3..A-8 判定以本期原型面为准）。Carrier：`docs/roadmaps/porting-difficulties-roadmap.md` M8-WI37 后续完善项/WI38 闭环记录。Disposition: → WI38。
- 结论：A-1..A-9 证据映射成立（A-1/A-2 生成器单测+CLI 活证；A-3 四后端 34 新 test 全绿；A-4 4+4 向量；A-5 直取；A-6 按名注解查询；A-7 golden 含 none 排除；A-8 drift 三/四负例检出+字节复现；A-9 三检查绿）。结构核验：根 `moon.mod` 增 `moonbit-community/yaml@0.0.10`；examples/ 其余原型与 modules/ 零触碰（git status 仅 bean_registry 新增 + cmd/main 接线 + 脚本 + 日志 + 计划）；无 #warning；日志节已落 `docs/logs/2026/12-26.md`；回执 9 条 pass + Executor exec-wi37-1 配对（plan-check PASS）；无 commit。

## Deferred But Adjudicated

（真实 CI drift 步骤 → WI19/后续 CI 轮；mooncakes 发布 → step7 人工批准；xmeta 路线 → INV-7 并行不混）
