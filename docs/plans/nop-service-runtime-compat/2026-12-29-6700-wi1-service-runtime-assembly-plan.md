---
status: active
mission: nop-service-runtime-compat
work-item: WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-6700-wi1-service-runtime-assembly-plan 运行时装配/启动与 ServiceContext 传播兼容

> Source: `docs/roadmaps/nop-service-runtime-compat-roadmap.md` WI1；Owner: `docs/moonbit-guide/05-nop-platform/kernel-core.md`
> Related: deps 全部已交付（kernel WI2 vfs/WI13/WI21 ioc/WI22 config/WI24 boot + data-service WI9 biz + parity WI1）✓；Deliverable：运行时装配兼容层 + 启动/传播证据。

## Current Baseline

- moon.work 62 members；runner adapter 循环 ✓；先例形：契约扩展+宿主注入+派生面守卫（ndsl1/neng1/ndb1）。
- 契约锚（探针 path@commit，ISS-0045 形 40 字符 pin）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（评审者锚装配顺序/ServiceContext 传播/boot-fail 错误签名逐文件；祖先已验 `git merge-base --is-ancestor`=true）。
- 上游逐文件锚（评审亲验，read-only）：
  - 装配序：`nop-kernel/nop-core/src/main/java/io/nop/core/initialize/CoreInitialization.java:92-128`（initializeTo 按 `order()` 升级执行、`CFG_CORE_MAX_INITIALIZE_LEVEL` 截断）、`CoreConstants.java:198-221`（INITIALIZER_PRIORITY_INTERNAL→REGISTER_VFS→REGISTER_COMPONENT→IOC(=ANALYZE−100)→POST_PROCESS 阶梯）、`nop-core-framework/nop-ioc/src/main/java/io/nop/ioc/initialize/IocCoreInitializer.java:44-77`（IOC order；失败→恢复 parentContainer 后重抛）、`nop-core-framework/nop-ioc/src/main/java/io/nop/ioc/loader/AppBeanContainerLoader.java:76-95/113-176`（merged-beans → auto-config → 各 module `_app.beans` → `main` → `nop.ioc.app-beans-files` 装配序）、`nop-kernel/nop-core/src/main/java/io/nop/core/module/ModuleManager.java:80-104/105-127`（`/_module` 扫描 + enabled/disabled 过滤 + `app.module.yaml`）、`nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopApplication.java:31-78`（run：ShutdownHook 注册 → CoreInitialization.initialize → banner → started log → task → run-success 行）；VFS/xdef 先于 IoC（`INITIALIZER_PRIORITY_REGISTER_VFS` < `INITIALIZER_PRIORITY_IOC`，VirtualFileSystemInitializer）。
  - boot-fail 签名：`CoreInitialization.java:125-128`（`nop.core.initialize-fail` log + destroy() + NopException 重抛，主任务不启动/进程非零退出）、`AppBeanContainerLoader.java:117-119`（`nop.ioc.process-auto-config-fail`）、`NopApplication.java:64-72`（`nop.app.run-success:usedTime=` / ret 分支）。
  - 关闭可观察：`CoreInitialization.java:157-206`（destroy 逆序 per-initializer、per-initializer destroy-fail 记 log 不中断、cleanups、`nop.core.destroy`）、`IocCoreInitializer.java:70-77`（先 stop 后切 parent 指针）、`nop-kernel/nop-commons/src/main/java/io/nop/commons/service/ShutdownHook.java:33-60`。
  - ServiceContext 传播：`nop-kernel/nop-api-core/src/main/java/io/nop/api/core/context/ContextProvider.java:28-66`（volatile provider 两段式注册、get/setContextAttr、runWithTenantId/runWithoutTenantId）、`IContext.java:41-68`（tenantId/userId/locale）、`nop-kernel/nop-core/src/main/java/io/nop/core/context/ServiceContextImpl.java:122-132`（newServiceContextImpl 派生）、`nop-service-framework/nop-biz/src/main/java/io/nop/biz/decorator/TransactionActionDecorator.java:41-45`（txn 传播经 decorator → ITransactionTemplate propagation）。
  - 插件边界：`nop-core-framework/nop-plugin`（声明/激活/状态机）；端口面即已交付 `nop-boot/app` `PluginActivation`/`PluginState` + `nop-plugin` sm。
- 已交付装配面：`modules/nop-ioc`（显式注册表 DI/作用域/生命周期）、`nop-config`（含 WI1 dsl-compat env 映射/优先级/profile/拒绝面）、`nop-boot`（启动/模块装配/生命周期）、`nop-vfs`/`nop-delta`、`nop-biz`（ServiceContext/拦截器/action 调度）——评审者对账既有面 vs 增量（避免重复交付）。
- 交付对账（评审封闭裁决，DELIVERED 不重做）：DELIVERED=`nop-boot/app`（startup_sequence/BootError 四错误/BootPhase config→registry→plugins→app、优先级常量）、`nop-boot/lifecycle`（startup/shutdown/disposers/failed_at）、`nop-config/source`（`config_var_to_env`/`env_to_config_var`、`boot_rejections`/`runtime_rejection`、profile 解析与 wrap）、`nop-ioc` registry/scope/lifecycle、`nop-biz/core`（`ServiceContext{user,tenant,txn_depth,attrs}`、BizDecorator、CrudBiz 五方法）。genuine residue＝端到端装配序列契约投影（VFS→config→IoC→plugin→app 单序列断言）、boot-fail 签名族与「失败恢复 parent + destroy 逆序」关闭语义断言、ServiceContext user/tenant/txn_depth/attrs 经 BizModel.invoke+decorator 全链传播断言、服务面第 2 层配置键（§4.4 第 2 层）默认/覆盖/非法值拒绝接入装配面——均以契约测试承载，DELTA 落 `modules/nop-boot` 新增证据 package，五已交付 module 公共 API 零改动。

## Goals

- 增量落位（评审定：扩展既有 module `modules/nop-boot`（新增证据 package）+ 证据面，不新建 module——naming §4.1 第 4 条「同 module 内加 package」；nop-biz/nop-config/nop-ioc 公共面零改动）：
  - 端到端装配序列契约（VFS/xdef/BizModel/auth/ORM/GraphQL/REST/RPC 装配顺序投影——宿主面以注入闭包承载）；启动/关闭外部可观察行为与 boot-fail 错误签名（对齐 nop-boot 既有错误面）。
  - config/profile 公开服务面配置键的默认/覆盖/非法值拒绝语义（复用 nop-config §4.4 第 2 层面——增量仅服务面键控）。
  - user/tenant/txn/attrs 透传与插件边界（ServiceContext 传播投影 + 插件边界 fail-closed 登记）。
  - 证据：装配序列/传播/boot-fail 签名契约测试族（落 `modules/nop-boot` 证据 package）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 HTTP/RPC/DB 端点（宿主）；新 surface driver（本 WI 证据面优先；roadmap Cross-Cutting 套件单向 oracle：case 扩容/新增 expected 归 `nop-parity-acceptance` 与 Nop 侧流程，本仓不改 suite；装配/传播语义无既有 active driver 面——评审裁定：roadmap 不要求本 WI 新建 driver，契约测试即证据形）；UI。

## Task Route

- Type: `implementation`（运行时装配兼容层 + 证据）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `export PATH="$HOME/.moon/bin:$PATH" && cd modules/nop-boot && moon test --target all` |
| `moon-info` | `cd <模块> && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-service-runtime-compat/2026-12-29-6700-wi1-service-runtime-assembly-plan.md` |

## Phase 1 — 装配契约 + 证据 + 全树验证

Targets: `modules/nop-boot`（新增证据 package）, `docs/moonbit-guide/05-nop-platform/kernel-core.md` 状态同步, 本计划

- [x] Add: 装配序列/传播/boot-fail 签名契约 + 测试 + README/INV 更新。（assembly 证据包 5 文件 + moon.mod additive nop-biz import + module README 包表/依赖/保真表 3 行）
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW：wasm 1928/1928 · wasm-gc 1889=1885+4 · js 1891/1891 · native 1933=1931+2）；`node tools/check-test-counts.mjs 1928,1889,1891,1933` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 装配契约就位、全树四后端绿。（6 契约族 INV-A1~A9 全绿；对基线 1898/1859=1855+4/1861/1903=1901+2 均匀 +30，含并行 norm1 orm-model 同窗增量，零回退）

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nsr1-1-1 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass moon-check-all exec-nsr1-1-2 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass moon-fmt exec-nsr1-1-3 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass moon-test-all exec-nsr1-1-4 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass moon-test-member exec-nsr1-1-5 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass moon-info exec-nsr1-1-6 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass check-test-counts exec-nsr1-1-7 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass age-docs exec-nsr1-1-8 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass check-plan-receipt-format exec-nsr1-1-9 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass plan-check exec-nsr1-1-10 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653
- pass check-log-order exec-nsr1-1-11 exit=0 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653

- payload 0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653 base=bdde0c067bf4739dc50945324dffec864521b475 paths=["docs/logs/2026/12-29.md","docs/plans/nop-service-runtime-compat/2026-12-29-6700-wi1-service-runtime-assembly-plan.md","modules/nop-boot/README.mbt.md","modules/nop-boot/moon.mod","modules/nop-boot/src/assembly/README.mbt.md","modules/nop-boot/src/assembly/assembly.mbt","modules/nop-boot/src/assembly/assembly_test.mbt","modules/nop-boot/src/assembly/moon.pkg"]

## Independence Record

- Plan author: lead · Plan review: nsr1-plan-reviewer · Executor: nsr1-executor · 复审: nsr1-reverifier · Closure audit: nsr1-closure-auditor（互异、冷启动；与 norm1/ndb1/neng1/ndsl1/npar 全部互异）

## Draft Review Record

- dispatch review #review-20261229-6700-wi1-service-runtime-assembly-plan-1-da20cc6a to nsr1-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-6700-wi1-service-runtime-assembly-plan-1-da20cc6a
  （冷启动独立评审者亲写封闭裁决 ①–⑥ 入计划并就地修正：①上游逐文件锚钉定于 Current Baseline 新节（CoreInitialization.java:92-128/125-128/157-206、CoreConstants.java:198-221、IocCoreInitializer.java:44-77/70-77、AppBeanContainerLoader.java:76-95/113-176/117-119、ModuleManager.java:80-104/105-127、NopApplication.java:31-78/64-72、ContextProvider.java:28-66、IContext.java:41-68、ServiceContextImpl.java:122-132、TransactionActionDecorator.java:41-45、ShutdownHook.java:33-60；探针 pin 祖先已验 `merge-base --is-ancestor`=true）；②DELIVERED vs DELTA 对账钉定——nop-boot app/lifecycle、nop-config env/拒绝/profile、nop-ioc registry、nop-biz ServiceContext 面不重做，genuine residue=端到端装配序列投影+boot-fail/关闭语义断言+传播全链断言+服务面第 2 层键接入，均以契约测试承载；③落位 module=既有 `modules/nop-boot` 新增证据 package（naming §4.1 第 4 条），不新建 module，五已交付 module 公共 API 零改动，`moon-test-member` 占位符已修为 nop-boot 成员级命令、Phase 1 Targets 已实化；④证据形=契约测试族；Non-Goals 增补裁定依据——suite 单向 oracle 下 case 扩容归 nop-parity-acceptance，装配/传播无既有 active driver 面，roadmap 不要求本 WI 新建 driver；⑤排除面确认：真实端点/宿主、UI；⑥工作量裁决=单一 work item 不拆分：增量集中于 nop-boot 一模块证据 package，远低于拆分阈值，phases 1-2 两相就序。keys/Non-Goals/Independence（nsr1-* 五方互异）/probe pin/Verification placement note 均就序。）

## Execution

- Executor: nsr1-executor

- 2026-12-29（nsr1-executor，冷启动独立执行者）：DELTA 落位既有 `modules/nop-boot` 新增证据包 `src/assembly/`（naming §4.1 第 4 条同 module 加 package；五已交付 module 公共 API 零改动——nop-biz 仅被消费，nop-config/nop-ioc/nop-plugin 零触碰；`moon.mod` additive 一行 `entropy-cloud/nop-biz@0.1.0`）。上游探针 read-only `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（`git merge-base --is-ancestor`=true 亲验；逐文件 cite 见 assembly.mbt 包头注）。交付面（6 契约族，宿主面全部注入闭包承载）：①装配序列投影——`CoreStep` 闭包 initializer + `initialize_sequence`（CoreInitialization.java:92-128 initializeTo：order 升序稳定推进、`order()<=fromLevel` 跳过、`CFG_CORE_MAX_INITIALIZE_LEVEL` 显式 skip 面、level 逐 initializer 推进——同 order 首个运行后 level=order、后续同 order 命中 continue 分支跳过，测试钉定该同构语义）+ 优先级阶梯 INV-A1（app 包未交付的 POST_PROCESS=5000+100 局部钉定）+ `bean_load_sequence`（AppBeanContainerLoader.java:76-95/113-176：merged 命中单源→auto-config→各 module `_app.beans`→main→csv 空段丢弃）+ `module_scan`（ModuleManager.java:80-104/105-127：disabled 跳过、enabled 非空 allow-list、空集=allow-all、TreeMap 逐码点字典序、app.module.yaml 缺省 version=1.0）；②boot-fail 签名——`nop.core.initialize-fail` sink 记录 + 已运行前缀真逆序 destroy（失败者不 destroy）+ 原错误重抛（:125-128）+ `run_ioc_step`（IocCoreInitializer.java:44-77 失败→parent 恢复→重抛）+ `destroy_ioc_step`（先 stop 后切 parent，:70-77）——错误面对齐已交付 `@app.BootError` 四变体；③关闭语义——`destroy_sequence`（真逆序、order>level 跳过、per-destroy-fail 记 `nop.core.destroy-initializer-fail` 不中断、cleanups 逐个守护、`nop.core.destroy` 收尾，:157-206）+ `ShutdownRunner`（ShutdownHook.java:33-60 destroyed-once + (priority,登记序) 有序 disposables）；④ServiceContext 全链传播——`CtxProvider`（ContextProvider.java:28-66 两段式注册 fail-closed：重复非 null→EAlreadyInitialized、注销后→ENotInitialized、setContextAttr getOrCreateContext、run-with/without-tenant-id 恢复原值）+ `txn_decorator`（TransactionActionDecorator.java:41-45：最小 order 最外层、txn_depth+1 派生下传、外层原 ctx 不变）经已交付 `@biz.apply_decorators` 全链断言 user/tenant/txn_depth/attrs；⑤§4.4 第 2 层服务面键——`service_plane_config_vars` 四键（nop.orm.init-database-schema Boolean BootEager + nop.profile/nop.web.render-mode/nop.datasource.jdbc-url String RuntimeLazy）默认放行/覆盖合法/`yes` 非法值 boot 期 var-convert-to-type-fail 拒绝/RuntimeLazy boot 期不读惰性契约，机制复用已交付 nop-config TypedConfigVar/boot_rejections/runtime_rejection 零重做；⑥插件边界 fail-closed——gate 不满足→LOADED（非 FAILED 不静默激活）、gate 满足→六态机全段、非法迁移类型化 PluginError 拒绝、app.PluginActivation 面同构。工具链事实两记：内建 `sort_by` mis-sort 复现（本包 5 元输入实测错序）→ 包内插入排序（nop-stream sortutil/nop-vfs lex_cmp 先例，lesson-14）；本版 core `String` 内建序长度优先 → TreeMap 字典序显式逐码点 lex_cmp（Java String.compareTo 投影）。README/INV：assembly 包 README + module README 包表/依赖/保真表 3 行同步；`moon info` mbti 新生（其余包零 diff）。测试 10 块全绿（wasm 1928/1928 · wasm-gc 1889=1885+4 · js 1891/1891 · native 1933=1931+2，对基线均匀 +30，含并行 norm1 orm-model 同窗增量，零回退）。偏差：①moon.mod additive 一行 nop-biz import（传播契约消费所需，超初步 touch surface 一项，naming 先例 ndsl1/neng1 同形）；②Phase 2 复审未自签——归 nsr1-reverifier。未 commit（交付归 coordinator）。

- 2026-12-29：收口期 P1 修正（复审轮-1 #reverify-nsr1-reverifier-1-ee0010d4 发现）：initialize_loop 同 order 跳过投影偏离上游固定 fromLevel 语义（CoreInitialization:100 `int fromLevel = initializationLevel` 循环前一次性捕获，同 order initializer 全部运行；port 误用逐 initializer 推进 level 致第二条同序被跳过且 INV-A2 以误读钉定）——已修：initialize_loop 改固定 from_level 比较+INV-A2 重钉（ran=[config,vfs,ioc-b,ioc-a]、skipped_below=[]）+计划裁决⑤文字订正；member js 1891/1891 绿；归 nsr1-reverifier 轮-2 复核

- 2026-12-29：复审 pass #reverify-nsr1-reverifier-2-775d45d7（nsr1-reverifier 轮-2 零编辑）：P1 同 order 跳过误读已修闭环（initialize_loop 改固定 from_level=CoreInitialization:100 同构、INV-A2 重钉 ran=[config,vfs,ioc-b,ioc-a]/skipped_below=[]、计划「收口期 P1 修正」就位）；四后端复跑 1928/1889=1885+4/1891/1933=1931+2 全绿；check/fmt/info/age-docs/receipt-format/test-counts/log-order/plan-status 全 exit=0；计数归账订正：assembly 包实 13 test 块（executor 记 10 不准确，P3 prose 随本回执订正）；轮-2 快照 775d45d7c1a34563558ccc3feed6bb6a2308c46a56a5a45b5f1a8d5b2e72dfea base=bdde0c06（Verification 回施行 ee0010d4 按 lesson-10 收口续期）

## Closure
- dispatch audit #audit-nsr1-closure-auditor-1-0ea70277 to nsr1-closure-auditor
- accepted #audit-nsr1-closure-auditor-1-0ea70277: 2026-12-29 WI1 运行时装配/ServiceContext 传播兼容 冷启动独立收口审计 pass（nsr1-closure-auditor 冷启动零编辑，五方互异，HEAD bcd9d49）：snapshot 8 声明路径逐位复现 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653 base=bdde0c06（收口前 proof 行规范形重写+Phase-2 勾选=本编辑；ee0010d4 为执行/轮-1 时点历史值，775d45d7 为轮-2 复核值——lesson-10 renewal 链在 Execution）；实质抽检全 pass（initialize_loop 固定 from_level 语义 assembly.mbt:267-288+INV-A2 重钉 4 条目/skipped_below 空；boot-fail initialize-fail+逆序 destroy+重抛；destroy_sequence 逆序+per-fail 继续；ShutdownRunner；CtxProvider 两段式 fail-closed；txn_decorator 深度下传；service_plane 四键+`yes` boot 拒绝；插件边界 LOADED 非 FAILED+typed PluginError；nop-config 复用零重做 service_plane_boot_rejections→@source.boot_rejections assembly.mbt:712,805-808）；回执面 pass（pass 行语法/落位、fail→fix→pass 链 #reverify-nsr1-reverifier-1-ee0010d4→#reverify-nsr1-reverifier-2-775d45d7、Executor 行、Independence 五方、Draft Review canonical、log WI1 节、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(229 tasks)/scoped fmt/age-docs 三检 exit 0、nop-boot js 1891/1891（assembly 13 块与轮-2 订正一致）；**交付形态偏差登记**：nsr1 交付内容已随并发 norm1 tick commit bcd9d49 落盘（git add -A 扫入——coordinator 操作失误，内容完整性不受影响、快照逐位复现；本计划规范化编辑经普通 commit 落盘，commit-plan --commit 因其余 7 路径无 diff 不可用）。roadmap WI1 勾选 post-commit（payload 外）。 payload=0ea702775c9bfd56e079c6406f4ebb8a7c402154dcf939606084c1f5b54ec653 ownership=whole-files



## Deferred But Adjudicated

（真实端点 → 宿主；新 surface driver → 各自 WI；UI → 宿主）
