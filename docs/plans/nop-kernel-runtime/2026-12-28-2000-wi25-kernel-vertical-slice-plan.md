---
status: active
mission: nop-kernel-runtime
work-item: M5-WI25
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-2000-wi25-kernel-vertical-slice-plan 内核竖切片集成样例（config→ioc→plugin→boot + serialization/xdefs 冒烟）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M5-WI25；Deliverable: `examples/nop-kernel/`；deps WI1 ✓ WI13 ✓ WI24 ✓；Owner: module map §6.1–§6.2
> Related: 已交付面——nop-config（WI22）/nop-ioc（WI21）/nop-plugin（WI23）/nop-boot（WI24）/nop-serialization（WI1）/nop-xdefs（WI13）；WI1-WI24 先例（examples/ 目录为原型样例区——查 examples/ 既有形态：原型 git diff 门禁以 examples/ 为零触碰区，**本 WI 为首个正式 examples 交付，需与门禁豁免机制对齐（评审钉定）**）

## Current Baseline

- moon.work 26 members；内核运行时家族（config/ioc/plugin/boot）+ serialization/xdefs 全部交付；全树 wasm 1031/wasm-gc 988+4/js 994/native 1034+2。
- examples/ 形态探针：现有 examples/ 内容与 moon.work 成员关系（样例是否为 workspace member、test-all 是否覆盖）、commit-plan 门禁对 examples/ 的零触碰断言位置——执行者/评审核实后钉定集成方式。

## Goals

- 新样例 `examples/nop-kernel/`：内核竖切片——boot 启动序列驱动 config（profile+composite）→ ioc registry（静态 bean + 动态 bean）→ plugin（六态生命周期+coeffect 门控）→ app ready，附 serialization（json 值域）与 xdefs（schema 校验）冒烟——全链在单一样例内可运行可断言。
- 样例形态：examples 内 moon 包（评审钉定是否入 moon.work member 与 test-all 覆盖；若入则全树计数变化须记录）+ INV/README + 测试（竖切片端到端断言 + 冒烟断言）。
- 发布要件：样例 README（组装叙事/换范式声明）+ 测试全绿；四后端不回退；Nop 侧与既有 module 零触碰；探针不涉及上游新面（集成面无新探针，引用既有 module 的钉值）。

## Non-Goals

- 新功能面（纯集成样例）；Web/宿主绑定；性能基准。

## Task Route

- Type: `integration`（跨 module 竖切片集成样例）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd examples/nop-kernel && moon test --target all`（形态钉定后修正） |
| `moon-info` | 样例面 mbti（如适用） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-2000-wi25-kernel-vertical-slice-plan.md` |

## Phase 1 — 样例落地 + 全树验证

Targets: `examples/nop-kernel/**`, moon.work（如钉定入 member）, owner doc 状态同步, 本计划

- [x] Add: 竖切片样例（boot 序列驱动全家福 + serialization/xdefs 冒烟）+ README + 测试；形态钉定（member/覆盖/门禁对齐）落地。
- [x] Proof: 全树 `moon test --target all` 不回退且样例全绿（计数变化记录）；`moon-check/age-docs/plan-check` exit 0；Nop 侧与既有 module 零触碰。

Exit Criteria:

- [x] 样例就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（竖切片全链断言核实 + 门禁复跑 + 形态/门禁对齐核查）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi25kr-1-1 exit=0 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49
- pass moon-check-all exec-wi25kr-1-2 exit=0 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49
- pass moon-fmt exec-wi25kr-1-3 exit=0 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49
- pass moon-test-all exec-wi25kr-1-4 exit=0 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49
- pass moon-test-member exec-wi25kr-1-5 exit=0 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49
- pass moon-info exec-wi25kr-1-6 exit=0 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49
- pass age-docs exec-wi25kr-1-7 exit=0 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49
- pass plan-check exec-wi25kr-1-8 exit=0 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49
- payload bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49 base=5b4b55a96551a0b058543544e47d9813a9f55918 paths=["docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-2000-wi25-kernel-vertical-slice-plan.md","examples/nop-kernel/moon.mod","examples/nop-kernel/moon.work","examples/nop-kernel/README.mbt.md","examples/nop-kernel/src/kernel/kernel_test.mbt","examples/nop-kernel/src/kernel/kernel.mbt","examples/nop-kernel/src/kernel/moon.pkg","examples/nop-kernel/src/moon.pkg","examples/nop-kernel/src/smokes/moon.pkg","examples/nop-kernel/src/smokes/smokes.mbt"]

## Independence Record

- Plan author: lead · Plan review: wi25kr-plan-reviewer · Executor: wi25kr-executor · 复审: wi25kr-reverifier · Closure audit: wi25kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-2000-wi25-kernel-vertical-slice-plan-1-c2d94b16 to wi25kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-2000-wi25-kernel-vertical-slice-plan-1-c2d94b16
  （4 项必需修正后通过：①REQUIRED——集成形态钉定：examples 非 moon.work member（先例 examples/web/prototypes），nop-kernel 为独立 moon 模块成员级覆盖、不入 moon.work（全树计数零变化），moon-test-member 键具体化；②REQUIRED——门禁解决：无 examples/ 零触碰脚本网关（交付消息惯例非强制），强制点=commit-plan deliver() paths 匹配 proof 行——本 WI 声明交付路径 examples/nop-kernel/** + 根 moon.mod import + moon.work（sync 触碰则）；③REQUIRED——基线探针双开放项闭（形态+门禁均钉）；④——组合准确性：样例驱动 nop-boot 自身 startup_sequence 不另造平行 boot + xdefs 冒烟 setup 面钉定（RefSchemaRegistry/StdDomainRegistry/RefIndex/condition_eval）。评审证实：mbti 面核可行无缺失 face（startup_sequence/assemble/run_lifecycle/parse_definition/compile/validate_instance 全在）、单 Phase 集成+复审结构、Non-Goals/independence/receipt 惯例合规。）

## Execution

- Executor: wi25kr-executor
- 2026-12-28：iteration 1 冷启动执行（Draft Review 绑定约束①-④逐项落地）。先读交付面：modules/nop-boot（app mbti：startup_sequence/AppConfig/Initializer/PluginActivation/BootPhase/banner_text；lifecycle mbti）、nop-ioc（meta BeanMeta/BeanOps/UserService/OrderService + registry BeanRegistry::assemble/static_bean/BeanRef）、nop-config（source Composite/Profile/Static/ConfigValue + dyn ConfigProvider）、nop-plugin（defn run_lifecycle/PluginDecl + sm 六态/PluginState + eff EffectScope）、nop-serialization（json value_from_json_text）、nop-xdefs（parse parse_definition + check compile/validate_instance + RefSchemaRegistry/RefIndex/StdDomainRegistry/condition_eval setup faces）——全部钉值面在案，零新探针。
  - **形态钉定（约束①/②）**：`examples/nop-kernel/` = 独立嵌套 moon module `entropy-cloud/nop-kernel-example`（moon.mod §4.4 形、repository=""、source="src"、preferred_target="wasm"），**不入根 moon.work**——根 moon 命令跳过（examples/registry、examples/audit_probes 同形先例），全树计数零变化（实测 1031/992（988+4）/994/1036（1034+2）= WI24 基线逐位一致）。依赖解析实测探针：未发布 nested module 无法经根 moon.mod import / .mooncakes 消费兄弟 module（registry 解析显式失败 exit 非 0，双探针在案）→ 依 §4.3「尚未发布成员手写 import + 本地源码构建」钉形：**嵌套 moon.work**（up-tree 相对路径列 core/config/ioc/plugin/serialization/state-machine/validate/xdefs/boot 为本地 member；根 moon.work 零触碰）——工作区构建忽略 @version 用本地源码。交付路径声明 = examples/nop-kernel/**（含嵌套 moon.work）+ 本计划 + docs/logs；根 moon.mod **不加 import**（实测该操作破坏根 registry 解析，偏差①记录）。成员级门禁 `cd examples/nop-kernel`（check/fmt/test/info）。
  - **竖切片（约束③——驱动 nop-boot 自身 startup_sequence，零平行 boot）**：`src/kernel/`（1 主文件 + 1 测试文件，8 测）——①config：serialization 冒烟 JSON 文本 → @value.Value → 逐字段 ConfigValue → AppConfig.config_vars；AppConfig 经 nop-config source 面组 composite（先 ProfileConfigSource（%prod. 前缀键，prod 命中剥前缀）后 boot 静态源——先列者胜）断言读回；②registry：显式 BeanMeta 集（userService 无依赖/orderService 依赖 userService）经 BeanRegistry::assemble 拓扑装配 + 显式 Initializer 列表（故意乱序声明）按优先级常量序 CONFIG(2840)<VFS(2850)<IOC(4900) 执行可观测；③plugins：greeter 门控满足（run_lifecycle 全生命周期终 UNLOADED）/auditor 门控不满足（no-op LOADED 非 FAILED）；④app：BootPhase 严格偏序 [Config,Registry,Plugins,App] = app-ready 断言面 + banner gate 投影 + 未知 bean 失败路径（UnknownBean 显式冒出）。静态 bean 构造用 nop-ioc meta 自带 UserService/OrderService（BeanOps 兜底样例）——显式构造范式消灭声明。测试断言族：序列偏序/执行序/bean lookup+属性读回/失败路径/插件终态两向/配置链/banner/两冒烟直断言。
  - **冒烟（约束④——xdefs setup faces 齐备）**：`src/smokes/`——serialization：json_config_values（JSON → Value → ConfigValue 映射，非 object 顶层 fail-loud）；xdefs：最小业务 schema（id="!string"/amount="int"/flag="bool"，命名空间绑定注入无 xdef: 字面）→ parse_definition → compile（注入 SmokeSchemaRegistry `impl RefSchemaRegistry`——无外部引用，命中即 PRef）→ validate_instance（注入 SmokeRefIndex `impl RefIndex` + StdDomainRegistry 三域 String/Int/BoolDomain + condition_eval=fn(_){true}）——合法实例 0 违例/非法实例 1 违例（点分路径 order.amount）。
  - **发布要件**：README.mbt.md（模块形态 standalone/嵌套 moon.work 解析声明 + 组装叙事 + 换范式声明四条 + 冒烟描述）；`moon info` mbti 重生成（gitignored 生成面）；无尾随空白（fmt --check root + 成员级双绿）。
  - **工具链事实（本 WI 新增）**：①未发布 nested module 不可被根 module import（registry 解析失败）、.mooncakes 手工置放不满足（仍查 registry index）；②嵌套 moon.work 支持 `../../` up-tree member 路径（本地源码解析面）；③moon.pkg 支持 `"pkg" @alias` 后缀别名与 `import { ... } for "test"` 测试限定块（测试专用包引用 @plugin 不触发主代码 unused liveness）；④moon.pkg 空文件（零字节）使 `moon fmt` 对 format 基线 diff 失败 → 占位注释行；⑤测试内同包调用须 `@kernel.` 限定（test_unqualified_package deny-warn）；⑥`catch` 表达式各 arm 须同型（Unit 侧以具名 `let lookup : () -> Unit raise @meta.BeanError = () => {...}` + catch 两臂承载失败路径）；⑦无字段 struct stub 以 `SmokeRefIndex::{  }` 形构造。
  - **验证**（runId exec-wi25kr-1-*，实跑）：根 `moon check --deny-warn`/`--target all`/`moon fmt --check`/`moon test --target all` 全 exit 0，全树 wasm 1031/wasm-gc 992（988+4）/js 994/native 1036（1034+2）= WI24 基线零回退零变化（standalone 钉形直证）；成员级 `cd examples/nop-kernel`：`moon check --deny-warn`/`moon fmt --check`/`moon test --target all`（RAW tail 四后端各 224/224/224/224——嵌套 workspace 含 10 个本地 member 的成员测试）+ 样例自身 8 测四后端各 8/8/8/8 全绿；`moon info` exit 0 二次无 diff；age-docs 三检查 exit 0；`check-plan-receipt-format` exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`git status` 仅本计划 + examples/nop-kernel/ + 日志——Nop 侧/既有 module/原型/其他 examples 零触碰。
  - **偏差**：①根 moon.mod import **未加**——实测（探针在案）未发布嵌套 module 加入根 import 使根 `moon check` registry 解析显式失败（Module not found），与全树门禁零回退硬冲突；`moon work sync` 未触碰根 moon.work（嵌套 workspace 形下根成员集不变）。交付路径声明据此修正为 examples/nop-kernel/**（含嵌套 moon.work）。②`moon work sync` 不适用于嵌套 workspace（根 workspace 成员集未变，无可同步项）。③Phase 2 复审不自签——复审回执留 wi25kr-reverifier。


- 2026-12-28：复审 pass #reverify-wi25kr-reverifier-1-cc35adc6（wi25kr-reverifier 冷启动独立，零编辑）：绑定①③④逐项证实（独立嵌套 module/根 moon.work 逐字节零触碰；直调 startup_sequence 无平行 boot，phases 断言；xdefs smoke setup faces 齐备）；实质 8 测全断言核实（严格偏序+app-ready/优先级执行序/UnknownBean 失败路径/插件终态两向/冒烟 0 违例与 order.amount 路径）；**偏差①裁定 sound**（/tmp scratch 探针复现未发布嵌套 module 经根 import registry 解析显式失败——嵌套 moon.work §4.3 up-tree 形为正确钉形，评审①②字面与全树门禁零回退硬冲突时取门禁优先，closure 按此钉形收口）；门禁复跑 exit 0（根全树 1031/988+4/994/1034+2 零变化；成员级 224×4；age-docs/receipt-format/plan-status exit 0 pending-reverify 预期）；snapshot payload=cc35adc60cbc6e2d162f8ebfd0d68e43f65e2bc310335193b17e66721ccb6182 base=5b4b55a9… 无 divergence
## Closure
- dispatch audit #audit-20261228-2026-12-28-2000-wi25-kernel-vertical-slice-plan-1-b3d7f5a8 to wi25kr-closure-auditor
- accepted #audit-20261228-2026-12-28-2000-wi25-kernel-vertical-slice-plan-1-b3d7f5a8: 2026-12-28 closure audit PASS（wi25kr-closure-auditor 冷启动独立，零编辑，异于 plan author/reviewer/executor/reverifier）：snapshot 复现 payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49 base=5b4b55a9… paths=11 与 proof 行逐位一致；实质抽查（嵌套 standalone 形/根 moon.work 零触碰/startup_sequence 直驱零平行 boot/xdefs setup faces 齐/8 测断言族/偏差①裁定 sound——嵌套 moon.work §4.3 钉形）全证实；复跑根 moon check --deny-warn/moon fmt --check/age-docs 三检/check-plan-receipt-format/plan-status --check 全 exit 0，成员级 moon test --target js 224/224；roadmap WI25 勾选 = coordinator 验收后（payload-excluded）。payload=bf8f143bc11a7eeb4046bb08d8239ec2a47642a7df6c5d74f0e17c0a826d4c49 ownership=whole-files



## Deferred But Adjudicated

（性能基准 → 非目标；Web/宿主绑定 → 宿主；更多格式冒烟 → 格式族 roadmap）
