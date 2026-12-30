---
audit-rounds: 0
---

# Nop 模型与内置资源兼容 Roadmap

> 目标：确保固定 Nop pin 的全部内置模型/资源清单（49 families、10925 items、162 个 `*.orm.xml` 及其引用闭包）被全量分类、加载/校验/生成并纳入兼容验收，不以少量自写样例替代全量覆盖。
> 来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）。
> Owner docs：`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5、`docs/architecture/nop-compat-suite.md` §3–§7、`docs/architecture/nop-moonbit-module-map.md`。
> 前置：内核/元模型/引擎 module 由 `nop-kernel-runtime`、`nop-engines-formats` 等既有 roadmap 交付；`nop-parity-acceptance` WI1–WI3 的 adapter/report 与覆盖矩阵框架。下列 `deps:` 只写额外能力依赖。
> 执行：计划隔离于 `docs/plans/nop-model-compat/`。

## Work Item Status

### M1 — 全量清单与模型加载

- [x] WI1 内置模型资源清单/哈希守卫与 49 family 分类加载校验 harness（固定 pin、10925 items 全量——现值化 WI11 2026-12-31；勘误锚 WI14 O-2 同源），逐族划定全量加载/求值/生成或 out-of-scope carrier，未知 family fail-closed） (Owner: `docs/architecture/nop-compatibility-scope.md` §4.5; Deliverable: `nop-compat/suite/inventories/` 对账脚本 + 模型族兼容 harness; deps: nop-compat-suite WI14, nop-parity-acceptance WI1, nop-parity-acceptance WI3)
- [x] WI2 162 个内置 `*.orm.xml` 及引用资源闭包（xdef/xmeta/dict/常量/继承/Delta）全量加载、解析、校验与默认值语义对账：闭包口径按 inventory `caliber` 声明——清单只含静态一跳引用边（`x:extends`+`dict`），传递闭包由加载器在 booted VFS 上下文按生产语义 record/verify 时解析；`_vfs/_delta` 覆盖与 `_vfs` 测试夹具按「内置」边界纳入；现有 173 个 `cli:db-migration` case 只承载 gen-migration 投影，`dsl:orm` 全量加载/校验 case 缺口登记入 WI13；本 WI 证据供 `nop-db-schema-compat` WI6/WI13 全量数据库层验收消费 (Owner: `docs/architecture/nop-compatibility-scope.md` §4.5; Deliverable: 162 ORM 模型加载/校验证据 + 清单哈希守卫; deps: WI1, nop-parity-acceptance WI1)
- [x] WI3 `*.api.xml` API 模型结构与语义兼容（必需 `ext` 属性、方法与消息字段属性、API vs SPI、Delta/继承、对外生成操作契约；inventory `api` family 现仅 4 项，但全部必须逐项加载/校验，typed RPC 契约消费方为 nop-api-compat WI8） (Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`; Deliverable: API 模型校验/生成外部契约 + suite 证据; deps: WI1, nop-kernel-runtime WI13)
- [x] WI4 `*.xbiz` BizModel 模型兼容（`x:extends`/gen-extends/post-extends、`bo:` 内置动作、自定义动作、action/auth 声明、GraphQL/REST 操作面投影；inventory `xbiz` family 912 项全量加载/校验，运行时执行语义由 nop-service-runtime-compat WI2 承载，本项只对齐模型侧加载/校验/投影生成） (Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`; Deliverable: xbiz 模型兼容证据与操作投影契约; deps: WI1, nop-kernel-runtime WI13)
- [x] WI5 模型驱动 codegen 外部生成物契约兼容（ORM→实体/DAO/xmeta/xbiz/API/GraphQL schema/REST 操作/DDL 的外部可观察结果；不要求内部 Java 源码目录结构逐字一致） (Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`; Deliverable: codegen 外部契约对账 + suite 证据; deps: WI2, WI3, WI4, nop-kernel-runtime WI14)

### M2 — 其余内置族与模型工具通道

- [x] WI6 核心 XML 模型族全量兼容覆盖（设计见 docs/architecture/nop-compatibility-work-slicing.md §2.1） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.1; Deliverable: 核心模型族兼容证据链; deps: WI1)
- [x] WI7 模型加载/校验/生成外部通道兼容（内置模型资源的 validate/gen/diff 参数、退出码、诊断定位与错误码、非法模型拒绝语义；通道分工：通用 CLI 信封/退出码/record-mappings 往返由 nop-dsl-compat WI8 承载，本项只对齐模型侧 validate/orm diff/api·xbiz 校验等模型工具外部契约，不重复通用 CLI 面） (Owner: `docs/architecture/nop-compatibility-scope.md` §2; Deliverable: 模型工具外部契约 + suite 证据; deps: WI1, WI2, WI5, nop-dsl-compat WI8)
- [x] WI13 模型面 dsl surface 套件缺口登记与扩容需求单：对 `dsl:orm`/`dsl:api-model`/`dsl:xbiz` 等尚无 active cases 的模型加载/校验/Delta/继承/默认值场景形成缺口清单与 driver 契约需求（本仓禁改 suite/expected；扩容与 record 走 nop-parity-acceptance WI4/WI6 的 Nop 侧通道，登记项不得视为已覆盖） (Owner: `docs/architecture/nop-compatibility-and-parity-testing.md` §3–§5; Deliverable: 模型面套件缺口登记 + driver 契约需求单; deps: WI1, WI2, WI3, WI4)
- [x] WI14 资源/配置模型族全量兼容覆盖（设计见 docs/architecture/nop-compatibility-work-slicing.md §2.2） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.2; Deliverable: 资源/配置模型族兼容证据链; deps: WI1)
- [x] WI15 模板/生成/脚本模型族全量兼容覆盖（设计见 docs/architecture/nop-compatibility-work-slicing.md §2.3） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.3; Deliverable: 模板/生成/脚本模型族兼容证据链; deps: WI1)
- [x] WI16 待裁决模型族支持子集裁定与 49 族 carrier 对账（设计见 docs/architecture/nop-compatibility-work-slicing.md §2.4） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.4; Deliverable: 支持子集裁定与 49 族 carrier 对账证据; deps: WI1)
- [x] WI17 `asset-*` 资源族批量归类与全量加载/校验（设计见 docs/architecture/nop-compatibility-work-slicing.md §2.5） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §2.5; Deliverable: `asset-*` 资源族兼容证据链; deps: WI1)

### M3 — 审核与修复

- [x] WI8 独立深度审核（全量清单/模型契约/生成物/工具通道交付）：冷启动独立审计者复核 49 family/10925 items/162 ORM 全量性、哈希守卫、分类无漏项与边界不泄漏、跨 roadmap carrier 对账完备、模型面套件缺口登记；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI13, WI14, WI15, WI16, WI17)
- [x] WI9 按深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI8)
- [x] WI10 独立开放式审核：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对抗式审查隐藏漏项、弱证明与全量清单漂移；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI9)
- [x] WI11 按开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)

### M4 — 经验沉淀与代码清理

- [x] WI12 复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI11)

## Framework / Platform Reuse

- `nop-compat/suite/inventories/nop-builtin-models.json` 固定 pin 清单（10925 items / 49 families / 162 ORM / 21 项 `dialectRegistry`）与既有哈希对账规则；`nop-compat/tools/gen-inventory.mjs` 再生与 `check-inventory.mjs` 守卫、`check-digest-consistency.mjs`（任何触及 suite digest/inventory pin 的计划 verify 清单必含）。
- `nop-kernel-runtime` 的 `nop-xdefs`/`nop-codegen`/`nop-vfs`/`nop-serialization`；`nop-engines-formats` 的引擎/格式 module（对应 WI 交付后消费）。
- Nop 上游固定 pin 仓只读 oracle（`docs-for-ai/` 与模型文件）；`nop-compat-suite` 套件/报告格式与 Nop 参考 record 流程。
- MoonBit 工具链与既有文档门禁脚本；不新增对 Nop Java 运行时的发布依赖。

## Current Baseline

- 固定 pin `8d1d72abfed097be5f79d31a076950ad9a54b8fc` 的 inventory：10925 items / 49 families / 162 个 ORM 模型；家族规模包括 xmeta 1033、view 947、xbiz 912、beans 506、rule 500、xdef 368、task 319、dict 311、xgen 282、xpl 190、xwf 170、xjs 461、xml-model 581、migration 254、i18n 252、action-auth 134、data-auth 82、amis-page 1054 等。
- `nop-compat` 套件 v1.1.0 的 `cli:db-migration` 173 cases 覆盖每个内置 ORM 的 gen-migration 投影；`dsl` surface 现共 xdef/xdsl/xmeta/xpl/xlang/xt/orm/api-model 八个 feature（orm/api-model 各 1 冻结形 carrier case，`[OK]` 形 0 例），api/xbiz/orm 模型尚无 `dsl` 全量加载/校验 case（缺口由 WI13 登记并经 nop-parity-acceptance WI4/WI6 在 Nop 侧扩容）。
- 既有 `nop-xdefs`/`nop-codegen`/`nop-vfs` 等覆盖可移植核心，不等于固定 pin 全量内置模型兼容；`support-matrix.json` 各 surface 仍 `not-run(missing-capability)`。
- 数据库层全量 ORM 门槛的最终 schema/DDL/迁移验收由 `nop-db-schema-compat` 承载；本 roadmap 负责模型加载/校验/生成外部契约与全量清单分类。
- 证据类分层披露（WI11 2026-12-31，OA-1）：本清单分类门槛 = 全量分类落位，不等于逐文件加载证据全覆盖——10 行「WI16 登记」族（约 1300 items）证据类为 owner-roadmap-delivered（契约/投影/语义级），逐文件级兼容证据未建并已登记（ISS-0056）；WI16 四族 137 items 语料 harness（WI11 补建）强度 = 声明子集良构解析面（见 WI16「非加载兼容声明」措辞），非加载兼容声明。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 全量清单与模型加载"] --> M2["M2 其余内置族与模型工具通道"]
  M2 --> M3["M3 审核与修复"]
  M3 --> M4["M4 经验沉淀与代码清理"]
```

## Cross-Cutting

- **全量强制门槛**：内置模型文件不适用样例/子集裁剪；每个 family 必须显式归类（全量加载/求值/生成或带唯一 carrier 的 out-of-scope），不能静默漏掉。
- **登记≠覆盖裁定（WI11 2026-12-31，OA-1 权威化）**：处置表 10 行「WI16 登记」族（rule 500 / stream 102 / task 319 / xwf 170 → engine WI1–WI4；action-auth 134 / data-auth 82 → service-runtime WI4 四资源闭集；dialect 42 / migration 254 → db WI1/WI3 21 方言 + 173 投影 case；sql-lib 37 → orm WI7；record-mappings 9 → dsl WI8 convert 往返）的证据类 = **owner-roadmap-delivered**：被引 owner WI 的契约/投影/语义级交付面即其登记证据，逐行指针锚见处置表 owner 标签；owner 标签承载归属，不承载逐文件加载声明。这约 1300 items 的逐文件兼容证据未建 = **已登记缺口**（ISS-0056，唯一 carrier = parity 通道逐文件扩容需求），不以勾选顶替逐文件证据主张。
- **OA-4 改判勘误锚（WI11 2026-12-31，executor kernel-cli 探针 [V] 实证）**：WI16 冻结裁定表中 prompt 74「adopted：block/folded 标量子集边界」实态 = **port-gap 显式拒绝**——Nop SnakeYAML 面接受块标量（convert 通道 `.record-mappings.yaml` 含 `|` 块标量 → exit 0，多行文本逐字入 XML 产物 [V]；port YAML 面不支持 = 兼容偏差，scope §3 显式拒绝并报告不支持合规，分类名词不回改、以本锚勘误）；xlib 87「boundary-attribution → dsl WI7」实态 = **port-gap 通道不可达**——Nop xlib validate 通过（`ai-coder.xlib` → exit 0 `All 1 file(s) passed.` [V]），负锚承载的是 port 侧 xlib 实现体缺口而非 Nop 边界；fail-closed 行为本身合规保留。
- **xjs eval 勘误注记（WI11 2026-12-31，OA-5）**：xjs 族「eval → nop-dsl-compat WI8」successor 指针**注销**——dsl WI8 已闭且交付面（record convert 往返 + CLI 信封）不含 JS 求值能力；xjs 461 items 的 eval 半边现值 = **无主缺口**（JS 解析底座无任何已登记 work item 承载），已登记 `docs/issues/ISS-0057`（重开条件：JS 引擎立项或 parity 通道收养）。
- **外部边界限定**：只测文件加载/校验/生成的外部可见结果；不测 `XNode`/AST 内部方法、Java 生成源码布局或内部单测。
- **套件单向 oracle**：`nop-compat/suite/` 只读镜像，输入/期望由固定 Nop pin record；本仓只 verify，扩容/换钉走 `nop-parity-acceptance` 与 Nop 侧流程。
- **证据等级**：沿用 `[V]/[S]/[U]`；pin 哈希、清单计数、family 分类与实际证据逐项对账。
- **审核与修复**：独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复；findings 单一 carrier，不静默降级。
- **完成收口**：最后 WI 先沉淀经验再做行为保持清理；需行为变更的问题另立 WI/issue。

## Deep Audit Record
- 2026-12-31：deep-audit mwi8-wi8-deep-1 by mwi8-deep-auditor findings=4: P2 2 + P3 2（F-1 roadmap 叙述面残留 11008 三处（目标行/Current Baseline/Framework），WI14 O-2 锚只覆盖 WI1 行 → WI9；F-2 Current Baseline「dsl surface 现仅四 feature/套件 v1.0.0」现时态漂移（suite v1.1.0 八 feature，dsl:orm/api-model 各 1 冻结形 case，登记≠覆盖未破）→ WI9；F-3 简报面计数出入观察（GAP 20 非 19；WI16 五族正确值 1191）无 carrier；F-4 watch-only 镜像 pin 8d1d72abfe vs nopDir HEAD cc59fa9a = 既有 parity 换钉 carrier，不另立）；verdict passes deep audit（P0 0 / P1 0）；报告 docs/audits/2026/2026-12-31-model-compat-wi8-deep-audit.md（门禁独立实跑：check-inventory exit 3 verbatim、reconcile exit 0 10925=5515+5410/49 families、check-model-hashes exit 0、tools 守卫 18/18、runner+xdefs native 合基线；处置表 49 行独立复算 0 失配、amis-page 三字段核符、10 行「WI16 登记」被引 WI 全 [x]、670/670 零未决；kernel-cli [V] 锚两件 live 复现逐字吻合；GAP 登记与 suite 桶零矛盾；勘误链全闭环。报告冻结。）
- 2026-12-31：open-audit mwi10-wi10-open-1 by mwi10-open-auditor findings=9: P1 2 + P2 4 + P3 3（OA-1 WI16 十行跨 roadmap carrier 以勾选顶替逐文件证据（sr WI4 四资源 vs 216 items、engine WI1 契约块零 rule 语料、migration 254 vs 173 case），全量门槛无显式「登记≠覆盖」裁定 → WI11；OA-2 WI16 四族 mapper/register-model/xdoc/xpt 137 items class=full-load 与其「非加载兼容声明」裁定矛盾、零证据工件、carrier 自指 → WI11；OA-3 Current Baseline 六个 pre-re-pin 族计数残留（xmeta 1028/beans 529/xdef 358/xpl 191/xwf 168/xml-model 582）→ WI11；OA-4 prompt 74/xlib 87 整族 0 绿负锚无 Nop oracle 对照、子集边界重贴标签 → WI11；OA-5 xjs eval successor 不可达（dsl WI8 已闭）→ WI11；OA-6 slicing owner doc 现时态 11008/1450/1221 零锚、WI8 verified 判定推翻 → WI11；OA-7 WI1 行 11008 锚不可达 P3；OA-8 旧署名锚 watch parity 换钉；OA-9 asset 零字节/magic4 观察随 OA-2）；verdict needs revision（P0 0，P1×2 未裁定）；报告 docs/audits/2026/2026-12-31-model-compat-wi10-open-audit.md（清单恒等 31/31 EXPECTED、冻结面/流程面 clean、门禁实跑 verbatim 在 RAW；报告冻结。）
