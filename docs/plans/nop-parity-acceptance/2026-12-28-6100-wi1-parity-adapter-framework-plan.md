---
status: active
mission: nop-parity-acceptance
work-item: WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-6100-wi1-parity-adapter-framework-plan nop-compat adapter 执行框架（surface/feature/action 分发契约）

> Source: `docs/roadmaps/nop-parity-acceptance-roadmap.md` WI1；Owner: `docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`
> Related: deps = 本家族根（全部能力 roadmap WI1 依赖本项）。**家族根——评审须以 nop-compat-suite 已交付套件（v1.0.0 镜像）为契约锚，严格有界：框架分发音面，不做具体 surface 实现。**

## Current Baseline

- moon.work 62 members；原 10 roadmap 全部收口（22 module/502 测试）。
- **契约锚（镜像钉定，ISS-0045 path@pin 形）**：`nop-compat/suite/` 固定只读镜像 v1.0.0，suiteDigest `bbd87ae8b111e5fc68de34d1dc7ef9eabc623e5d213f003d21172211e373f999`；9 surface 全集（suite.json/case-1.json enum）；case 键控 `<surface>:<feature>#<scenario>`；14 份 driver 契约清单（逐文件引用由执行者落地）。状态模型（pass/fail/not-run/error+reason 三枚举+聚合 fail>error>not-run>pass）已在 runner report.mbt/schema/report-1.json——WI1 复用，WI2 独占矩阵 override/carrier/report CI（不得预实现）。embed/registry 再生义务：tools/embed-suite.mjs（不手改生成物）。
- 上游/镜像锚：`nop-compat/suite/` 固定只读镜像（canonical 归 nop-entropy）；评审者探明 suite 的 driver 契约面（surface/feature/action 分类、case 格式、报告面）——逐文件引用。

## Goals

- **扩展已交付 `nop-compat/runner/`**（roadmap WI1 Deliverable 明文；不新建 module、不重实现比较语义——复用 runner 核心 compare/assert/report/矩阵派生），新增：
  - adapter 执行循环：surface/feature/action 三层分发（按 runner `adapter_spi.mbt` 既有 `Driver` trait（supports/execute，DriverRequest/DriverOutput，Err→unsupported-backend）接执行循环；14 份 driver 契约清单注册）
- 发布要件：runner 包内 INV 注记 + README 更新（执行循环面+降级表：真实外部系统调用=宿主；IO=宿主）；runner 非 moon.work member（仅 moon.pkg）——member keys 改 `cd nop-compat/runner`；全树门禁不回退；Nop 侧零触碰；生成物经 tools/embed-suite.mjs 再生（不手改）。

## Non-Goals

- 具体 surface driver 实现（各能力 roadmap）；外部系统 IO（宿主）；报告渲染 UI（宿主）；矩阵 override/carrier/report CI（WI2 独占）。

## Task Route

- Type: `implementation`（扩展既有 `nop-compat/runner/` 包：adapter 分发执行循环）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && moon test --target all` |
| `moon-info` | `cd nop-compat/runner && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-parity-acceptance/2026-12-28-6100-wi1-parity-adapter-framework-plan.md` |

## Phase 1 — 框架包 + 全树验证

Targets: `nop-compat/runner/**`, owner doc 状态同步, 本计划

- [x] Add: runner 包内 adapter 执行循环文件（分发/注册/执行）+ 测试 + README/INV 更新（runner 已存在，非脚手架）
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 框架包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照 suite 契约逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-npar1-1-1 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass moon-check-all exec-npar1-1-2 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass moon-fmt exec-npar1-1-3 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass moon-test-all exec-npar1-1-4 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass moon-test-member exec-npar1-1-5 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass moon-info exec-npar1-1-6 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass age-docs exec-npar1-1-7 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass plan-check exec-npar1-1-8 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass check-plan-receipt-format exec-npar1-1-9 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass check-test-counts exec-npar1-1-10 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- pass check-log-order exec-npar1-1-11 exit=0 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc
- payload a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc base=f40c7eeaf218851ff7f2a759d0997e5917847e6d paths=["docs/logs/2026/12-28.md","docs/plans/nop-parity-acceptance/2026-12-28-6100-wi1-parity-adapter-framework-plan.md","nop-compat/runner/adapter_exec_tests.mbt","nop-compat/runner/adapter_exec.mbt","nop-compat/runner/adapter_registry.mbt","nop-compat/runner/README.md"]

RAW 尾行（`moon test --target <t> | tail -1`）：

- 全树：wasm `Total tests: 1846, passed: 1846, failed: 0.` · wasm-gc `Total tests: 1807, passed: 1803, failed: 0, unsupported: 4.` · js `Total tests: 1809, passed: 1809, failed: 0.` · native `Total tests: 1851, passed: 1849, failed: 0, unsupported: 2.`（= 基线 1831/1792=1788+4/1794/1836=1834+2，均匀 +15 新 runner 测试，零回退）
- 成员级（`cd nop-compat/runner`，非 moon.work member）：四后端 RAW 同数 1846/1807=1803+4/1809/1851=1849+2 uniform 绿。

## Execution

- Executor: npar1-executor

2026-12-29（npar1-executor，冷启动执行）：

- **交付面**：扩展既有 `nop-compat/runner/` 包（仅 moon.pkg，非 moon.work member——零新增 member、零新建 module），新增三文件：`adapter_registry.mbt`（注册层——`DriverRegistry` 按 `<surface>:<feature>` 键控；`declare_contracts` 只从解析后 `suite.json` drivers 列表声明契约，泛型 `register[T : Driver]` 闭包捕获 `supports`/`execute` 成 uniform slot（无 trait object）；未声明契约注册、重复注册、lookup、`missing_contracts`/`is_fully_registered`；INV-WI1-R1/R2）+ `adapter_exec.mbt`（执行层——`suite_digest_pinned`/`suite_version_pinned`/`check_suite_pin` v1.0.0 镜像守卫（digest `bbd87ae8…f999` 漂移即 error）；`run_step` 三层分发=registry lookup → 既有 `adapter_spi.mbt` `Driver` trait `supports`/`execute`（不支持 action=类型化 Err→not-run unsupported-backend）→ 比较层；`run_case` 经既有 `report.mbt` `step_result`/`case_result`/`case_status_of_steps` 折叠，聚合冻结 fail > error > not-run > pass，not-run 携首因 reason；INV-WI1-E1~E4）+ `adapter_exec_tests.mbt`（15 例白盒内联夹具：14 契约声明/注册/查重/未声明拒绝/全量注册、pin 镜像与漂移拒绝、happy-path 聚合、step 序分发、fail/unsupported-backend/host-unavailable/error/not-run 降级族、text-exact 无 raw、裸 slot dispatch）。
- **14 份 driver 契约逐文件引用**（`suite.json` drivers + `suite/drivers/`，registry 由 suite manifest 驱动声明，14/14 覆盖测试钉定）：`drivers/dsl/xdef.md`、`drivers/dsl/xdsl.md`、`drivers/dsl/xmeta.md`、`drivers/dsl/xlang.md`、`drivers/dsl/xpl.md`、`drivers/dsl/orm.md`、`drivers/dsl/api-model.md`、`drivers/config/bootstrap.md`、`drivers/graphql/Query.md`、`drivers/http/REST.md`、`drivers/rpc/jsonrpc.md`、`drivers/cli/convert.md`、`drivers/cli/db-migration.md`、`drivers/storage/entity-storage.md`（路径形态 `drivers/<surface>/<feature>.md` 由 suite parser 钉定）；9 surface 全集 `http/graphql/rpc/dsl/config/storage/format/protocol/cli` 经 pin 测试断言 `surfaces.length()==9`；case 键控 `<surface>:<feature>#<scenario>` 由既有 `decompose_case_id`/`case_dir_of` 复用承载。
- **复用声明（零重实现）**：四 comparator（`json_normalized_excluding`/`text_exact`/`bytes_exact`/`numeric_close`）与 8 类断言（`eval_assertions`）全部为 `compare.mbt`/`assert.mbt` 既有 pub 面调用；状态/原因词汇与聚合为 `report.mbt` 既有面；suite/case 解析为 `suite_model.mbt`/`case_model.mbt` 既有面。WI2 独占矩阵 override/carrier/report CI 零预实现（Non-Goals 逐字遵守）；embed/registry 生成物零触碰（无语料变更，embed-suite.mjs 再生义务未触发）。
- **发布要件**：README 模块表补 `adapter_registry.mbt`/`adapter_exec.mbt` 两行 + 新增「降级表（WI1 执行循环，frozen report model）」节（真实外部系统调用=宿主；IO=宿主）+ 测试节补 15 例说明；INV 注记以 INV-WI1-R1/R2、INV-WI1-E1~E4 形落在两新文件头注；`moon info` mbti 再生（gitignored 生成面，二次运行无 diff）。执行者清理：Current Baseline 残留修订说明「标题年份与文件名 6100 对齐」已删（iteration-3 非阻塞残留项落地）。
- **偏差登记**：①`numeric-close` 作为 comparator 时 expected 文件承载容差信封 `{value, absolute?, ulp?, relative?}`（与断言参数形同构）——框架级约定；语料 227 个 case 实测 comparator 全部 `json-normalized`，该面未被真实语料触达；②Phase 2 独立复审不自签——复审框留空，回执归 npar1-reverifier（Phase 2 复审/Exit Criteria 复审 pass 两框与 Proof 由复审者落）；③roadmap WI1 勾选与 DAR 行未动（post-acceptance 归 coordinator）；④未 commit（指令约束）。


- 2026-12-29：复审 pass #reverify-npar1-reverifier-1-738efbd4（npar1-reverifier 冷启动独立，零编辑）：契约锚自证（亲解析 suite.json：9 surfaces+恰 14 driver 契约+suiteDigest bbd87ae8b111…f999 全 hex 匹配）；registry 键 `<surface>:<feature>` 仅从解析后 drivers 声明+未声明/重复声明/重复注册三 Err（无静默覆盖）+register[T:Driver] 闭包捕获；执行循环三层分发=lookup→既有 Driver trait（Err→not-run(unsupported-backend) typed）→比较层；**比较/断言零重实现**（逐个核对 compare.mbt 四比较器+assert.mbt eval_assertions/resolve_pointer 既有 pub 面）；状态折叠复用 report.mbt（聚合 fail>error>not-run>pass 冻结 :92-110 亲读）；pin 双检 digest+version 漂移=error；**WI2 未预实现**（grep 三新文件零实现代码，仅边界声明注释）；偏差①-④成立；实质抽查 pass；门禁全复跑 exit 0（1846/1807=1803+4/1809/1851=1849+2、runner 级同数、moon info 双跑零 diff、counts/log-order）；snapshot 零 divergence payload=738efbd46561f231048b2f1718cb337993ddcb59b49ffe8780a92eb441569303 base=f40c7eeaf218851ff7f2a759d0997e5917847e6d
## Independence Record

- Plan author: lead · Plan review: npar1-plan-reviewer · Executor: npar1-executor · 复审: npar1-reverifier · Closure audit: npar1-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-6100-wi1-parity-adapter-framework-plan-1-a5bffb5d to npar1-plan-reviewer
- 2026-12-28：iteration 1，共识 reject #review-20261228-6100-wi1-parity-adapter-framework-plan-1-a5bffb5d
  （冷启动独立评审，对照 roadmap WI1 行 + `nop-compat/suite/` 只读镜像逐文件 + `nop-compat/runner/` 已交付核心。REQUIRED 修正项：①交付面重锚——roadmap WI1 Deliverable 明文为 `nop-compat/runner/` adapter 执行框架 + 自测，且明令「复用已交付 runner 核心的四 comparator/断言/report/矩阵派生……adapter 只接 driver 执行、不重实现比较语义」；本计划改为新建 `modules/nop-compat-adapter/` 独立 module，与 roadmap 冲突，并与 `nop-compat/runner/README.md` 边界条款「不把兼容性测试混入已发布的 MoonBit `nop-*` 运行时 module」抵触——交付面必须改回扩展 `nop-compat/runner/`（新增 adapter 执行文件 + 自测），不新建 module。②moon.work 第 63 member 裁决为假：`nop-compat/runner/` 仅含 `moon.pkg` 无 `moon.mod`，实测不在 moon.work members（grep 零命中）；目标/verify key（`moon-test-member`/`moon-info` 的 `cd modules/nop-compat-adapter`）须改为 `cd nop-compat/runner`，并保持「不新增 moon.work member」。③套件契约钉定缺失：Current Baseline 须钉镜像 pin（`nop-compat/suite/` v1.0.0 只读镜像，suiteDigest `bbd87ae8b111e5fc68de34d1dc7ef9eabc623e5d213f003d21172211e373f999`，ISS-0045 path@pin 形）并按镜像逐文件钉契约面：9 surface 全集 `http/graphql/rpc/dsl/config/storage/format/protocol/cli`（`suite/suite.json` surfaces + `schema/case-1.json` surface enum）；case 键控 `id = <surface>:<feature>#<scenario>`、step 契约 action/input(root,entry,params)/expected(file+comparator)/assertions(8 类闭词汇)/codeChecks/bindings(严格更早 step)（`schema/case-1.json`）；14 份 driver 契约（dsl xdef/xdsl/xmeta/xlang/xpl/orm/api-model、graphql/Query、http/REST、rpc/jsonrpc、config/bootstrap、cli/convert、cli/db-migration、storage/entity-storage，`suite.json` drivers + `suite/drivers/`）。④driver 契约形状钉定：以 runner 已交付 SPI 为准（`nop-compat/runner/adapter_spi.mbt`）——`Driver` trait `supports(surface,feature,action)` + `execute(DriverRequest{surface,feature,action,params,files}) -> Result[DriverOutput{status,body,raw},String]`，不支持 action=类型化 Err→`unsupported-backend`；比较语义（四 comparator `json-normalized`/`text-exact`/`bytes-exact`/`numeric-close` + 8 类断言 + JSON Pointer）全在 runner `compare.mbt`/`assert.mbt`，本 WI 只接执行循环，禁重实现。⑤状态模型钉定且划清 WI1/WI2 边界：`pass|fail|not-run|error` 闭词汇、`not-run` 必带 reason ∈ `host-unavailable|unsupported-backend|missing-capability`、聚合优先级冻结 fail > error > not-run > pass（`schema/report-1.json` + runner `report.mbt` 已实现）——WI1 只复用 runner Status/Reason/report 模型，WI2 独占 support-matrix override、carrier 唯一性、report-cli/CI 接入，本计划不得预实现。⑥embed/registry 同步义务补入：触及 embed 表/registry 时经 `tools/embed-suite.mjs` 再生、不手改生成物（roadmap WI1 行明令；runner `embed.mbt`/`registry_generated.mbt` doctrine）。确认项：标题 `6000` vs 文件名 `6100` 一并修正；Non-Goals/exclusions 合规（具体 driver=各能力 roadmap、IO 宿主、报告渲染=宿主）；deps reality 合规（镜像只读、无模块 import，消费走 embed/FsReader）；independence 五方互异；`## Verification` 占位说明保留。修正后按同人复审通道 iteration 2 重报。）
- dispatch review #review-20261228-6100-wi1-parity-adapter-framework-plan-2-3b7d3226 to npar1-plan-reviewer
- 2026-12-28：iteration 2，共识 reject #review-20261228-6100-wi1-parity-adapter-framework-plan-2-3b7d3226
  （同人复审：6 项 REQUIRED 主体落地确认——交付面重锚 Goals（扩展 `nop-compat/runner/`、复用核心、不重实现比较语义）、member keys `cd nop-compat/runner`、Targets `nop-compat/runner/**`、契约锚钉定（v1.0.0 digest + 9 surface + case 键控 + 14 契约清单）、WI1/WI2 边界入 Non-Goals、embed 再生义务——均已核实。残留 3 处与已修正事实直接矛盾的旧文案，必修后才能交执行者：⑦Related 行（`> Related:`）仍写「moon.work 第 63 member」，与 Goals/发布要件「runner 非 moon.work member」矛盾——删该短语；⑧Phase 1 Add 条目仍写「脚手架 + moon.work 第 63 member + …」，是会误导执行者的错误执行指令——改为「runner 内 adapter 执行循环文件 + 自测 + README/INV 更新」，删 member/脚手架措辞（runner 已存在非脚手架）；⑨Task Route 仍写「Type: implementation（新 module：adapter 分发框架）」——改「（既有 `nop-compat/runner/` 包扩展：adapter 分发执行循环）」。另两处非阻塞注记：Current Baseline 内 digest 建议写全 64 hex（`bbd87ae8b111e5fc68de34d1dc7ef9eabc623e5d213f003d21172211e373f999`）而非 `…` 缩略，供 WI3 digest 守卫直接对账；baseline 内「标题年份与文件名 6100 对齐」是修订说明非事实，宜并入评审记录或删除。修正 ⑦⑧⑨ 后 iteration 3 重报，预期 pass。）
- dispatch review #review-20261228-6100-wi1-parity-adapter-framework-plan-3-77d3d47d to npar1-plan-reviewer
- 2026-12-28：iteration 3，共识 pass #review-20261228-6100-wi1-parity-adapter-framework-plan-3-77d3d47d
  （同人复审：iteration-2 全部 3 项 REQUIRED 残留 ⑦⑧⑨ 实文核实落地——Related 行已删「moon.work 第 63 member」短语、Phase 1 Add 已改「runner 包内 adapter 执行循环文件（分发/注册/执行）+ 测试 + README/INV 更新（runner 已存在，非脚手架）」、Task Route 已改「扩展既有 nop-compat/runner/ 包：adapter 分发执行循环」；digest 注记 (a) 全 64 hex 已核实。残余一处非阻塞：baseline 末尾修订说明「标题年份与文件名 6100 对齐」实文仍在（lead 报告已删，实测未删）——不阻塞 pass，执行者落 Phase 1 时顺手删除或并入评审记录即可。全文一致性终核：交付面=扩展 nop-compat/runner/（roadmap WI1 Deliverable 明文）、比较语义复用核心、member keys/Targets 一致、契约锚（v1.0.0 + digest bbd87ae8…f999 全 hex + 9 surface + case 键控 + 14 契约）、WI1/WI2 边界入 Non-Goals、embed 再生义务、independence 互异——全部合规，pass。）


## Closure
- dispatch audit #audit-npar1-closure-auditor-1-a678385f to npar1-closure-auditor
- accepted #audit-npar1-closure-auditor-1-a678385f: 2026-12-29 WI1 nop-compat/runner adapter 执行循环 冷启动独立收口审计 pass（npar1-closure-auditor 零编辑，HEAD f40c7eea）：snapshot 6 声明路径逐位复现 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc base=f40c7eea（复审回执后 coordinator 勾 Phase-2 框+回执散文 lesson-10 renewal，738efbd4 为执行/复审时点历史值）；实质抽检全 pass（contract_key `<surface>:<feature>`+declare_contracts 三 Err 形 adapter_registry.mbt:65-112；分发仅触既有 compare.mbt 四比较器/report.mbt step_result·case_result/adapter_spi Driver trait——零重实现+WI2 面 grep 仅边界注释；check_suite_pin 双检 digest+version adapter_exec.mbt:47-56；独立解析 suite.json：恰 9 surfaces+恰 14 drivers+digest bbd87ae8b111…f999+version 1.0.0 全吻合）；回执面 pass（11 pass 行语法/落位、复审回执 #reverify-npar1-reverifier-1-738efbd4、Draft Review 3 iteration canonical（a5bffb5d reject/3b7d3226 reject/77d3d47d pass）、Executor/Independence 五方互异、log WI1 节、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、js 1809/1809 绿（+15）。roadmap WI1 勾选 post-commit（payload 外）。 payload=a678385f4df24a9cf218b113f5f26e2b358f61c7237adaf198b25514ad1f6abc ownership=whole-files



## Deferred But Adjudicated

（具体 surface driver → 各能力 roadmap；外部 IO → 宿主；报告渲染 → 宿主）
