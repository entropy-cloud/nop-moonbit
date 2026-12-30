---
audit-rounds: 0
---

# Nop DSL 与配置兼容 Roadmap

> 目标：在已交付的内核/元模型/语言 module 之上补齐 Nop 外部可观察的配置、VFS、XDef/XDSL、XMeta、XLang/XPL/XLib/XGen/XRun/XT/XPath 与 CLI 通道兼容面，使固定版本 `nop-compat` 套件中对应 active cases 通过，未支持构造显式拒绝而非静默降级。
> 来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）。
> Owner docs：`docs/architecture/nop-compatibility-scope.md` §4.2/§4.4、`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`；driver 契约面以 `nop-compat/suite/drivers/{dsl,config,cli}/*.md` 为准。
> 前置：`nop-kernel-runtime` 的 `nop-config`（WI22）/`nop-vfs`（WI2）/`nop-xdefs`（WI13）/`nop-xpl`（WI15）/`nop-xpath`（WI16）/`nop-codegen`（WI14），以及 `nop-parity-acceptance` WI1–WI3 的 adapter/report 与覆盖矩阵框架。下列 `deps:` 只写额外能力依赖。
> 执行：计划隔离于 `docs/plans/nop-dsl-compat/`。

## Work Item Status

### M1 — 配置、资源与元模型契约

- [x] WI1 配置格式/来源优先级/profile/环境变量映射/占位符/公开键默认值与非法值拒绝兼容（YAML/JSON/properties、`bootstrap.yaml`/`application.yaml`/`application-{profile}.yaml`、`-D`/`NOP_*` 环境变量键映射（单下划线→`.`、双下划线→`-`、三下划线→`_`）与单下划线形式不生效的真实边界、来源优先级 `env > sysprops > bootstrap.yaml`、占位符/类型转换、惰性读取 vs boot 失败的运行时拒绝面） (Owner: `docs/architecture/nop-compatibility-scope.md` §4.4; Deliverable: `modules/nop-config/` 外部契约扩展 + `config` 兼容证据; deps: nop-kernel-runtime WI22, nop-parity-acceptance WI1)
  - driver 形态注记：`config:bootstrap` 的可观察面是「boot 脚本 + 探活/探针 + boot-fail 错误码签名」（per-override-group 分批 boot 语义，见 `drivers/config/bootstrap.md` §b）；MoonBit 侧验收形态按该契约声明，无法承载 boot 语义的项按 `not-run(missing-capability)` 登记，不静默降级。
  - PB8 watch-only 约束：`moonbit-community/yaml` 不处理 `<<:` 合并键、`yes/on` 按 YAML 1.2 为字符串（上游 1.1 为布尔）；语料统计零实际使用，按 watch-only 登记（`docs/architecture/nop-compatibility-scope.md` §4.4），开工前必须复核语料演进并补语义对齐探针。
- [x] WI2 VFS 分层/资源查找顺序/`_module` 发现/模块启禁用/`_vfs/_delta` 覆盖与资源刷新兼容（Tenant→Delta 层→Base 解析链、Base 内部五来源（外部覆盖目录→VFS 索引→Classpath 扫描→libPaths→项目源码）中 MoonBit 侧声明的对应面、`nop.core.resource.dir-override-vfs` 外部覆盖目录挂载语义、同路径多模块冲突的显式拒绝、`_module` 标记与模块启禁用、Delta 整文件覆盖 first-hit-wins 与资源刷新/失效可观察行为；namespace handler/classpath 扫描/文件监听宿主面按已交付降级声明对账） (Owner: `docs/moonbit-guide/05-nop-platform/resources-and-cache.md`; Deliverable: `modules/nop-vfs/` 外部契约扩展 + 资源解析兼容证据; deps: nop-kernel-runtime WI2, nop-parity-acceptance WI1)
- [x] WI3 XDef/XDSL 加载与 schema 校验兼容（元素/属性允许集、必填/默认值/基数/类型转换、union subtype、约束、未知项策略、`x:schema` 元模型解析（classpath VFS base 不随 case 遮蔽）、接受/拒绝与外部错误定位；validate 通道外部契约 `{exitCode, files:[{file,status}], summary}`、格式错与未知/缺失 base 两类拒绝形态、未注册模型类型 `unknown-model-file-type` 显式拒绝、多文件混合 OK+FAIL 逐文件形态） (Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`; Deliverable: `modules/nop-xdefs/` 校验契约扩展 + `dsl:xdef`/`dsl:xdsl` 兼容证据; deps: nop-kernel-runtime WI13, nop-parity-acceptance WI1)
- [x] WI4 `x:extends`/`x:gen-extends`/`x:post-extends`/`x:override` 继承与 Delta 合并语义兼容（相对/classpath base、`super`、merge/replace/remove、子节点隐式 replace、DeltaJsonLoader、整文件替换 vs 差量合并的失败形态（漏 `x:extends="super"` 静默丢失平台能力）与 Delta 路径对应规则） (Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`; Deliverable: 继承/Delta 兼容层 + suite 证据; deps: WI3, nop-first-batch WI6)
- [x] WI5 XMeta 模型侧兼容（`.xmeta` 解析/`x:extends` 基类继承与 `_` 前缀 delta base 相对解析、Delta 覆盖、`graphql:*` 元数据属性与字典引用的模型侧声明面、schema 校验接受/拒绝形态） (Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`; Deliverable: `dsl:xmeta` 兼容证据 + 元数据投影契约扩展; deps: WI4, nop-model-compat WI2, nop-parity-acceptance WI1)
  - 边界：本 WI 只对齐模型侧加载/校验/继承/Delta 与元数据属性声明；运行时字段可见性裁剪、dict `_label` 执行投影归 `nop-service-runtime-compat` WI2，xmeta 引用内置资源闭包全量对账归 `nop-model-compat` WI2。

### M2 — 语言、模板与 CLI 外部通道

- [x] WI6 XLang 表达式与语句兼容（词法/语法/优先级与结合性/作用域/空值与类型转换/转义、`c:*` 标签、动态标签、模板字面量、控制流与求值错误、值谱系按 `nop-xlang` 收敛语义（module map §4）投影） (Owner: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`; Deliverable: XLang 兼容执行契约 + `dsl:xlang` 证据; deps: nop-first-batch WI14, nop-parity-acceptance WI1, nop-parity-acceptance WI4)
  - 通道缺口事实：`dsl:xlang` driver 无可执行求值外部通道（kernel-cli 无求值命令、quarkus `run` 输出不可观测，见 `drivers/dsl/xlang.md`），套件现有 2 个 channel-gap 冻结 reject case（suite v1.1.0，WI4 落地；MoonBit 端 reject face 已由 WI6 交付并翻转矩阵判定）——求值成功形态仍待 ISS-0054 item 1 批准后经 parity 载体扩容；模板内嵌表达式求值已由 `xpl.render` 通道覆盖。本 WI 交付执行契约与显式拒绝面，求值面验收依赖 nop-parity-acceptance WI4 在 Nop 侧落通道后扩容 case；无 active case 期间不得宣称兼容。
- [x] WI7 XPL/XLib/XGen 模板渲染兼容（`xpl.render` gen 通道契约：模板目录 VFS 挂载（`-Dnop.core.resource.dir-override-vfs`）、`-i`/`-P` scope 注入、产物自动捕获（排序/sha256/text、非模板文件逐字节复制、空产物删除）、`c:` 标准标签库、`xpl:lib` 解析、include/槽位/输出模式、`${}` 插值与转义决策表（`${'$'}`）、渲染失败 `errorCodes` 形态；XLib impl 模板依赖业务模型注册的通道不可达如实登记；宏标签/`c:script`/try/throw 等编译器专属面与未知标签按已交付显式不支持口径声明） (Owner: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`; Deliverable: `dsl:xpl` 兼容证据 + XLib/XGen 通道契约扩展; deps: WI6, nop-kernel-runtime WI15, nop-parity-acceptance WI1)
- [x] WI8 XRun/XT/XPath 兼容与通道缺口登记（`.xrun` 脚本执行、XT 树转换规则引擎、XPath 子集求值的外部语义契约与显式拒绝面；当前 `.xrun` 仅 quarkus `nop-cli run` 可达且文本输出不可观测、XT/XPath 无独立外部通道 → 套件缺口登记走 nop-parity-acceptance WI4/WI6 扩容需求，通道落地前交付语义契约 + 能力边界声明，不得以内部单测冒充兼容证据） (Owner: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`; Deliverable: XRun/XT/XPath 语义契约 + 套件缺口登记单; deps: WI6, nop-kernel-runtime WI16, nop-parity-acceptance WI4)
- [x] WI9 CLI 外部通道兼容（`validate`/`convert`/`gen` 通道信封（exitCode/errorCodes/逐文件 status/summary、`errorMessage` per-face 判据：仅错误经被测进程外部输出通道原样可观察且 checks/README 声明时钉）、stdin/stdout/stderr、退出码、产物字节与错误码；`convert` fileType 按文件名后缀解析、record-mappings/dict 往返字节确定性、`unsupported transformation`/xlsx 不可达/非 XML 目标格式显式拒绝） (Owner: `docs/architecture/nop-compatibility-scope.md` §2; Deliverable: CLI 兼容层 + `cli:convert` 全量证据; deps: WI3, WI7, nop-parity-acceptance WI1)

### M3 — 审核与修复

- [x] WI10 独立深度审核（配置/VFS/元模型/语言/模板/CLI 交付）：冷启动独立审计者复核兼容证据、显式拒绝面、边界不泄漏与后端矩阵；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI8, WI9)
- [x] WI11 按深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)
- [x] WI12 独立开放式审核：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对抗式审查；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI11)
- [x] WI13 按开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI12)

### M4 — 经验沉淀与代码清理

- [x] WI14 复盘与行为保持清理：提炼可复用设计模式/语言陷阱/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI13)

## Framework / Platform Reuse

- `nop-kernel-runtime`/`nop-first-batch` 已交付的 `nop-config`、`nop-vfs`、`nop-xdefs`、`nop-xpl`、`nop-xpath`、`nop-codegen`、`nop-serialization`、`nop-core`、`nop-xlang`。
- `nop-compat` 套件 v1.0.0 的固定只读镜像、runner、driver 契约与报告模型（`nop-compat-suite-roadmap.md`）。
- Nop 上游 `docs-for-ai/` 相关规范与固定 pin 仓只读 record oracle；Nop AutoTest 资产仅作语义参考。
- MoonBit 工具链 `moon check --deny-warn`/`moon test --target all`/`moon fmt --check`；文档门禁 `tools/plan-status.mjs`、`tools/check-doc-references.mjs`、`tools/check-doc-timeliness.mjs`、`tools/check-log-order.mjs`。

## Current Baseline

- `nop-compat` 套件 v1.0.0 共 220 active cases：本 roadmap 范围内 `config` 4、`dsl` 12（xdef 5、xdsl 2、xmeta 2、xpl 3；xlang 0）、`cli:convert` 4；`cli:db-migration` 173 归 `nop-db-schema-compat` WI3/WI13 承载，graphql/http/rpc/storage 面归服务/API/ORM 兼容 roadmap。
- driver 契约边界：convert 仅 record-mappings/dict 可达、xlsx 不可达；xdef 非 XML 目标格式确定性 unsupported；xpl gen 仅 xgen 可达，xlib impl 依赖未注册业务模型不可达；`xlang` 无可执行外部通道（0 active case）；`.xrun` 仅 quarkus `nop-cli run` 可达且文本输出不可观测；XT/XPath 无独立外部通道；`.xwf` 等 kernel-cli 未注册模型类型仅能冻结 `unknown-model-file-type` 拒绝形态（channel-gap）。
- 既有 `nop-config`/`nop-vfs`/`nop-xdefs`/`nop-xpl`/`nop-xpath`/`nop-codegen` 覆盖可移植核心；`nop-compat/runner/support-matrix.json` 所有 surface 仍为 `not-run(missing-capability)`，尚不构成外部兼容声明。
- 兼容范围与验收口径以 `docs/architecture/nop-compatibility-scope.md` §4.2/§4.4/§7 与 `nop-compatibility-and-parity-testing.md` 为准。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 配置、资源与元模型契约"] --> M2["M2 语言、模板与 CLI 外部通道"]
  M2 --> M3["M3 审核与修复"]
  M3 --> M4["M4 经验沉淀与代码清理"]
```

## Cross-Cutting

- **外部边界限定**：只验收外部加载/校验/执行/生成的可见结果；不把 `XNode`/AST/内部方法集、解析器实现或内部源码布局写进断言。
- **显式拒绝**：声明支持子集时必须完整一致；不支持但 Nop 可接受的构造必须显式拒绝并报告不支持，不得静默忽略。通道不可达（xlang 求值、xrun 输出、XLib impl、xlsx、未注册模型类型）按 driver 契约如实登记 channel-gap，不伪装成 DSL 语义失败，也不以无 case 视为通过。
- **套件单向 oracle**：`nop-compat/suite/` 为固定版本只读镜像；本仓只 verify，不改 expected/删断言；扩容与换钉走 Nop 侧流程并由 `nop-parity-acceptance` 承载。触及 suite digest/inventory pin 的变更 verify 附 `digest-consistency` 守卫。
- **与兄弟 roadmap 的分工**：配置运行时注入/服务面公开键执行归 `nop-service-runtime-compat` WI1；`graphql:*` 执行投影与 dict `_label` 归 `nop-service-runtime-compat` WI2；模型面 validate/gen/diff 工具通道与内置模型族全量对账归 `nop-model-compat` WI6、WI7、WI14–WI17；CLI gen-migration/db-migration 通道归 `nop-db-schema-compat`；record/record-mapping 数据交换语义归 `nop-engine-compat` WI6（本仓 WI9 只对齐 convert 通道信封与往返）。
- **证据等级**：沿用 `[V]/[S]/[U]`；Nop 语义以固定 pin 的只读源码/文档/record 为依据，不发明规则。
- **审核与修复**：独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复；报告冻结在 `docs/audits/`，findings 单一 carrier。
- **完成收口**：最后一个 WI 先沉淀经验，再做行为保持清理；发现需行为变更的问题另立 WI/issue，不在清理中夹带。

## Deep Audit Record

- accepted #audit-20261230-2026-12-30-10300-wi12-dsl-compat-open-audit-plan-1-3b81d4c7 findings=4: 2026-12-30 WI12 冷启动开放式审核 pass @5a59d24（九键逐位合基线 RAW 2474/2413+4/2419/2477+2；report-cli 再生字节恒等、digest/matrix 232 coverage exit 0；WI11 model_file_type 修复忠实验证通过；P2×2 = WI11 冻结「convert 首 dot 证伪」经执行探针证伪为假——convert 面实为 oracle 两段语义且虚假 residual risk 须关闭、GenReverseMappings 反向名缺 oracle xlib split 长度守卫；P3×2 = 承诺 convert 对齐断言缺失+计数转写、D-6b 前缀分类脆性；均 carrier WI13；lesson 晋级候选=证伪/探针结论冻结须附可重放产物）#audit-20261230-2026-12-30-10300-wi12-dsl-compat-open-audit-plan-1-3b81d4c7

- accepted #audit-20261230-2026-12-30-9900-wi10-dsl-compat-deep-audit-plan-1-3f7a91c2 findings=2: 2026-12-30 WI10 冷启动深度审核 pass @44e6769（九键门禁逐位合基线 RAW 2474/2413+4/2419/2477+2；10 冻结 caseOverrides 钉值逐字节命中；六 face 拒绝探针全合裁决表零静默降级；oracle @cc59fa9a 抽 12 锚 11 命中；F-1 P2=validate 通道 model_file_type 单 dot 解析≠上游两段 dot 语义致多段模型名拒绝面类型分歧、F-2 P3=WI9 回执 StringHelper 锚行 2808→2811 漂移；均 carrier WI11）#audit-20261230-2026-12-30-9900-wi10-dsl-compat-deep-audit-plan-1-3f7a91c2
