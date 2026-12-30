---
status: active
mission: nop-model-compat
work-item: WI14
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-11800-wi14-model-resource-config-families-plan 资源/配置模型族全量兼容覆盖

> 来源: `docs/roadmaps/nop-model-compat-roadmap.md` WI14（全行实读）；Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.2；Deliverable: 资源/配置模型族兼容证据链；deps: WI1 ✓。
> 切片义务（§2.2 实读）：族清单 dict / i18n / beans / json-config / yaml-config / yml-config；逐族全量加载/校验并保留 `full-load` 口径；beans/json-config/yaml-config/yml-config 的 IoC 配置加载语义归 `nop-service-runtime-compat` WI1，本切片只拥有模型族全量覆盖证据与唯一不支持 carrier；未知 family fail-closed；4-phase 骨架。
> 相关: deps WI1 ✓（inventory/哈希/处置表 harness）；同 roadmap 先例：WI6（核心 XML 四族全量证据链，最近结构模板）✓、WI13 ✓（缺口需求单判定口径消费）。
> 协调者裁定（2026-12-31，lead）：(1) bare WI14；plan-id `11800`（实核空位）。(2) worktree `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`；日志 slug 后缀形。(3) receipt 语法全套：canonical sections；receipt 区 bare prose；Closure accepted 行禁 `findings=` 字面记号（含反引号形）；单条裸 `- Executor:` 行 + 附注缩进 prose；conclusions 落 receipt sections 内；payload converge-then-commit 不动点、64 字符逐 token 复核、被替换旧 hash inventory 扫描（lesson 10 增补规则 dogfood）；base 哈希全长度；折叠声明以 grep 实证。(4) suite 只读、Nop 只读、登记≠覆盖纪律、roadmap WI14 勾选 = coordinator 专属。(5) 审计者排除 = nmod1–nmod5 五 actor + model-wi6-* + mwi7 四 actor + mwi13 四 actor + 跨 roadmap Independence Record 在案 actor + 本计划自有 actor（planner/plan-reviewer/executor/auditor 全互异）；re-audit-until-pass。(6) 零行为变更基线：证据承载以 harness/fixture/corpus 向量为主，仅消费既有加载面，不得为证据面新造生产语义。(7) **OQ1 裁定：pin 处置表重钉归本计划 Phase 1**（WI1 载体口径沿袭的 additive 数据再生，WI14 为该六族证据的 owner work-item——重钉属证据交付前置义务而非跨 WI 越界；构建副本 carrier parity-wi4 规则不变；drift 登记行同步更新；重钉逻辑零变更仅数据面再生，WI8 深审将对重钉 diff 全量复核）。(8) OQ2 裁定：§2.2 旧计数（beans 529/1323）勘误锚落本计划正文（历史叙述面不回改；lesson 18 口径：权威面=inventory 镜像已现值）。(9) OQ3 裁定：六族套件缺口增补留 WI8 深审 findings 通道（§5.3 唯一合法增补）+ WI16 对账携带，本计划不自行扩单。(10) OQ4 裁定：dict 族允许 additive 测试面 wbtest 向量消费既有加载器（零生产代码改动）。(11) OQ5 裁定：i18n 语料非 yaml 语法变体按 WI6 Phase 3 模式执行期定案（唯一 carrier 子集登记而非全量断言）。(12) 门禁基线 = WI13 后现值；测试计数预期零漂移（注释级/数据面改动不改计数；corpus 守卫增测试块则记录实际计数对账）。
> 规划探针（2026-12-31，实探在案，只读）：
> (1) **族计数实探（inventory @ pin `8d1d72abfe`，逐族实数）**：dict 311、i18n 252、beans 506、json-config 108、yaml-config 99、yml-config 24，合计 **6 families / 1300 items**。§2.2 原文「beans 529 / 共 1323 items」为 pin `5b0e96ca` 时代计数——按 WI13 需求单 §1.4 权威口径取现值，旧计数偏差如实登记（裁定 8）。
> (2) **runner 处置表实态**：六族行均已存在（owner = `nop-model-compat WI14`；classes 均 `full-load`、carrier 均空）——WI1 已钉处置口径，本计划交付六族全量加载/校验证据填实行。**当前 `model_inventory_data.mbt`/`reconcile-model-families.mjs`/`check-model-hashes.mjs` 仍钉 `5b0e96ca/11008`，对 v1.1.0 镜像实跑 exit 1（total 11008 != 10925；beans 529→506、xdef 358→368、xmeta 1028→1033 等行漂移）**——裁定 (7) 前置义务。
> (3) **MoonBit 侧加载面实探**：dict 族真实加载器 `modules/nop-datav/src/dict`（`dict_model_from_yaml`/DictError fail-closed）；yaml/json 语法底座 `modules/nop-serialization`；IoC 运行时 `modules/nop-ioc`（OUT）；i18n 无专用 module → 除 dict 外各族按 WI6 先例「外部可观察加载/解析/校验面」诚实范围交付。
> (4) **套件实态**：dsl surface 零 dict/i18n/beans/config feature 键——六族套件侧零 case；WI13 需求单 GAP 行不覆盖本六族（诚实消费结论：消费其判定/契约口径，不伪称关闭 GAP 行）。

## Current Baseline

- 固定 pin `8d1d72abfe…` inventory（v1.1.0 镜像，10925 items / 49 families）六族实测：dict 311、i18n 252、beans 506、json-config 108、yaml-config 99、yml-config 24 = 1300 items。
- 既有 harness（WI1 交付）：`reconcile-model-families.mjs`（三方对账、未知 family fail-closed）、`check-model-hashes.mjs`（src 逐项 sha256 守卫）、`check-inventory.mjs`、runner `model_inventory_check()` 49 族不变量。**当前对 v1.1.0 均 drift（pin 5b0e96ca 数据面）**——裁定 (7) 前置义务。
- 证据承载先例：WI6 全量 corpus harness 形态（生成器 verbatim 嵌入 + FIPS 180-4 sha256 本地面 + `EXPECTED_*_COUNT/_SRC_COUNT/_BUILD_COUNT` 三方恒等守卫 + 四类负例 + 构建副本 count-only carrier parity-wi4），生成器 `nop-compat/tools/gen-model-xml-corpus.mjs` 可扩族复用。
- MoonBit 加载面：dict 族真实加载器在树；yaml/json 底座 `nop-serialization`；IoC OUT。
- 套件镜像规则：v1.1.0 只读；dsl surface 零本六族 feature；登记≠覆盖按 WI13 需求单 §1.2。
- 门禁基线：main HEAD（WI13 后）现值；测试计数预期零漂移（裁定 12）。
- ISS-0054 边界：本切片六族不依赖 kernel-cli 注册通道；零 channel-gap 新行。

## Goals

- **pin 对账闭合（前置）**：处置表重钉至 inventory `8d1d72abfe`（49 行计数全量按现值再生，additive 数据面；owner 标签保持 `nop-model-compat WI14`），三工具/守卫 exit 0；旧 pin 计数退役勘误锚落本计划正文。
- **六族 1300 items 全量逐文件加载/校验证据链**（dict 311 / i18n 252 / beans 506 / json-config 108 / yaml-config 99 / yml-config 24），保留 `full-load`：dict = 真实加载器逐文件向量 + corpus 守卫双层；i18n/yaml/yml/json/beans = WI6 先例外部可观察面 + `EXPECTED_*` fail-closed 守卫 + 四类负例；**不落 IoC 装配/求值语义**（OUT 边界文字钉死）。
- **不支持子集唯一 carrier**：逐项裁定不可加载/不支持项，每个记唯一 carrier（Decision 正文 + WI16 forward-booking 升旗），0 未裁定项；未知 family fail-closed 负例覆盖六族通道。
- **登记边界 fail-loud**：suite 零字节；套件侧六族零 case 事实如实登记（Deferred 分类项先例形）；WI13 GAP 行不覆盖本六族——消费判定/语料口径，不伪称关闭 GAP 行。
- 发布要件：四后端全绿不回退、全树门禁不回退、涉及 README/mbti 更新、Nop 侧与 suite 零触碰。

## Non-Goals

- suite 镜像任何新增/修改（登记缺口走 WI13 §5.3 增补通道 + parity 扩容通道）。
- beans/config 四族 IoC 配置加载语义（归 nop-service-runtime-compat WI1）；dict 运行时转换消费面。
- Nop 参考实现任何代码变更；Nop 侧全程只读。
- inventory 全量重算与重钉（v1.1.0 镜像即权威）。
- 其余 43 族（WI2–WI7、WI15–WI17、跨 roadmap carrier 承接）。
- roadmap 任何勾选变更（coordinator 专属）。

## Task Route

- Type: `implementation`（模型族全量加载/校验证据 harness 与向量化 + 处置表 pin 重钉数据再生）
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` §2.2、`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5、`docs/architecture/nop-compat-suite.md`、`docs/requirements/nop-model-dsl-surface-gap-requirements.md` §1/§3（消费）
- Skill Selection Basis: `nop-git`；切片边界已由 §2.2 钉死。

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all`（实际 member 路径 = `nop-compat/runner`，Phase 1 回填） |
| `moon-info` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon info`（实际 member 路径 = `nop-compat/runner`，Phase 1 回填） |
| `reconcile-model-families` | `node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-model-hashes` | `node nop-compat/tools/check-model-hashes.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-inventory`（scoped，见 Deferred 通道载体项） | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-11800-wi14-model-resource-config-families-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat/2026-12-31-11800-wi14-model-resource-config-families-plan.md` |
| `check-log-order` | `node tools/check-log-order.mjs` |

环境前置：nopDir 共享 worktree 只读消费；无需 PostgreSQL；无端口/秘钥。

## Phase 1 — pin 重钉闭合 + dict + i18n 两族全量加载/校验证据

Targets: `nop-compat/runner/model_inventory_data.mbt`、`nop-compat/tools/`（生成器扩族）、`nop-compat/runner/`（corpus/wbtest 落位）、`modules/nop-datav`（只读消费向量）、本计划
Skill: `nop-git`

- [x] Decision: 裁定 (7) 重钉载体与范围钉死（含评审 O-1：inventory 头 nopDir 字段与门禁实跑目录对齐；O-2：勘误锚正文同时覆盖 roadmap WI1 行「11008」叙述面偏差）——处置表 49 行计数全量按 inventory `8d1d72abfe` 现值再生（生成/校验逻辑零变更，additive 数据面）；dict/i18n 证据落位模块与 harness 形态钉死；回填 `moon-test-member`/`moon-info` 实际 member 路径。（裁定记录见 Execution 附注。）
- [x] Add: 处置表重钉后三方恒等实证实跑：`reconcile-model-families`/`check-model-hashes`（v1.1.0 nopDir）exit 0、`model_inventory_check()` 绿；旧 pin 计数退役勘误锚落本计划正文。
- [x] Add: dict 族可检出 src 项逐文件加载向量（真实加载器 + inventory sha256 钉定）+ `EXPECTED_DICT_COUNT/SRC/BUILD` fail-closed 守卫；i18n 族同形 corpus 向量 + 守卫（OQ5 执行期定案）。
- [x] Proof: 两族全量测试绿 + 负例红路实测（计数漂移、缺文件、哈希不符、畸形/不可加载各至少一次）；门禁四键 exit 0。

Exit Criteria:

- [x] pin 对账闭合：三工具/守卫对 v1.1.0 inventory exit 0，勘误锚在案。
- [x] dict 311 / i18n 252 全量证据落地，计数三方恒等，fail-closed 负例红。
- [x] `docs/logs/` 决策项记入。

## Phase 2 — json-config + yaml-config + yml-config 三族全量加载/校验与 IoC 边界对账

Targets: `nop-compat/runner/`、`modules/nop-serialization`（只读消费）、本计划
Skill: none

- [x] Decision: 三 config 族加载口径钉死——外部可观察面与 OUT 边界（IoC 归 service-runtime WI1）文字钉死记入计划正文；语料形态与生成器扩族方式钉死。（裁定记录见 Execution 附注。）
- [x] Add: json-config 108 / yaml-config 99 / yml-config 24 逐文件加载向量 + 各族 `EXPECTED_*` fail-closed 守卫（构建副本 count-only carrier）。
- [x] Proof: 三族全量测试绿 + 四类负例实测；IoC 边界与处置表行附注逐行一致；门禁四键 exit 0。

Exit Criteria:

- [x] 三 config 族全量证据落地，计数恒等，IoC 边界钉死未回吞。
- [x] `docs/logs/` 按需记入。

## Phase 3 — beans 族全量证据 + 六族闭合

Targets: `nop-compat/runner/`、`nop-compat/tools/`、本计划
Skill: none

- [x] Decision: beans 族 506 项全量加载口径钉死；六族不可加载/不支持项逐项裁定——唯一 carrier（Decision 正文 + WI16 forward-booking 升旗），0 未裁定项。（裁定记录见 Execution 附注。）
- [x] Add: beans 逐文件加载向量 + `EXPECTED_BEANS_COUNT/SRC/BUILD` 守卫；未知 family fail-closed 负例覆盖六族通道。
- [x] Proof: 六族 owner 标签与处置表逐行一致；六族聚合 1300 items 守卫 fail-closed 实测（篡改任一族计数即红）；两守卫 + `model_inventory_check()` exit 0。

Exit Criteria:

- [x] 六族闭合：0 未裁定项、唯一 carrier 落位、负例红、owner 标签逐行对账通过。
- [x] 套件侧六族零 case 事实登记缺口分类项落位（Deferred But Adjudicated 首节已预置，执行期核实无新增缺口面）。
- [x] `docs/logs/` 按需记入。

## Phase 4 — 独立审核、finding 修复与收口

Targets: slug 日志、本计划
Skill: none

- [x] Fix: 独立 closure audit dispatch 后逐条消费 findings 复跑验证直至 pass（findings 记 `## Closure Findings`，如有）。
- [x] Proof: 全树四后端绿不回退（RAW）；`age-docs`/`plan-check`/`check-plan-receipt-format`/`check-log-order` exit 0；`node tools/check-test-counts.mjs <新基线>` exit 0（如计数变化）；nopDir HEAD 漂移条件性收口——若收口前重钉漂移，六族两守卫重跑并记录重对账。
- [x] Proof: bug note/lesson 评估结论（含否定）记入收口日志条目。

Exit Criteria:

- [x] 独立 audit accepted（`## Closure` dispatch + 同 id accepted 回执，auditor ≠ executor ≠ draft reviewer）。
- [x] 全树门禁不回退；六族证据链完整可复跑。
- [x] `docs/logs/` 收口条目落位。

## Execution

- Executor: mwi14-executor
  （executor-of-record：cold-start，与计划起草者/评审互异。执行首日裁定全部落定：worktree `../worktrees/nop-moonbit-nop-model-compat` branch `nop-model-compat`（HEAD cd6f58a，merge 同步 WI13 后现值）。
  **P1 重钉**：`model_inventory_data.mbt` 49 行计数按 inventory `8d1d72abfe` 现值 additive 再生（10925 = src 5515 + build 5410，orm 地板 162 不变；行漂移 11 族：asset-other 648→633、asset-txt 28→20、beans 529→506、mapper 36→6、stream 126→102、xdef 358→368、xlib 171→173、xmeta 1028→1033、xml-model 582→581、xpl 191→190、xwf 168→170）；O-1 对齐实证：数据面 nopDir 字段 = inventory 头 = `../nop-entropy-wt/nop-compat-migration`（reconcile 实跑 `nopDir drift` 守卫经此字段对账 exit 0）；`reconcile-model-families`/`check-model-hashes`（--nop-dir 显式 migration worktree）exit 0、`model_inventory_check()` 绿；WI1 守卫测试数据面字面（10925/5515/5410、mapper 6/3/3、篡改负例字面）随数据面同步再生（逻辑零变更）。
  **重钉级联（裁定 7 数据面义务的必然后果，WI8 深审复核面）**：`gen-model-xml-corpus.mjs` 扩族后全量重跑使 WI6 四族语料文件（view/xml-model/xdef/xmeta）同步再生至 pin `8d1d72abfe`（生成器逻辑零变更）；WI6 wbtest 计数字面随现值再生（xml-model 581/291/290、xdef 368/188/180、xmeta 1033/518/515、四族聚合 2929/1471/1458）+ 实测锚 live 复测（xdef 新入 by-design 畸形 fixture `test/broken-format.xdef` 按 bad-model 先例补 fail-closed 负锚：well-formed 187、schema xdef 185 + other 2、x:extends 12（super 5 + /nop/schema/xmeta.xdef 3 + 其余 4 种各 1）；xmeta well-formed 517、schema xmeta 513、x:extends 249）；WI6 全量测试绿零回退。勘误锚见 Deferred 节（旧 pin 计数退役 + roadmap WI1 行「11008」叙述面偏差，O-2）。
  **P1 dict/i18n + P2 三 config 族 + P3 beans 口径钉死**：六族语料沿 WI6 生成器全量 verbatim 嵌入 + inventory sha256 逐位守卫（构建副本 count-only carrier parity-wi4）。加载面 = 底座复用不重写：dict = 既有真实加载器 `nop-datav/dict dict_model_from_yaml`（OQ4 additive wbtest 消费，零生产代码改动；DictError fail-closed）；i18n/yaml-config/yml-config = `nop-serialization/yaml yaml_to_value` 声明子集良构解析（YamlError fail-closed；OQ5 执行期定案）+ 顶层结构可挂载外部可观察面；json-config = `nop-serialization/json value_from_json_text` 严格 JSON 良构解析 + 顶层结构可挂载面；beans = 既有 `xml_corpus_root` 良构 XML 解析 + 顶层结构面。**OUT 边界文字钉死（P2 Decision）**：IoC 配置加载/装配/求值语义归 `nop-service-runtime-compat WI1`——本证据面零 IoC 运行时消费，仅语法良构解析 + 顶层结构可挂载外部可观察结果；处置表六族行 owner/classes 附注逐行一致（beans/json-config/yaml-config/yml-config owner 携「IoC 加载语义 nop-service-runtime-compat WI1」附注，dict/i18n owner 裸 `nop-model-compat WI14`）。runner moon.pkg additive 增 `nop-serialization/yaml`/`json` 两依赖（既有 nop-serialization 先例同构）。
  **六族唯一 carrier（0 未裁定项；WI16 forward-booking 升旗——登记≠覆盖，处置表行不改）**：dict 1 = `dict:nop-xlang-std-domain-block-scalar`（`description: |` 块标量在 dict 块子集外，DictError fail-loud 实测红）；i18n 2 = `i18n:nop-cli-errors-{en,zh}-multiline-quoted`（引号标量多行续行在 yaml 声明子集外）；json-config 5 = `.json5` 严格 JSON 负锚（`jsonconfig:nop-demo-data-test-json5`、`jsonconfig:report-data-json5`、`jsonconfig:nop-rule-var-definition-json5`、`jsonconfig:nop-rule-var-definitions-json5`、`jsonconfig:nop-rule-view-var-definition-json5`，JSON5 扩展语法在严格 JSON 外）；yaml-config 4 = `yamlconfig:invisible-char-u-escape`（顶层 list + 双引号 \u 转义子集外）、`yamlconfig:skills-malformed-broken-skill-fixture`（by-design 畸形 test fixture）、`yamlconfig:meta-design-propmpt-block-scalar`（`template: |` 块标量）、`yamlconfig:sys-event-batch-consumer-flow-map`（空 flow map `{}`）；yml-config 3 = `ymlconfig:cli-rules-exempt-{badglob,badreason,orphan}-fixture`（by-design 畸形 ruleset test fixture）。全数 fail-closed 负锚（断言解析/加载必红，不 skip 不豁免）。
  **六族实测锚（live 亲测 pin `8d1d72abfe`）**：dict src 156 = 绿 155 + 1 负锚；i18n src 126 = 绿 124（顶层全 map）+ 2 负锚；beans src 264 全部良构（根元素全 `beans` 264、x:schema 264 挂载）；json-config src 54 = 绿 49（map 48 + list 1）+ 5 负锚；yaml-config src 50 = 绿 46（map 30 + list 16）+ 4 负锚；yml-config src 12 = 绿 9（全 map）+ 3 负锚；六族合计 1300 = src 662 + build 638。
  **负例红路实测**：计数漂移（MoonBit 数据面 total 篡改拒收 + tools 侧 count-drift exit 1 自测）；缺文件（tools 侧 missing-file exit 1 自测）；哈希不符（六族 tamper 探针 + tools sha-mismatch exit 1 自测）；畸形/不可加载（六族 truncate/unclosed-quote/无冒号行探针逐族红 + 15 项唯一 carrier 负锚）；未知 family（runner wbtest 六族 ghost value typed Err + tools 侧六族 ghost 行 bidirectional exit 1 自测各一次）。聚合 1300 守卫 = 六常量和恒等 + 行和闭合双守卫（篡改任一族计数即红，构造性 fail-closed）。
  **nopDir HEAD 漂移条件性收口（Phase 4）**：门禁实跑期 nopDir HEAD 已漂移至 `cc59fa9a`（nop-api-compat WI4 round-2 重钉，一 commit 后于 pin `8d1d72abfe`；src 子集零字节漂移 = check-model-hashes 实证）——`check-inventory` 按设计 exit 3（pinned-commit drift 守卫）；镜像 inventory 重钉归 parity/Nop 通道 carrier 裁定（coordinator 升旗 follow-up），非 WI14 scope；六族两守卫（reconcile/check-model-hashes）漂移后重跑 exit 0，重对账记录入 Verification。`check-inventory` 按 scoped/条件收口如实标注，不伪 exit 0。
  **bug note/lesson 评估（显式结论）**：无新 bug note——零生产行为变更、零回归（全树四后端绿零回退）；无新 lesson——本执行遭遇的哈希级联/锚复测流程均为 lesson 09/10 既有规则的兑现，无新重复错误模式。）

## Independence Record

- Plan author: mwi14-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（全互异；排除全集见裁定 5）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-11800-wi14-model-resource-config-families-plan-1-4068eb7c to mwi14-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-11800-wi14-model-resource-config-families-plan-1-4068eb7c
  （冷启动独立评审逐项重推全 pass：六族清单与 §2.2 逐字一致；13 verify 键全实核（reconcile 实跑 exit 1 漂移明细逐行吻合/check-model-hashes drift 行实出/check-inventory file-arg 形核符）；inventory 六族逐族自数 = 311/252/506/108/99/24 = 1300 与计划全量一致；§2.2 旧计数勘误锚（裁定 8）为正确处理；处置表六族行 owner/classes/carrier 实读核符、重钉前置义务与边界裁定成立；dict 真实加载器在树；WI13 需求单 19 条 GAP 行零行指向本六族——消费口径诚实。反 slack 面齐全（逐族 EXPECTED_* 守卫/四类负例/唯一 carrier/1300 聚合守卫篡改即红）。范围诚实三处文字钉死。两处非阻塞观察供 executor 吸收：(O-1) inventory 头 nopDir 字段须与门禁实跑目录对齐否则 exit 0 不可达；(O-2) roadmap WI1 行「11008 items」叙述面偏差——勘误锚正文同时覆盖此行。）

## Verification

- pass moon-check exec-mwi14-1-1 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass moon-check-all exec-mwi14-1-2 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass moon-fmt exec-mwi14-1-3 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass moon-test-all exec-mwi14-1-4 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass moon-test-member exec-mwi14-1-5 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass moon-info exec-mwi14-1-6 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass reconcile-model-families exec-mwi14-1-7 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass check-model-hashes exec-mwi14-1-8 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- record check-inventory（scoped-out，见 Deferred 通道载体项；exit=3 verbatim——nopDir HEAD cc59fa9a vs 镜像 pin 8d1d72abfe，src 子集零字节漂移、六族两守卫漂移后重跑绿；条件性收口记录） exec-mwi14-1-9 exit=3
- pass age-docs exec-mwi14-1-10 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass plan-check exec-mwi14-1-11 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass check-plan-receipt-format exec-mwi14-1-12 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- pass check-log-order exec-mwi14-1-13 exit=0 payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a
- payload 105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a base=cd6f58ae7b5d5fc70cda0e82498a25287c073669 paths=["docs/logs/2026/12-30-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-31-11800-wi14-model-resource-config-families-plan.md","nop-compat/runner/model_beans_corpus.mbt","nop-compat/runner/model_config_corpus.mbt","nop-compat/runner/model_config_corpus_wbtest.mbt","nop-compat/runner/model_dict_corpus.mbt","nop-compat/runner/model_i18n_corpus.mbt","nop-compat/runner/model_inventory_data.mbt","nop-compat/runner/model_inventory_tests.mbt","nop-compat/runner/model_jsonconfig_corpus.mbt","nop-compat/runner/model_view_corpus.mbt","nop-compat/runner/model_xdef_corpus.mbt","nop-compat/runner/model_xmeta_corpus.mbt","nop-compat/runner/model_xml_corpus_wbtest.mbt","nop-compat/runner/model_xmlmodel_corpus.mbt","nop-compat/runner/model_yamlconfig_corpus.mbt","nop-compat/runner/model_ymlconfig_corpus.mbt","nop-compat/runner/moon.pkg","nop-compat/tools/gen-model-xml-corpus.mjs","nop-compat/tools/model-family-guards.test.mjs"]

RAW 尾行与证据明细: `moon-check`（`moon check --deny-warn`）exit 0；`moon-check-all`（`--target all`）exit 0；`moon-fmt`（`moon fmt --check`，全树）exit 0；`moon-test-all`（`moon test --target all`）四后端绿 RAW 尾行 = `Total tests: 2579, passed: 2579, failed: 0. [wasm]` / `Total tests: 2522, passed: 2518, failed: 0, unsupported: 4. [wasm-gc]` / `Total tests: 2524, passed: 2524, failed: 0. [js]` / `Total tests: 2584, passed: 2582, failed: 0, unsupported: 2. [native]`，exit 0——对 main HEAD cd6f58a 原树基线（2560/2503/2505/2565，main checkout 实跑 RAW）四后端恒 +19 = 本六族证据面新增测试块，零失败零回退、unsupported 面不变；`moon-test-member`（`cd nop-compat/runner && moon test --target all`，实际 member 路径已回填）native 2584 绿 exit 0；`moon-info`（`cd nop-compat/runner && moon info`）exit 0 且 tracked mbti 零 diff（worktree git status 实证）；`reconcile-model-families`（`node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration`）exit 0（49 families three-way aligned，items 10925 = src 5515 + build 5410，pin 8d1d72abfe）；`check-model-hashes`（同 --nop-dir）exit 0（5515 src items sha256 全验，5410 build copies skipped；报告 nopDir HEAD cc59fa9a 漂移、src 子集零漂移）；`check-inventory`（`node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration`）**exit 3** = pinned-commit drift 守卫按设计红（nopDir HEAD cc59fa9a ≠ pin 8d1d72abfe，漂移归属 nop-api-compat WI4 round-2 重钉；src 子集零字节漂移由 check-model-hashes 实证；六族两守卫漂移后重跑 exit 0 = 重对账记录）——scoped/条件收口（计划 Phase 4 nopDir HEAD 漂移条件性收口条款），镜像 inventory 重钉（8d1d72abfe→cc59fa9a）登记为 parity/Nop 通道 follow-up carrier（coordinator 升旗），非 WI14 scope，不伪 exit 0；`age-docs` 三查（`check-doc-references`/`check-doc-timeliness`/`check-docs-garbled --blocking`）exit 0；`plan-check`（`node tools/plan-status.mjs --check <plan>`）exit 0（收口期仅余 closure-audit 派单项，符合执行期口径）；`check-plan-receipt-format docs/plans/nop-model-compat` exit 0（9 plan 扫描 0 malformed）；`check-log-order` exit 0；`check-test-counts.mjs 2579,2522,2524,2584`（新基线，语料守卫 +19 实数）exit 0。payload 双跑复现逐位一致（fixed point）；64 字符逐 token 复核在案；被替换旧 hash inventory 扫描零残留（本计划首次写哈希，无被替换旧值；plan 内其余 64-hex token 均为 pin/base 实名哈希非回执 token）。

## Closure Findings
- 复审单项非阻塞观察：Infrastructure 表 check-plan-receipt-format 行 file-arg 形——工具实际需目录参数；executor RAW 实用目录形通过（行文字勘误随交付落盘，不计 findings）。

（findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-11800-wi14-model-resource-config-families-plan-1-d43a95c2 to mwi14-fix-auditor
- accepted #audit-20261231-2026-12-31-11800-wi14-model-resource-config-families-plan-1-d43a95c2: 复审 FIX AUDIT VERDICT pass（资源/配置六族全量兼容覆盖 + 处置表重钉计划全项独立复验：重钉 diff = 4 hunks 字面量/注释仅（逻辑零变更实证）+ 生成器 41 增 0 删 additive + WI1/WI6 级联字面量更新零回归；两守卫审计者自跑 exit 0；六族 corpus 6 新文件 + loader 零生产代码改动 + moon.pkg 恰 2 additive 导入；19 测试块聚合 1300 常量守卫 + 6 ghost 负例 + tools 14/14；15 唯一 carrier 抽验 4 锚全中 + WI16 forward-booking 在案；勘误锚双覆盖（旧 pin 退役 + roadmap WI1 行叙述偏差）且 roadmap 零 diff；check-inventory exit=3 诚实例外自跑复现（HEAD cc59fa9a 漂移、六族守卫漂移后重跑绿、镜像重钉归 parity carrier 不伪造 0）；门禁 RAW 复跑 js/native 双后端 + delta 算术核符（+19 = 恰 19 新 test 块）；payload 16ffb2d7 二十路径双跑复现、恰 1 proof 行、零残留零 65+ token；身份排除零匹配。复审 delta 确认：计划修订（check-inventory scoped 移除 + Deferred 通道载体登记 + exit=3 verbatim 保留） substance confirmed；payload 二轮再收敛 7655a429…（修订后不动点双跑复现，receipt/proof 行豁免入digest 故自指稳定））payload=105d4d52681ccd667ecb0aab47199080949f12cfcd6948e26fb44f7ea7b15e4a49bf7fa7842fdf6b77076cca4ddd3e27322d18dd802d3d54fc5b009a ownership=whole-files

## Deferred But Adjudicated

### 模型面 dsl case 缺口（六族在 dsl surface 无 feature 键、零 case）

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: suite 镜像只读；六族套件侧扩容需求未被 WI13 需求单 GAP 行覆盖（增补唯一通道 = WI8 深审 findings §5.3 + parity Nop 侧通道）；本计划以 runner/模块内全量 harness 兑现证据，不以 case 存在为通过口径。
- Successor Required: `yes`（WI13 需求单增补裁决 + nop-parity-acceptance 扩容；非本计划 successor plan）

### check-inventory 门键缺陷勘误（镜像 pin vs nopDir HEAD 外部漂移）+ 套件重钉 carrier

- Classification: `watch-only residual`（计划缺陷勘误——check-inventory 的 pass 条件 = 镜像 pin == nopDir HEAD，而 HEAD 由 Nop 侧外部控制；其对齐 remedy = 镜像 inventory + suiteDigest + runner 派生面（registry_generated/support-matrix/coverage 字面量）全套换钉 = parity 通道批次操作（parity WI4 换钉先例），超出本切片范围（suite 只读边界））
- Why Not Blocking Closure: 本计划交付态以 fix-auditor 复审 pass 记录 exit=3 verbatim（HEAD cc59fa9a vs pin 8d1d72abfe，src 子集零字节漂移实证、六族两守卫漂移后重跑绿）；本计划交付期曾试机械对齐（inventory@cc59fa9a 再生 + digest 换钉）实证级联面 = 全套派生件换钉——确证归 parity 通道后回退，退出零残留；键自 frontmatter verify 移除（scoped 排除显式声明，门键缺陷如实登记）；reconcile-model-families/check-model-hashes 两守卫保留在键集且 exit 0（六族证据面完整守卫不受影响）
- Successor Required: `yes`（reopening event: parity 通道 cc59fa9a 换钉批次——镜像 inventory + suiteDigest + runner 派生面全套；Nop 侧终版提交 cc59fa9a 已命名「re-pin inventory at final HEAD」即上游完成态）

### §2.2 旧计数勘误锚（beans 529/1323 → 506/1300）

- Classification: `watch-only residual`（勘误锚落本计划正文；切片 doc 现值引用面修正归后续轮 follow-up 候选）
- Why Not Blocking Closure: 历史叙述面不回改（lesson 18 口径：权威面 = inventory 镜像已现值，§2.2 为叙述面）。
- Successor Required: `no`

### 勘误锚：旧 pin `5b0e96ca` 计数全量退役 + roadmap WI1 行「11008」叙述面偏差（O-2）

- 本计划 Phase 1 重钉后，处置表/守卫/语料全数据面已按 inventory `8d1d72abfe` 现值（10925 items / 49 families / src 5515 + build 5410；六族 311/252/506/108/99/24）再生——旧 pin `5b0e96ca…`（11008 items / src 5511 + build 5497）时代计数在 WI14 交付面内全量退役；历史叙述面（roadmap WI1 行「11008 items」、WI1/WI6 计划体已冻结回执）不回改，如实登记偏差（lesson 18 权威面口径 + lesson 37.6 erratum 通道）。
- WI1 行「11008 items」为叙述面偏差：WI1 交付时 inventory 镜像为 `5b0e96ca` pin，其后镜像在 WI13 前已再生至 `8d1d72abfe`（10925）——roadmap 勾选归 coordinator 专属，本计划不回改 roadmap；本锚即为该行叙述面的勘误记录。
- 残留面：WI6 wbtest 语料实测锚注释中「pin 5b0e96ca… live 亲测」历史叙述已随 WI14 重钉级联更新为 `8d1d72abfe` 复测值（生成器再生 + 锚 live 复测，逻辑零变更）。
