# 2026-12-29-1527-plan-readiness-audit-oversized-wi-split — 过大兼容 WI 切分后的计划可起草性审计

- Auditor: plan-readiness-auditor（冷启动独立；无前序 reviewer/executor/closure auditor 上下文）
- Date: 2026-12-29（Asia/Shanghai）
- HEAD: `b5d7b876eaf7e5394a6f279c7cb24f520fa3825f`（`docs(roadmap): split oversized compat work items with design slices`）
- Worktree: `git status --porcelain=v1` 为空（baseline 与任务指定一致）
- Scope: commit `b5d7b87` 切出的 10 个 compatibility work item：`nop-model-compat` WI6/WI14/WI15/WI16/WI17，`nop-db-schema-compat` WI6/WI13，`nop-engine-compat` WI7/WI15/WI16。
- Basis: `AGENTS.md`；`docs/context/project-context.md`；`docs/context/ai-autonomy-policy.md`；`docs/age-guides/roadmap-authoring.md` §Work-Item Sizing And The Work-Item ↔ Plan Mapping；`docs/age-guides/plan-authoring-and-execution.md` §Plan Size / Cold-Start Continuity / Format；`docs/age-guides/audit-execution.md`；`docs/architecture/nop-compatibility-work-slicing.md`（下称“切片设计”）；三条 roadmap 的 WI 行、Current Baseline、Cross-Cutting；`docs/architecture/nop-compatibility-scope.md` §4.2/§4.3/§4.5/§6/§7；`docs/architecture/nop-compat-suite.md`；`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；`docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`；`docs/architecture/nop-moonbit-module-map.md` §6.6；`docs/roadmaps/nop-parity-acceptance-roadmap.md`。

本报告是冻结记录；disposition 状态只活在 finding 的 carrier，不回写本报告。

## 覆盖范围

十个被审切片及其设计锚（全部为 unchecked）：

| # | Roadmap WI | 切片设计锚 | Roadmap 结果面 / Deliverable |
| --- | --- | --- | --- |
| 1 | `nop-model-compat` WI6 | §2.1 | 核心 XML 模型族全量加载/校验证据链（view/xdef/xmeta/xml-model） |
| 2 | `nop-model-compat` WI14 | §2.2 | 资源/配置模型族全量加载/校验证据链（dict/i18n/beans/json-config/yaml-config/yml-config） |
| 3 | `nop-model-compat` WI15 | §2.3 | 模板/生成/脚本模型族全量加载/校验证据链（8 families） |
| 4 | `nop-model-compat` WI16 | §2.4 | 待裁决模型族支持子集裁定 + 49 family 唯一 carrier 对账 |
| 5 | `nop-model-compat` WI17 | §2.5 | `asset-*` 13 families 批量归类与全量加载/校验证据链 |
| 6 | `nop-db-schema-compat` WI6 | §3.1 | 162 ORM 全量 schema/DDL 证据链 |
| 7 | `nop-db-schema-compat` WI13 | §3.2 | 162 ORM 全量 gen-migration/migrate 证据链 |
| 8 | `nop-engine-compat` WI7 | §4.1 | Excel/OOXML 格式兼容证据 + 可复用夹具 |
| 9 | `nop-engine-compat` WI15 | §4.2 | PDF/SVG/Markdown 兼容证据 + 缺失 module 边界登记 |
| 10 | `nop-engine-compat` WI16 | §4.3 | 二进制 record 编解码与格式转换兼容证据 |

范围外：不审计实际实现质量、不创建或修改 plan、不判各切片实现是否已经完成；不修改 roadmap/design/log/code。`nop-model-compat` WI7/WI13、`nop-db-schema-compat` WI7 等非本 10 片只作为交叉引用读取。

## verdict

**pass** — 零 P0、零未裁决 P1。P2 ×3（均给唯一 carrier）；未发现需 P1 阻塞的切片。附带 3 条不阻塞的残差风险。

明确回答：

1. **“一个切分 WI → 一个 2–6 phase、单一结果面的 plan”对全部 10 片成立。** 切片设计为每片各给 1 个单结果面、1 组计划骨架（10/10 均为 4 phases，落在 2–6 内）；我按切片边界独立起草了 10 份 4-phase 候选提纲（见下），每份都能落到可测 completion evidence，未发现某片必须拆成多份 plan、也没有某片细到没有独立可验证结果。
2. **roadmap 行 + 切片设计 + 指向的 owner doc 足以在不使用旧 oversized WI 文本、不使用 chat 的条件下起草 10 份 plan。** 结果面、族/输入范围、计数、carrier 边界、关键证据方向（哈希对账、全量/不抽样、`not-run` + 唯一 carrier、`digest-consistency`）均在新输入里。旧文本只在覆盖性核对阶段读取。
3. **旧义务全部被新片承接**：旧 `nop-model-compat` WI6（36 families / 8259 items）、旧 `nop-db-schema-compat` WI6（162 ORM 全量数据库层验收）、旧 `nop-engine-compat` WI7（文档/二进制格式）的义务逐项落在新片；49 family owner 标签 49/49 重映射，无 `WI6 登记` 残留，`asset-*` 13 families / 1450 items 已纠正。

P2 不阻塞 verdict；carrier 已写入各 finding。

## 方法

1. **基线**：读 `git rev-parse HEAD`、`git status --porcelain=v1`、`git show --stat b5d7b87`；确认 HEAD 为任务指定 commit 且 worktree clean。
2. **先读规范后读输入**：按任务书顺序读规范（roadmap sizing、plan format、audit format）→ 三条 roadmap 的 10 条 WI 行与 Current Baseline → 切片设计 → 指向的 owner doc（scope、suite、module map、格式/ORM 指南）。旧 pre-split WI 文本只从 `git show b5d7b87^:...` 读取，**仅用于第 3 步之后的义务覆盖性核对**，不用于起草候选 plan。
3. **冷启动模拟**：对每片只用“roadmap WI 行 + 其设计节 + 该节指向的 owner doc（+ 全局规范）”起草；不使用 chat 记忆，不引用旧 WI 的细节来补全范围。对每片产出：候选标题、单结果面、4 phases（名称 / 工作与输出 / 可测完成证据）、closure criteria、deps/prereq、候选 verify keys。未创建任何 plan 文件；提纲全部写在本报告。
4. **areté 判断**：按“plan 起草时是否足够”而非“每个实现问题是否已预解”判断；设计/adjudication first phase 按切片设计 §1 与 plan guide 明确允许。对“具体到未经来源支持的细节”作反查（例如某 family 的“全量加载”是否有定义——见 finding F-1）。
5. **机械核对**：重数 inventory 与 runner disposition 数据；比对 49 行 owner 标签与设计 §5.2；检查 10 条 WI 的 deps 与交叉指针；跑只读文档门禁、model-family guards 自测、digest-consistency；检查旧文本到新片的义务映射。未运行 `moon` 全量编译/测试（见残差风险）。
6. **证据等级**：本报告是 plan-readiness audit 的静态/结构证据，不是 draft review，不是实现或 closure 证据；verdict 只表示“现在可以起草 appropriate plan”，不表示 plan 会被 draft review 直接接受。

## 逐切片候选计划

### 候选 verify keys 的统一说明

下列 key/command 为候选，不是任何已落盘 plan 的 frontmatter；真正 plan 应把实际命令写进 `Infrastructure And Config Prereqs`/Phase Proof，并以 `node tools/plan-status.mjs --check <plan>` 收口。通用命令来自 `docs/context/project-context.md`，切片专用命令来自对应 roadmap/owner doc 的既有约定。

| 候选 key | 候选命令 | 依据 |
| --- | --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` | project-context Verification Commands |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` | project-context |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` | project-context lint/static row |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` | project-context Unit tests |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` | 仓库文档门禁；本审计实跑三者 exit 0 |
| `plan-check` | `node tools/plan-status.mjs --check <plan path>` | plan guide（plan 落盘后填具名路径） |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` | 三条 roadmap 的常设要求：凡触及 suite digest / inventory pin 的 plan verify 必须含；本审计实跑 exit 0 |
| `family-guards` | `node --test nop-compat/tools/model-family-guards.test.mjs` | 模型 49-family disposition/owner 标签守卫；本审计实跑 13/13 pass |
| `runner-tests` | `moon test -p entropy-cloud/nop-moonbit/nop-compat/runner --target all` | 候选：模型/DB 证据落 runner 数据时用；commit 消息记载 141/141×4，本审计未复跑 |
| `orm-closure` | `node nop-compat/tools/check-orm-closure.mjs` | 候选：DB 两片以 162 ORM 固定 pin/闭包为基线时用（scope §4.5 的既有 162 闭包守卫） |
| `doc-refs` | 含于 `age-docs` | — |

> `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json` 在当前环境 exit 3（upstream `nopDir` HEAD ≠ pin，按设计应 loud 失败，不是本次切分回归）。因此**不要把 `inventory-check` 当作当前必须 green 的 verify key**，除非 plan 明确处理 pin 漂移或先重新对齐 pin；`digest-consistency` 是当前可 green 的那条。

---

### 1. `nop-model-compat` WI6 — 核心 XML 模型族全量兼容覆盖

- 输入锚：roadmap 行 `nop-model-compat` WI6；切片设计 §2.1；owner doc `docs/architecture/nop-compatibility-scope.md` §4.2/§4.5。
- 候选标题：`模型族全量加载/校验证据：核心 XML（view/xdef/xmeta/xml-model）`
- 单结果面：固定 pin 下 view 947 + xdef 358 + xmeta 1028 + xml-model 582 = 4 families / 2915 items 的全量模型加载/校验证据链（不扩出 eval/generate）。
- deps/prereq：WI1（已勾选）；固定 pin inventory 与 `nop-compat/runner/model_inventory_data.mbt` 的 disposition 行；无需 WI13/WI2 作为阻断依赖。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定与四族口径 | 从 `nop-compat/suite/inventories/nop-builtin-models.json` 重数 4 族与 2915 总账；核 `model_inventory_data.mbt` 中 4 行 owner/class=`full-load`；Phase 1 写入 plan 的 `Closed Adjudication`：逐族 loader 入口（从 `modules/nop-xdefs`/`nop-vfs`/`nop-serialization` 等实读后实名，不预猜）、per-item disposition 与唯一 unsupported carrier 的判定、未知 family fail-closed | 重数命令输出 947/358/1028/582 且合计 2915；4 行 owner 与设计 §5.2 一致；Adjudication 中每族有 loader 入口和 pass/fail 判据，无未填占位 |
| 2 | 四族逐项加载/校验证据 | 新增/扩展 `nop-compat/tools` + `nop-compat/runner` 证据面（沿用 `check-orm-closure.mjs` / `model_orm_closure_data.mbt` 先例）：枚举 src+build item，逐项输出 loaded/validated 结果或唯一 unsupported carrier；未知 family、漏项、重复项 fail-closed 自测 | 2915 项每项恰好一个 disposition（0 空白/重复）；4 族各自计数闭合；负例（未知 family / 抽掉一项）非零退出；`family-guards` 通过 |
| 3 | 独立复核与 finding 修复 | 派独立 reviewer/auditor 按 `audit-execution.md` 做 draft/closure 复核；逐条处置 findings（计划内修或转 carrier）并复跑 | 复核回执入 plan 的 Draft Review Record / Closure；finding 列表全有终态或 carrier；复跑证据在案 |
| 4 | 收口与证据归档 | 跑全 verify；同步 owner doc/模块 README 的证据指针；明确“只交付 full-load 证据，不宣称 suite 兼容”的非声明；归档证据路径；plan-check;closure audit | `moon-check`/`moon-check-all`/`moon-fmt`/`moon-test-all`/`age-docs`/`plan-check` 全 exit 0；closure audit accepted；证据文件路径可重放 |

- Closure criteria：4 族 / 2915 items 全量闭合；每项有 disposition 或唯一 carrier；没有把 eval/generate 塞进本片；owner doc/README 已更新；assigned verify 全绿；独立 closure audit pass。
- 候选 verify keys：`moon-check`, `moon-check-all`, `moon-fmt`, `moon-test-all`, `age-docs`, `plan-check`, `family-guards`；触及 suite digest/inventory pin 时加 `digest-consistency`；落 runner 证据时加 `runner-tests`。
- 就绪判断：**可起草（4 phases）**。范围/计数/disposition 边界明确；证据载体沿用既有 ORM closure 先例。非阻断观察见残差风险 A（suite 无 active case 时的 claim 口径）。

### 2. `nop-model-compat` WI14 — 资源/配置模型族全量兼容覆盖

- 输入锚：roadmap WI14；切片设计 §2.2；scope §4.2/§4.5。
- 候选标题：`模型族全量加载/校验证据：资源/配置（dict/i18n/beans/json-config/yaml-config/yml-config）`
- 单结果面：6 families / 1323 items 的全量模型加载/校验证据链（其中 4 个 config 族的 IoC 加载语义不归本片）。
- deps/prereq：WI1（已勾选）；`nop-service-runtime-compat` WI1 的 IoC 加载语义是**边界引用的其他 owner**，不是本片实现义务。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定与 IoC 边界表 | 重数 6 族（dict 311、i18n 252、beans 529、json-config 108、yaml-config 99、yml-config 24 = 1323）；冻结逐族 class 与 loader 入口；写 4 个 config 族的 IoC 加载语义边界行指向 `nop-service-runtime-compat` WI1（本片只做模型族加载/校验证据） | 重数输出与 6 族计数逐一相等且合计 1323；边界表 4 行各有唯一 owner 指针、本片不重复申领；Phase 1 Adjudication 落 loader 入口 |
| 2 | 六族全量加载/校验与 IoC 边界对账 | 逐项枚举与标注（src+build 都计数）；每项 pass 或唯一 carrier；证据面落 `nop-compat/tools` + `nop-compat/runner`；config 族证据与 WI1 的 IoC 证据边界对账（不复制执行语义）；负例 fail-closed 自测 | 1323 项全有 disposition；6 族计数闭合；4 行边界对账在案；未知 family/漏项负例非零退出；`family-guards` 通过 |
| 3 | 独立复核与 finding 修复 | 独立 reviewer/auditor 复核全量性与边界不泄漏；findings 逐条修复或转 carrier；复跑 | 复核回执、finding 终态、复跑证据入 plan |
| 4 | 收口与证据归档 | 全 verify + owner doc/README 证据指针 + 明确非兼容声明 + plan-check + closure audit | assigned verify exit 0；closure accepted；归档路径可重放 |

- Closure criteria：6 族 / 1323 items 闭合；4 个 config 族的 IoC 语义仍唯一归 service-runtime WI1（无重复/无遗漏）；每项有 disposition/carrier；verify 全绿；独立 closure audit pass。
- 候选 verify keys：同 WI6，加 `digest-consistency`（如触及 pin/digest）。
- 就绪判断：**可起草（4 phases）**。IoC 边界行是明确的 out-of-slice carrier；无阻塞。

### 3. `nop-model-compat` WI15 — 模板/生成/脚本模型族全量兼容覆盖

- 输入锚：roadmap WI15；切片设计 §2.3；scope §4.2/§4.5。
- 候选标题：`模型族全量加载/校验证据：模板/生成/脚本（8 families）`
- 单结果面：xgen 282、xpl 191、xlib 171、xjs 461、xrun 63、xtask 6、flux 28、prompt 148 = 8 families / 1350 items 的全量加载/校验证据链；eval 语义不在本片重复申领。
- deps/prereq：WI1（已勾选）；`nop-dsl-compat` WI8 的 eval 语义（xjs/xrun）与 xpl 模板/表达式求值面是边界引用，不反向依赖。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定与 full-load/eval 边界表 | 重数 8 族与 1350 总账；冻结逐族 class；写边界表：xjs/xrun 的 eval → `nop-dsl-compat` WI8（带其 carrier 指针）、xpl 的模板/表达式求值 → 既有内核/dsl 承载；其余按 full-load | 重数输出 282/191/171/461/63/6/28/148 且合计 1350；8 行边界表无空项；Phase 1 Adjudication 记录每族 loader 与边界 owner |
| 2 | 八族全量加载/校验与 eval carrier 对账 | 逐项枚举 disposition（src+build）；8 族证据落 `nop-compat/tools` + runner；xjs/xrun 的 eval 部分只登记 carrier、不重复验证/不宣称；xpl 同样只按 full-load 证据，eval 面出片；负例 fail-closed 自测 | 1350 项全有 disposition；8 族计数闭合；eval carrier 对账表 3 行（xjs/xrun→dsl WI8、xpl→既有承载）；负例非零退出；`family-guards` 通过 |
| 3 | 独立复核与 finding 修复 | 独立复核边界不泄漏（尤其 eval 不被本片吞回）、全量计数；findings 处置并复跑 | 复核回执；findings 终态/carrier；复跑证据 |
| 4 | 收口与证据归档 | 全 verify + owner doc/README 证据指针 + 非兼容声明 + plan-check + closure audit | assigned verify exit 0；closure accepted；归档路径可重放 |

- Closure criteria：8 族 / 1350 items 闭合；xjs/xrun eval 与 xpl 求值面不在本片重复声明且 carrier 在案；每项 disposition/carrier；verify 全绿；closure audit pass。
- 候选 verify keys：同 WI6。
- 就绪判断：**可起草（4 phases）**。eval 边界与 owner 明确；非阻塞。

### 4. `nop-model-compat` WI16 — 待裁决模型族支持子集裁定与 49 族 carrier 对账

- 输入锚：roadmap WI16；切片设计 §2.4（及 §2.0 的 49 family 矩阵与 §5.2 标签表）；scope §4.2/§4.5/§6。
- 候选标题：`待裁决模型族支持子集裁定与 49 family 唯一 carrier 对账`
- 单结果面：mapper/register-model/xdoc/xpt 的支持子集声明 + amis-page 的 out-of-scope carrier + 49 族唯一 carrier 对账证据（均为裁定/记录结果，不是这些族的加载兼容声明）。
- deps/prereq：WI1（已勾选）；49 行 runner disposition 数据与设计 §2.0/§5.2。需要人类裁决的事项按切片设计 §1 与 autonomy policy 登记 `docs/issues/`，不靠猜测推进。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线重置与待裁决清单 | 从 `model_inventory_data.mbt`/设计 §2.0 重解析 49 行；列出 5 个目标族（mapper 36、register-model 105、xdoc 2、xpt 24、amis-page 1054 = 1221）的现状 owner/carrier；标注哪些问题需要人类裁决（如有，按 `docs/issues/` 建 issue 带重开条件） | Phase 1 Adjudication 有 49 行计数、5 族清单与逐族待决问题；需人类裁决项有 issue 路径/重开条件；无“待裁决”悬空 |
| 2 | 支持子集声明与 49 族对账 | 为 mapper/register-model/xdoc/xpt 逐族写支持子集声明 + 唯一 carrier（写入 owner doc：scope §4.2/§4.5 或切片设计指定 owner 文档）；amis-page 写 §6 out-of-scope carrier；产 49 行唯一 carrier 对账表（逐行恰一个 owner/carrier，无重复/空白、无残留 `WI6 登记`） | 5 族声明/裁定各有落盘文本；49 行表可机械核（49 行、0 重复、0 空 carrier、0 `WI6 登记`）；对账表与 runner 数据 owner 标签一致 |
| 3 | 独立复核与 finding 修复 | 独立 reviewer/auditor 复核“裁定而非加载兼容声明”的口径、49 族覆盖无缺口、人类裁决合法；findings 处置并复跑 | 复核回执；findings 终态/carrier；49 行复核证据 |
| 4 | 收口与证据归档 | 全 verify + owner doc 更新 + 归档裁定/对账证据 + plan-check + closure audit | assigned verify exit 0；closure accepted；证据路径可重放 |

- Closure criteria：5 个目标族逐族有明确支持子集声明或 out-of-scope carrier；49 族逐族唯一 carrier（0 空/0 重复/0 残留 `WI6 登记`）；无悬空“待裁决”作为兼容声明；需人类裁决项有 issue/reopen；verify 全绿；closure audit pass。
- 候选 verify keys：`moon-check`, `moon-check-all`, `moon-fmt`, `moon-test-all`, `age-docs`, `plan-check`, `family-guards`；触及 digest/inventory pin 加 `digest-consistency`。
- 就绪判断：**可起草（4 phases）**。这是一片“裁定 + 对账”的结果面；如人类裁决未决，按 plan 规范转 issue/blocked，不使 plan 失效。非阻塞。

### 5. `nop-model-compat` WI17 — `asset-*` 资源族批量归类与全量加载/校验

- 输入锚：roadmap WI17；切片设计 §2.5；scope §4.2/§4.5；`nop-compat/suite/inventories/nop-builtin-models.json` 的 13 个 asset family。
- 候选标题：`asset-* 13 族批量归类与全量加载/校验证据`
- 单结果面：13 families / 1450 items（asset-css 4、asset-csv 10、asset-graphql 6、asset-html 12、asset-java 394、asset-js 97、asset-md 74、asset-other 648、asset-properties 2、asset-sql 16、asset-ts 14、asset-txt 28、asset-xlsx 145）的批量归类与全量加载/校验证据链。
- deps/prereq：WI1（已勾选）；固定 pin inventory；Phase 1 必须先裁定“asset 文件的 full-load 证据形态”（见 finding F-1），否则不能直接进入实现。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定与 asset 证据口径裁定 | 重数 13 族 / 1450；确认 runner 13 行 class=`full-load`；界定每类资产的“加载/校验”可观察面（例如资源读取/格式可解析性 vs 仅字节准入），并明确不做超出 scope §4.2 的内容语义声明；对无法在现有 module 内成立的加载语义，登记 issue 或唯一 unsupported carrier；Phase 1 Adjudication 留下 13 行证据形态表 | 重数输出 1450 与 13 族计数逐项相等；13 行证据形态表每行有定义、loader（或“无 loader → issue/carrier”）、判定方法；无未决“full-load 但不知做什么”的行 |
| 2 | 十三族批量归类与证据生产 | 按 Phase 1 口径逐项枚举 1450 items（src+build 计数），每项 pass 或唯一 carrier；批量归类表 + 证据落 `nop-compat/tools` + runner；负例 fail-closed 自测；如属于其他格式/DSL/db owner（xlsx/sql/graphql/js 等），只做边界登记、不重复其语义验证 | 1450 项全有 disposition；13 族计数闭合；归类表 13 行；负例非零退出；`family-guards` 通过 |
| 3 | 独立复核与 finding 修复 | 独立 reviewer/auditor 复核 13 族无漏、口径不越界、carrier 唯一；findings 处置并复跑 | 复核回执；findings 终态/carrier；复跑证据 |
| 4 | 收口与证据归档 | 全 verify + owner doc/README 证据指针 + 非兼容声明 + plan-check + closure audit | assigned verify exit 0；closure accepted；归档路径可重放 |

- Closure criteria：13 族 / 1450 items 全量闭合；每项有 disposition/唯一 carrier；证据形态裁定已落盘（Phase 1）；未把 asset 内容错归到不存在的 loader 或漏出 §4.2 边界；verify 全绿；closure audit pass。
- 候选 verify keys：同 WI6。
- 就绪判断：**可起草（4 phases）**，但 Phase 1 的“asset full-load 语义”是新输入里没有定义的，必须作为 Decision 阶段先裁定（F-1，P2）。

### 6. `nop-db-schema-compat` WI6 — 162 个内置 ORM 全量数据库层 schema/DDL 验收

- 输入锚：roadmap DB WI6；切片设计 §3.1（及 §3  preamble）；scope §4.3/§4.5；`persistence-and-orm.md`；DB WI1/WI2/WI3/WI5 已交付面。
- 候选标题：`162 ORM 全量数据库层 schema/DDL 验收（逐声明方言）`
- 单结果面：固定 pin 162 ORM 在本切片确认的每个声明方言上的全量加载/校验与规范化 schema/DDL 可观察结果（不含迁移生成/执行，迁移归 WI13）。
- deps/prereq：DB WI2/WI3/WI5（已勾选）、`nop-model-compat` WI2（已勾选）、`nop-parity-acceptance` WI3（已勾选）；固定 pin inventory；Phase 1 必须先把“声明方言”集合钉死（F-3）。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定：162 ORM、闭包、方言集合、比较口径 | 从 inventory 重数 162 ORM（src 82/build 80）；复用 `nop-model-compat` WI2 的闭包口径（静态一跳 x:extends+dict、booted VFS 传递闭包；`check-orm-closure.mjs` 既有守卫）；钉死声明方言集合（对照 DB WI1 的 real-db 13 项与 WI5 plan 的 12 声明方言，见 F-3）；定义“规范化 schema/DDL 对照”= 实际建库后规范化 schema 或明确外部契约文本，不以 SQL 文本相似/自写模型单测替代；标出宿主可用性与 `not-run(host-unavailable)` 唯一 carrier | 重数 162 与 82/80 输出；闭包口径引用 WI2 owner doc 原文而非自创；方言集合枚举 N 项且每个有 WI1 capability 矩阵锚（无未决方言）；比较口径/`not-run` 口径写进 plan；Phase 1 Adjudication 记录 |
| 2 | 逐声明方言的 162 ORM 全量 schema/DDL 证据 | 对 N 方言 × 162 ORM 逐格产出：全量加载/校验 + 规范化 schema/DDL 可观察结果；缺宿主格给合法 `not-run(host-unavailable)` + 唯一 carrier；证据落 `nop-compat/tools`（`check-orm-closure.mjs` 同族）+ runner 数据 + module 测试；触及 digest/pin 的变更跑 `digest-consistency`；不抽样 | 矩阵 N×162 每格有 pass 或合法 `not-run`（0 空白格）；162 全量覆盖 0 抽样；规范化对照产物在案（非仅 SQL 文本）；`digest-consistency` exit 0；fail-closed 负例 |
| 3 | 独立复核与 finding 修复 | 独立 reviewer/auditor 复核全量性、规范化比较、`not-run` 合法性、carrier 唯一；findings 处置并复跑 | 复核回执；findings 终态/carrier；复跑证据 |
| 4 | 收口与证据归档 | 全 verify + owner doc（scope §4.5/persistence-and-orm）证据指针 + plan-check + closure audit | assigned verify exit 0；closure accepted；归档路径可重放 |

- Closure criteria：162 ORM × N 声明方言的矩阵每格有 pass 或合法 `not-run` + 唯一 carrier；全量、不抽样、规范化而不是 SQL 文本；`digest-consistency` 绿；verify 全绿；独立 closure audit pass。
- 候选 verify keys：`moon-check`, `moon-check-all`, `moon-fmt`, `moon-test-all`, `age-docs`, `plan-check`, `digest-consistency`；读/改 162 闭包时加 `orm-closure`；落 runner 证据时加 `runner-tests`。
- 就绪判断：**可起草（4 phases）**。Phase 1 钉死方言集合后 closure 才能计数（F-3，P2），设计 §3.1 的骨架本身已把“方言集合”列为基线项。

### 7. `nop-db-schema-compat` WI13 — 162 个内置 ORM 全量 gen-migration/migrate 可观察验收

- 输入锚：roadmap DB WI13；切片设计 §3.2；scope §4.3/§4.5；`persistence-and-orm.md`；DB WI3/WI5 既有迁移通道；`nop-compat` 既有 `cli:db-migration` 173 cases 与 `h2-migrate-observable` 1 case。
- 候选标题：`162 ORM 全量 gen-migration 输出与 migrate 执行可观察验收`
- 单结果面：固定 pin 162 ORM 在本切片确认的每个声明方言上的 gen-migration 输出与 migrate 执行可观察结果（含迁移历史/顺序/失败行为；不含 schema/DDL 的独立验收，归 WI6）。
- deps/prereq：WI6（unchecked）、WI5（已勾选）、`nop-model-compat` WI2（已勾选）、`nop-parity-acceptance` WI3（已勾选）；固定 pin inventory；声明方言集合与 WI6 对齐（F-3）。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定：162 ORM、声明方言、迁移可观察面、no-sampling 口径 | 重数 162 ORM 与迁移相关 inventory；确认声明方言集合同 WI6；列清可观察面：gen-migration 差分输出、migration schema/内容、changeset 顺序/version comparator、migration history、失败行为、实际建库后迁移结果；登记现有 173 `cli:db-migration` cases + 1 个 h2-migrate-observable 基线；标出缺失宿主按 `not-run(host-unavailable)` + 唯一 carrier | Phase 1 Adjudication：162 pin、方言集合、上列 6 类可观察面逐项有判据；现有 173+1 case 的消费方式在案；`not-run` 口径与 carrier 规则在案 |
| 2 | 逐方言 gen-migration/migrate 与失败行为证据 | 对 N 方言 × 162 ORM 产出 gen-migration 输出（可离线生成）与 migrate 执行可观察结果（有宿主时）；缺宿主格给合法 `not-run(host-unavailable)` + 唯一 carrier；验证 migration history/顺序/失败行为；证据落 `nop-compat/tools` + runner + module 测试；`digest-consistency` 保持绿；不抽样 | N×162 每格有 gen-migration 证据，migrate 格有 pass 或合法 `not-run`；6 类可观察面都有实例；无 SQL 文本-only 代替；`digest-consistency` exit 0；负例 fail-closed |
| 3 | 独立复核与 finding 修复 | 独立 reviewer/auditor 复核全量性、可观察面齐全、`not-run` 合法、carrier 唯一；findings 处置并复跑 | 复核回执；findings 终态/carrier；复跑证据 |
| 4 | 收口与证据归档 | 全 verify + owner doc 证据指针 + plan-check + closure audit | assigned verify exit 0；closure accepted；归档路径可重放 |

- Closure criteria：162 ORM × N 声明方言的 gen-migration 格全部有证据，migrate 格每格 pass 或合法 `not-run` + 唯一 carrier；6 类迁移可观察面均有断言；不以 SQL 文本或样例替代；verify 全绿；独立 closure audit pass。
- 候选 verify keys：同 DB WI6。
- 就绪判断：**可起草（4 phases）**。与 WI6 的结果面边界（schema/DDL vs gen-migration/migrate）不重叠；依赖 WI6 合理。

### 8. `nop-engine-compat` WI7 — Excel/OOXML 文档格式外部契约兼容

- 输入锚：roadmap engine WI7；切片设计 §4.1（及 §4 preamble）；`data-formats-and-records.md`；`nop-engines-formats` WI25（`nop-excel`）/WI26（`nop-ooxml`）已勾选面。
- 候选标题：`Excel/OOXML（xlsx/pptx/docx）外部文件读写契约兼容证据 + 可复用夹具`
- 单结果面：Excel/OOXML（xlsx/pptx/docx）外部文件读写的字节编码、往返损失规则、显式拒绝与外部可观察输出证据 + 可复用夹具（不含 PDF/SVG/Markdown/Word 文档模型/二进制 record）。
- deps/prereq：`nop-engines-formats` WI25/WI26、`nop-parity-acceptance` WI1（均勾选）；既有 `nop-compat` suite format surface 无 active cases（见残差风险 A）。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定：格式面、字节/往返判定、夹具设计 | 实读 `modules/nop-excel` 与 `modules/nop-ooxml` 已交付面；列清 xlsx/pptx/docx 三格式的外部读写可观察面（字节编码、round-trip loss 规则、显式拒绝）；裁定证据通道（module contract vectors + fixture 为主，suite active cases 由 `nop-parity-acceptance` WI6 另片扩容——本片不把未扩 case 冒充 pass）；标出缺失能力 carrier | Phase 1 Adjudication：3 格式 × 可观察面表格无空项；每条有 fixture/测试落点与期望来源（固定 pin Nop 参考）；证据通道决定与 non-claim 口径在案；缺失能力有 `not-run(missing-capability)` 唯一 carrier |
| 2 | 兼容证据与显式拒绝面 | 实现并落盘可复用夹具与 module 契约证据（`modules/nop-excel`/`nop-ooxml` 测试 + `nop-compat/tools` 必要守卫）；覆盖字节/往返损失/未知或不支持格式显式拒绝；登记宿主/缺失能力边界；不修改只读 suite 镜像 | 3 格式均有可复用 fixture 与 pass 证据；round-trip 损失规则逐条有断言/记录；未知/不支持格式负例显式拒绝；四后端测试通过；carrier 唯一 |
| 3 | 独立复核与 finding 修复 | 独立 reviewer/auditor 复核证据是否外部可观察、是否只测内部实现、invariants 不泄漏；findings 处置并复跑 | 复核回执；findings 终态/carrier；复跑证据 |
| 4 | 收口与证据归档 | 全 verify + owner doc（data-formats-and-records）/module README 证据指针 + plan-check + closure audit | assigned verify exit 0；closure accepted；归档路径可重放 |

- Closure criteria：xlsx/pptx/docx 三格式的字节/往返/拒绝证据齐全；可复用夹具在仓；无 suite 只读镜像修改；显式非兼容声明（若 suite 无 active cases）；verify 全绿；独立 closure audit pass。
- 候选 verify keys：`moon-check`, `moon-check-all`, `moon-fmt`, `moon-test-all`, `age-docs`, `plan-check`, `digest-consistency`（触及 suite 只读镜像/digest 时）。
- 就绪判断：**可起草（4 phases）**。范围边界（Excel/OOXML 三格式 vs WI15/WI16）清楚；证据通道需在 Phase 1 裁定（残差风险 A）。

### 9. `nop-engine-compat` WI15 — PDF/SVG/Markdown 与缺失 module 边界

- 输入锚：roadmap engine WI15；切片设计 §4.2（及 §4 preamble）；`data-formats-and-records.md`；`nop-engines-formats` WI27（`nop-pdf`）/WI28（`nop-svg`）/WI29（`nop-markdown-ext`）已勾选面；`nop-moonbit-module-map.md` §6.6。
- 候选标题：`PDF/SVG/Markdown 兼容证据与缺失 module 边界登记`
- 单结果面：PDF/SVG/Markdown 三格式外部格式兼容证据 + Word 文档模型（`nop-office-model`/`nop-office-doc-model`）、`nop-mermaid`/`nop-converter`/`nop-tablesaw` 的缺失 module 边界登记（每项唯一 carrier + 重开条件）。
- deps/prereq：`nop-engines-formats` WI27/WI28/WI29、`nop-parity-acceptance` WI1（均勾选）；缺失 module 未列入 module map §6.6，也无 engines-formats 交付 WI。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定：三类格式 + 缺失 module 边界清单与裁定 | 实读 `modules/nop-pdf`/`nop-svg`/`nop-markdown-ext` 已交付面；列清 PDF/SVG/Markdown 的字节编码/round-trip/拒绝可观察面与 fixture 落点；逐项列出 5 个缺失 module 名，按 `data-formats-and-records` 与 module map §6.6 证明其“未交付/未立项”，并裁定每项是“本片显式 `not-run(missing-capability)` + 唯一 carrier”还是需要另立 module 交付（若需要，转 issue/其他 roadmap，不在本片偷偷扩 scope）；证据通道同 WI7 Phase 1 | Phase 1 Adjudication：3 格式表 + 5 缺失 module 行（共 8 行）无空项；每行有裁定、carrier、reopen 条件；无“按契约扩展”留成无限实现范围 |
| 2 | 格式证据与 `not-run(missing-capability)` 登记 | 为 PDF/SVG/Markdown 落可复用 fixture + module 契约证据，覆盖字节/往返/显式拒绝；5 个缺失 module 落 `not-run(missing-capability)` 唯一 carrier + 重开条件（写入 owner doc/module README）；不修改 suite 只读镜像 | 3 格式各有 fixture 与 pass 证据或显式不支持；5 个边界行全部有唯一 carrier 与重开条件；无静默裁剪；四后端测试通过 |
| 3 | 独立复核与 finding 修复 | 独立 reviewer/auditor 复核缺失 module 不被静默裁剪、不被擅自实现扩 scope、格式证据外部可观察；findings 处置并复跑 | 复核回执；findings 终态/carrier；复跑证据 |
| 4 | 收口与证据归档 | 全 verify + owner doc/README 证据指针 + plan-check + closure audit | assigned verify exit 0；closure accepted；归档路径可重放 |

- Closure criteria：3 格式兼容证据/拒绝面齐全；5 个缺失 module 每个有唯一 `not-run(missing-capability)` carrier + 重开条件（或依裁定转出且有载体）；无静默裁剪；verify 全绿；独立 closure audit pass。
- 候选 verify keys：同 engine WI7。
- 就绪判断：**可起草（4 phases）**；但 Phase 1 必须把“按契约扩展承载 or not-run”的二义性关掉（F-2，P2），否则 scope 可膨胀成 module 交付。

### 10. `nop-engine-compat` WI16 — 二进制 record 编解码与格式转换

- 输入锚：roadmap engine WI16；切片设计 §4.3（及 §4 preamble）；`data-formats-and-records.md`；`nop-engines-formats` WI24（`nop-record-codec`，原 `nop-record-netty`）已勾选面；`nop-engines-formats` WI23（`modules/nop-record`）。
- 候选标题：`二进制 record 编解码与格式转换的外部字节/内容兼容证据`
- 单结果面：二进制 record 编解码与格式转换的字节编码、往返损失规则、显式拒绝与外部可观察结果证据；不重复 record-mapping 语义（归 engine WI6）。
- deps/prereq：`nop-engines-formats` WI24、`nop-parity-acceptance` WI1（均勾选）；`nop-record-codec`/`nop-record` 已交付面；record-mapping 边界单列。

| # | Phase 名称 | 工作 / 输出 | 可测完成证据 |
| --- | --- | --- | --- |
| 1 | 基线锁定：record 编解码与格式转换边界 | 实读 `modules/nop-record-codec`（WI24 交付，`src/codec`）与 `modules/nop-record` 的 codec/转换面；列清字节编解码（端序/长度前缀/帧/编码）、格式转换面对、往返损失规则与不支持格式显式拒绝的可观察面；明确 record-mapping 归 engine WI6 不在本片；证据通道同 WI7 Phase 1 | Phase 1 Adjudication：编解码与转换面清单（每行有输入字节/输出字节或内容、fixture 落点、期望来源）；record-mapping 排除行；缺失能力 `not-run(missing-capability)` carrier 口径 |
| 2 | 字节/往返/拒绝证据与夹具 | 在 `modules/nop-record-codec`（及必要的 `nop-record`）落 fixture/契约证据，覆盖字节编码、往返损失、格式转换、不支持格式显式拒绝；不修改只读 suite；负例 fail-closed | 每个编解码/转换面有可复用 fixture 与 pass 证据；字节级断言（非文本占位）；不支持格式显式拒绝；四后端测试通过；carrier 唯一 |
| 3 | 独立复核与 finding 修复 | 独立 reviewer/auditor 复核证据为字节/内容级、round-trip 损失不隐藏、record-mapping 不重复；findings 处置并复跑 | 复核回执；findings 终态/carrier；复跑证据 |
| 4 | 收口与证据归档 | 全 verify + owner doc/module README 证据指针 + plan-check + closure audit | assigned verify exit 0；closure accepted；归档路径可重放 |

- Closure criteria：二进制编解码与格式转换面各有字节级/内容级证据；往返损失规则与拒绝语义显式；record-mapping 不被重复列入；verify 全绿；独立 closure audit pass。
- 候选 verify keys：同 engine WI7。
- 就绪判断：**可起草（4 phases）**。与 WI7/WI15 结果面互斥（Excel/OOXML、PDF/SVG/Markdown vs 二进制 record），record-mapping 明确出片。

## 机械核对

以下均为只读/无源的核对结果（工作树只新增本报告；本报告写完后不再改其他文件）：

1. **Git 基线**：`HEAD=b5d7b876eaf7e5394a6f279c7cb24f520fa3825f`，`git status --porcelain=v1` 为空（写入本报告之前）。
2. **Roadmap 图（`_tmp/roadmap-deps-parse.mjs`，只读 ad hoc 解析）**：`roadmaps=19 work_items=377 checked=286 unchecked=91`；`unresolved_deps=0`；`cycles=0`；`cyclic_sccs=0`；`checked_open_direct=0`；`checked_open_transitive=0`。与 commit 消息的计数一致。
3. **10 片状态**：10 条 roadmap 行全部为 `- [ ]`（unchecked），均有 `设计见 docs/architecture/nop-compatibility-work-slicing.md §...` 与对应 Owner 指针；deps 全部可解析。
4. **设计节完整性**：切片设计有 10 个「单结果面」与 10 个「计划骨架（4 phases）」；10 个骨架 phase 数均 4（∈ 2–6）；无非 2–6 或缺失骨架的切片。
5. **家族计数（从 `nop-compat/suite/inventories/nop-builtin-models.json` 独立重数）**：49 families / 11008 items；`asset-*` = 13 families / 1450 items。模型 5 片：4/6/8/5/13 families、2915/1323/1350/1221/1450 items（逐项与设计 §2.1–§2.5、§6 一致）；5 片直接管家族合计 36 families / 8259 items。
6. **49 行 owner 标签**：设计 §5.2 的 49 行与 `model_inventory_data.mbt` 的 `rows[].owner` 实测 **49/49 完全一致**；owner 中含 `WI6 登记` 的残留 = **0**；runner 总计数 `families=49, items=11008, src+build=11008`。
7. **旧义务覆盖（旧文本仅在核对阶段读取）**：
   - 旧 `nop-model-compat` WI6：显式/待裁决的 36 个直接 family（view/xdef/xmeta/xml-model；dict/i18n/beans/json-config/yaml-config/yml-config；xgen/xpl/xlib/xjs/xrun/xtask/flux/prompt；mapper/register-model/xdoc/xpt；13 个 asset-*）全部有新片归属；amis-page 的 out-of-scope carrier 在案；跨 roadmap carrier 行（rule/xwf/task/stream→engine WI1–WI4；action-auth/data-auth→service-runtime WI4；dialect/migration→db WI1/WI3；sql-lib→orm WI7；record-mappings→dsl WI8；xjs/xrun eval→dsl WI8；beans/IoC→service-runtime WI1）在 §2.0/§5.2 中逐条保留。
   - 旧 `nop-db-schema-compat` WI6 的 162 ORM 全量加载/校验/DDL/gen-migration/migrate + 哈希对账 + 闭包 + digest-consistency + no-sampling 义务，由 §3 preamble + §3.1（schema/DDL）+ §3.2（gen-migration/migrate）分割承接，无义务丢失。
   - 旧 `nop-engine-compat` WI7 的 Excel/OOXML docx/xlsx/pptx、PDF/SVG/Markdown、Word 模型/mermaid/converter/tablesaw 边界、二进制 record 编解码、格式转换、字节/往返/拒绝义务，由 §4.1/§4.2/§4.3 三片逐项承接；旧 deps `nop-engines-formats` WI24–WI29 被拆到对应三片（WI7←25/26，WI15←27/28/29，WI16←24），无缺失。
8. **指针/依赖闭环**：设计 §5.1 声称的指针（model WI2→db WI6/WI13；model WI8 deps 加 WI14–17；db WI8 加 WI13；engine WI8/WI10 加 WI15/WI16；parity WI13 加 db WI13；reference WI7 加 engine WI15/WI16；reference WI1/reference acceptance 模型族→WI16；dsl roadmap 模型族→WI6/WI14–17；roadmaps README 数据库硬门槛→model WI2 + db WI6/WI13；runner owner 标签）逐项抽查/复核命中；模型 WI8 deps 已含四片，DB WI8 已含 WI13，engine WI10 已含 WI15/WI16，engine WI8 已含 WI15/WI16，parity WI13 已含 db WI13。
9. **文档门禁（本审计实跑）**：`check-doc-references.mjs` exit 0（172 active docs）；`check-doc-timeliness.mjs` exit 0（68 docs）；`check-docs-garbled.mjs --blocking` exit 0（输出 `_tmp/docs-garbled-check`，write 侧临时报告，非交付路径）。
10. **模型 family 守卫（本审计实跑）**：`node --test nop-compat/tools/model-family-guards.test.mjs` → 13 tests / 0 fail / 0 skip（包含未知 family、owner/count drift 负例自测）。
11. **digest 门禁（本审计实跑）**：`node nop-compat/tools/check-digest-consistency.mjs` exit 0（digest/pin/branch references 一致）。
12. **`check-inventory.mjs`（本审计实跑）**：exit 3，消息为 `HEAD 274838… != pinnedCommit 5b0e96… — regenerate the inventory at the new pin`。这是 upstream `nopDir` 漂移触发（已冻结的 pin 守卫按设计 loud 失败），**不是**本次切分导致；不要把这一条当当前 green 门禁。
13. **未运行**：未运行 `moon check` / `moon test --target all` / `runner-tests` / `orm-closure` 全量 gate（本次审计是计划可起草性静态审计，不重新证明实现绿色；commit 消息记载的 141/141×4 仅作参考，本报告不据此宣称已复跑）。未修改任何 roadmap/design/plan/code/log。

## findings

**P0：无。**
**P1：无。**
**P2：3 条（均非阻塞，均给唯一 carrier）。**

### F-1 · P2 · `asset-*` 切片的“全量加载/校验”缺少可操作语义（异质资产被一个 `full-load` 口径兜底）

- **Anchor**: `docs/architecture/nop-compatibility-work-slicing.md` §2.5（`asset-*` 资源族批量归类与全量加载/校验）；以及 `nop-compat/runner/model_inventory_data.mbt` 的 13 个 `asset-*` 行（`classes:["full-load"]`）。
- **Evidence**: 13 个 asset family 共 1450 items，但内容异质：`asset-java` 394 items（`.java` 源/生成资源，如 `IStdDomainHandler.java`、`XDefConstants.java`），`asset-xlsx` 145（`.xlsx`），`asset-other` 648（`.beans`、`generate-readme.task.xml.example` 等），另有 `asset-js`/`asset-html`/`asset-sql`/`asset-ts`/`asset-graphql`/`asset-md`/`asset-csv`/`asset-txt`/`asset-css`/`asset-properties`。切片设计 §2.5 只写“保留 `full-load` 口径并逐族全量加载/校验”；`docs/architecture/nop-compatibility-scope.md` §4.5 只说“逐族语义深验由各能力 roadmap 的对应 work item 承载”，没有定义 asset 的 loader/校验判据。代码检索（modules、nop-compat/tools、nop-compat/runner，排除 inventory/guard 数据）未找到针对 `asset-*` 的 loader 或校验实现。
- **Severity rationale**: P2（minor）。设计 §1 明确允许 Phase 1 为设计/adjudication 阶段，切片设计 §2.5 的 phase 骨架也把“资源族归类口径”列在 Phase 1；所以 cold planner 仍可写出一份 4-phase plan 并在 Phase 1 裁定。但若不裁定，可能把 `asset-xlsx`/`asset-sql`/`asset-java` 误当成有现成 loader 的 semantic full-load，或把应归其他 owner 的内容语义吞入本片，导致 plan 规模/closure 证据形态失控。故非阻塞，但必须带 carrier。
- **Why-new**: 已查 `docs/audits/`（2026-12-27 的 `2026-12-27-2000-wi17-stage2-open-audit.md` F-2 只指出 `yaml-config` 桶命名误导）与 `docs/issues/`，无针对 `asset-*` 的 full-load 语义/loader 缺失的记录；`docs/plans/nop-model-compat/2026-12-29-7800-wi1-model-inventory-harness-plan.md` 只记录 13 vs 14 计数和 disposition，未定义 asset 的加载语义。
- **Suggested carrier / Disposition**: → `nop-model-compat` WI17（其 Phase 1 Decision 必须把 13 族 asset 的“加载/校验”可观察判据写入 owner doc；无法在现有 module 成立的语义记 issue 带重开条件，不冒充 loader）。

### F-2 · P2 · engine WI15 的“按契约扩展承载或显式 not-run”二义：可能把未立项 module 的实现偷塞进兼容 slice

- **Anchor**: `docs/architecture/nop-compatibility-work-slicing.md` §4 preamble（“缺 module/能力时只能按契约扩展承载或登记 `not-run(missing-capability)` 唯一 carrier”）与 §4.2（Word 文档模型 `nop-office-model`/`nop-office-doc-model`、`nop-mermaid`/`nop-converter`/`nop-tablesaw`）。
- **Evidence**: `docs/architecture/nop-moonbit-module-map.md` §6.6（文档/格式）列出的已规划 module 只有 `nop-record`、`nop-record-codec`（原 `nop-record-netty`）、`nop-excel`、`nop-ooxml`、`nop-pdf`、`nop-svg`、`nop-markdown-ext`；未出现 `nop-office-model`/`nop-office-doc-model`/`nop-mermaid`/`nop-converter`/`nop-tablesaw`，`nop-engines-formats-roadmap.md` 也无这些 module 的交付 WI。`nop-engine-compat` Current Baseline 明确说它们“未列入 `nop-engines-formats` 交付清单（§6.6 亦未立项）”。但 §4.1–§4.3 又给“按契约扩展承载或显式 not-run”的开放选择。
- **Severity rationale**: P2（minor）。两种读法的规模差异巨大：前者可能是新建 5 个 module 的多年期交付（不应属于本 roadmap），后者是一次登记 + carrier。cold planner 会在 Phase 1 裁定（并受 autonomy policy 约束：不能改产品 scope），所以不阻塞起草；但若不在 Phase 1 明说默认/权限，draft 可能产出必须拆成新 module WI 的 plan，或悄悄把范围缩成 not-run 而不记录裁定。P2。
- **Why-new**: 现有 `nop-engine-compat` 旧 WI7（pre-split）也有同样“按契约扩展承载或显式 not-run”的措辞，但历史上该 roadmap 的 WI4 等都已用“module 契约测试 + 宿主边界声明，不触 suite manifest”的先例裁定；`docs/audits/`、`docs/issues/` 没有针对这 5 个 module 缺失/边界载体的记录，也没有针对 split 后 WI15 的这条二义性的 finding。此前的 split commit 说明只宣称“不新增兼容要求”，没有落这个裁定。
- **Suggested carrier / Disposition**: → `nop-engine-compat` WI15（Phase 1 Decision 逐项裁定：未立项 module 只走 `not-run(missing-capability)` 唯一 carrier + 重开条件，或显式转新 module WI / issue；不得在本片默认承诺实现）。

### F-3 · P2 · DB 两片的“声明方言”集合没有在切片输入里钉死（13 real-db vs 12 声明方言）

- **Anchor**: `docs/architecture/nop-compatibility-work-slicing.md` §3/§3.1/§3.2（“每个声明方言”）；对照 `docs/roadmaps/nop-db-schema-compat-roadmap.md` WI1（real-db 13 项，含 `mysql5.7`）与 `docs/plans/nop-db-schema-compat/2026-12-29-a300-wi5-db-real-matrix-plan.md` Current Baseline（“12 声明方言”，列 H2/PostgreSQL/MySQL/MariaDB/Oracle/MSSQL/DM/DB2/DuckDB/TDengine/PostGIS/H2GIS，不含 mysql5.7）。
- **Evidence**: roadmap DB WI1 明确“13 个 `real-db`（db2/dm/duckdb/h2/h2gis/mariadb/mssql/mysql/mysql5.7/oracle/postgis/postgresql/tdengine）”，WI1 计划也把 mysql 与 mysql5.7 作为两条独立 real-db 条目（`mysql5.7` 无独立 selector，经 mysql 族名匹配）；而 DB WI5 已接受 plan 的基线用 12 声明方言（把 mysql5.7 作为 mysql 族变体，未列入宿主矩阵）。切片设计只用“每个声明方言”，未枚举，也未说以哪个集合为准；这也是 closure 计数的基数（162×13 还是 162×12）。
- **Severity rationale**: P2（minor）。切片设计 §3.1 的 Phase 1 已经列了“方言集合”为基线确认项，WI1 的已勾选 capability 矩阵可作裁定锚，cold planner 可以起草 plan 后在 Phase 1 关掉；但如果不早关，draft 的 closure criteria/verify 可能按错基数写，或者把 mysql5.7 漏掉一个方言格。非 P1，因为存在明确的 owner doc 依据可在第一 phase 解决。
- **Why-new**: 未查见已有 audit/issue 记录这一 13 vs 12 差异；本次是首次以“声明方言”为切片 closure 基数重述该问题。`docs/issues/` 中没有相关条目。
- **Suggested carrier / Disposition**: → `nop-db-schema-compat` WI6（Phase 1 在 plan 的 Closed Adjudication 中钉死 N 并给每方言锚：要么 13 个 real-db 全部纳入、说明 mysql5.7 的 evidence 形态；要么明确 12 宿主矩阵的裁定理据并说明 mysql5.7 归并到 mysql 的 carrier；WI13 复用同一集合）。

## 残差风险（不构成 finding，不要求 carrier）

- **A · suite 证据通道未在切片输入里写死（模型 + engine 共面）。** 切片设计 §2.1–§2.5 写“全量加载/校验证据与套件报告”，§4 preamble 写“三个切片都以固定版本 `nop-compat` 套件与 Nop 参考 record 为 oracle”；但 `nop-engine-compat` Current Baseline 明确 `format`/`protocol` surface 无 active cases（既有 220 cases 不覆盖这些引擎语义），`nop-model-compat` Current Baseline 也说 `dsl` surface 仅 xdef/xdsl/xmeta/xpl 四个 feature，api/xbiz/orm 的 `dsl` 覆盖缺口由 WI13 登记、由 `nop-parity-acceptance` WI4/WI6 扩容。已接受先例（engine WI4 plan Closed Adjudication (d)；model WI5 plan 的 suite 零触碰裁决）说明 module 契约向量/内部 harness + owner-doc 边界登记是可落地的证据形，但不能冒充“suite 兼容声明”。候选 plan 的 Phase 1 必须把这一点写进 `Closed Adjudication` 并引用 `nop-parity-acceptance` WI4/WI6 作为 suite 扩容载体；否则有把“内部证据”夸成“兼容声明”的风险。这不是本次切分新增的阻塞；设计 §1 的 first-phase design 也覆盖。
- **B · WI16/WI15 的人类裁决可能延长 plan 的活期。** WI16 的 4 个“待裁决”族与 WI15 的缺失 module 边界，都可能需要 owner/human 决定（scope 产品范围）。按切片设计 §1 + autonomy policy，这类项应落 `docs/issues/` 带重开条件或显式阻塞；plan 本身仍成立（决策面）。若没有及时创建 issue，问题会表现为 plan 卡在未勾选的 Decision item 上——那是执行/bookkeeping 风险，不是 plan-readiness 失败。
- **C · 本报告没有复跑实现级门禁。** 本次只跑文档门禁、family-guards 自测与 digest-consistency（exit 0）。`check-inventory.mjs` 因 upstream `nopDir` 漂移 exit 3；`moon check/test`、`runner-tests`、`orm-closure` 未复跑。故本报告只证明“plan 可起草 / 结构成立”，不证明当前树实现/测试绿色，也不构成 draft review 或 closure audit。

## 审核结论（一句话）

在 HEAD `b5d7b87` 上，10 个切分 WI 都拥有单一结果面、2–6 phase 的合理边界和可起草的证据方向；roadmap + 切片设计 + owner doc 足以让冷启动 planner 不依赖旧 oversized WI 文本写出 10 份 plan。verdict: **pass**（0 P0 / 0 P1；3 个 P2 均带 carrier，不阻塞）。
