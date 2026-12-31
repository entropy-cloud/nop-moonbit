---
status: active
mission: nop-orm-compat
work-item: WI13
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, check-test-counts, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-16000-wi13-open-audit-findings-fix-plan WI13 开放式审核 findings 自动修复（OA-1..OA-5 消费 + OA-6 顺手 + OA-7 观察登记；OA-1 采混合路线：权威面裁定 + nop-dao 编译缝最小交付 + ISS-0059 登记）

> 来源：`docs/audits/2026/2026-12-31-orm-compat-wi12-open-audit.md`（冻结开放式审核报告，verdict needs revision，恰 7 findings：P1×3 OA-1..OA-3、P2×2 OA-4/OA-5、P3×2 OA-6/OA-7；routing：OA-1..OA-5 → WI13，OA-6 watch-only（WI13 顺手），OA-7 无独立 carrier；roadmap Open Audit 回执在案）。
> 相关：本 roadmap WI11 findings-fix 先例；nop-model-compat WI11 findings-fix 先例（权威面裁定 + issue booking + additive 新基线验收）；WI9 交付计划（行为面修复形制）。
> Coordinator rulings（2026-12-31，lead）：(1) bare `WI13`；plan-id `16000`（OQ2 确认：目录实核最高 15300，+700 步进；无冲突）。(2) worktree `../worktrees/nop-moonbit-nop-orm-compat`（branch `nop-orm-compat`）；主 checkout 不触碰；日志 append-only 续用。(3) receipt 语法全集承继（-uall 展开、禁未核验 64-hex 变量入 blanket re.sub、log prose 零字面 hash、Closure accepted 禁 `findings=` token、proof line 落 Verification 节内、恰一尾换行、commit CLI `-- $FILES`；**WI11 里程碑前缀豁免教训**：coordinator 将于终快照前勾选 WI13 或勾选后重收敛不动点——executor 不勾 roadmap、不翻 plan status）。(4) suite 只读；Nop 只读（pin 探针产物落 `_tmp/`）；ISS-0054 冻结零触碰。(5) 审计者排除 = 本 roadmap WI1–WI12 全部 actor + 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(6) roadmap WI13 勾选 = coordinator 专属；WI1–WI12 勾选态零触碰。(7) 门禁基线 `2658,2601,2603,2663`；OA-1/OA-2/OA-3/OA-6 增测试为有意 additive 漂移——不承诺零漂移，验收 = executor 实测新基线逐位记录 + `check-test-counts.mjs <新基线>` exit 0 + 对旧基线增量对账表（OQ5 确认，check-test-counts 新键入 verify 集）。(8) **OA-1 路线裁定（OQ1 确认）= 混合路线 (c)**：权威面裁定（本体层 = 上游 nop-orm-eql 模型感知编译层；port 对应 = nop-dao 编译缝）+ `compile_sql` 面补全租户 eq 注入最小交付 + 一般 EQL AST 注入/ShardMarkerInjector/fanout 引擎资格面 ISS-0059 booking；裁定落 roadmap 权威面。(9) OA-7 `delete_direct` 死分支 = 行为保持机械清除；WI11 计划 Independence `<待派>` 标签规范化机械勘误（WI9 Closure 先例）。(10) **OQ3 裁定 = 上游语义优先**：全冷却抛错投影采用 API 面破坏性变更（route 返回面随改），调用方 slice/session 面同批更新，无兼容 shim。(11) OQ4：OA-6 断言形留 executor 按可表达性二选一，落选路径记披露注记。
> 规划探针（2026-12-31，实探在案，只读，main @ `f591e71`）：(1) **上游注入层归属实读**：编译期默认过滤本体在 nop-orm-eql `EqlTransformVisitor.collectDefaultEntityFilter`（L454–470）+ join 主表注入（L517–520）；`EqlCompiler` L106 `ShardMarkerInjector.inject`；`GenSqlHelper.addFixedFilter`（L109/L233/L699）承载 load/lock/delete/update SQL（持久 driver 调用）——注入分布两层（EQL 编译层 SELECT 族 + 持久 driver 层）；port nop-eql 零模型依赖（仅 import nop-core/value）→ 模型感知编译缝 = nop-dao（audit「归 WI6/WI7」路由目标本不存在）。(2) port `compile_sql`（logical_delete.mbt L182–199）已注入 flag 半件，租户半件缺失（tenant 包有 `tenant_filter`/`TENANT_PARAM`/`TenantProvider` 未接入）。(3) OA-2：shard.mbt L142 Fanout 空集硬编码 → 单逻辑表；`ShardError` 闭集仅 `EShardConditionMissing`；上游 OrmErrors L358/L367 无投影；wbtest L86–88 钉退化。(4) OA-3：routing.mbt L63 单冷却槽/无阈值/无时钟/冷却读落写库；上游 ReplicaChannel L23/L43/L50/L65 + ReadWriteRoutingDataSource L135–152；txn_wbtest INV-RW2 钉漂移。(5) ISS-0059 空位（现最高 ISS-0058）。(6) OA-4/OA-5 锚实读（ISS-0058 (a)3、WI6 行改注、nop-eql semantic.mbt L43–74 Capability 三方言、README L40 延期行）。

## Current Baseline

- WI1–WI12 全 [x]（WI12 报告冻结 findings 7）；main @ `f591e71`（WI12 tick 后；审计对象基线 fda4308）clean；门禁基线 `2658,2601,2603,2663`。
- OA-1..OA-7 现态如来源行探针所述（三 P1 兼容语义缺口 + 两 P2 勘误 + 两 P3 观察）。

## Goals

- **OA-1（混合路线，裁定 8）**：① roadmap 权威面裁定（本体层归属 + 「归 WI6/WI7」勘误 + 双轨处置 + ISS-0059 指针）+ nop-dao README Non-Goal 表行与 tenant/logical_delete 头注同步勘误；② `compile_sql` 补租户 eq 注入（`TenantProvider` + `TENANT_PARAM`；模型 `tenant_prop` 活位时注入、disable 位透传；常量插值形沿既有并诚实披露）+ 测试族（租户注入可观察/disable 位/非租户模型零注入）；③ ISS-0059 新增（三面分节：一般 EQL AST collectDefaultEntityFilter 注入、`ShardMarkerInjector` 表标记改写、fanout 归并执行引擎资格面 SELECT-only/ROW_LIMIT；逐面重开条件）。
- **OA-2（行为面 fail-closed）**：`ShardError` 增 `EShardFanoutNotSupport`（字面 `nop.err.orm.shard.fanout-not-support`）；`resolve_shard` 增 physical 全集入参——空集 fail-closed、非空真展开；`fanout_plan` 直调面零回归；wbtest 退化路由测试改钉 fail-closed + 新增空集抛错/N 表展开；README「空 physical 回退」表述勘误；ROW_LIMIT/SELECT-only 归 ISS-0059。
- **OA-3（行为面投影校正，裁定 10）**：per-replica 冷却态 + 失败阈值 + 时钟注入 seam + 时间半开 + 冷却副本不落写库（跳过取下一可用副本）+ 全冷却抛错投影（`ERR_ORM_NO_REPLICA_AVAILABLE` 名面；API 破坏性变更随改调用方，无 shim）；头注 INV-RW1/2/3 按上游逐谓词重写（删「回落写库 = fail-safe」冒充表述）；INV-RW2 重钉 + 新增五谓词测试族；txn README 保真表同步。
- **OA-4（登记面勘误）**：ISS-0058 (a)3 收窄为方言死标志单件（能力位半件移出，注明已交付锚 semantic.mbt L43–74）；roadmap WI6 行改注 + Deep Audit Record erratum 行同步收窄；重开条件随刷新。
- **OA-5（owner-doc 勘误）**：nop-eql README L40 延期行刷新——删除已注销/已交付 carrier 指向，指向 ISS-0058 为唯一延期登记面。
- **OA-6（顺手）**：cache_wbtest 边界测试增独立期望断言（二选一，落选路径记披露注记）。
- **OA-7（机械顺手，裁定 9）**：`delete_direct` 死分支删除（行为保持 + 零回归实证）；WI11 计划 Independence 行 `<待派>` → `morm11-fix-auditor`。
- 修后门禁复跑（新基线 additive 对账）；`docs/audits/` 零字节；冻结计划（WI1–WI10）正文零字节。

## Non-Goals

- 一般 EQL AST 注入实现、`ShardMarkerInjector` 表标记改写、fanout 归并执行引擎（ISS-0059 登记）。
- nop-eql / nop-query 源码改动（OA-5 仅 README 叙述行）。
- roadmap 勾选面；`docs/audits/` 编辑；冻结计划正文编辑（WI11 计划仅 Independence 一行）。
- ISS-0054 触碰；ISS-0058 除 (a)3 与重开条件外改动。
- nop-compat 套件、Nop 上游、既有已交付语义重做；log 历史行回改。

## Task Route

- Type: `implementation change`（行为面 fail-closed/投影校正 + 编译缝最小交付 + 登记/勘误面）
- Owner Docs: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`（对照节同步或显式记录无需更新）；`docs/age-guides/issue-writing.md`（ISS-0059 形制）
- Skill Selection Basis: `nop-git` + audit-execution + WI9 行为面形制 + findings-fix 先例。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`/Volumes/data2/app/worktrees/nop-moonbit-nop-orm-compat`（branch `nop-orm-compat`，coordinator 重建确认）；主 checkout 不触碰；日志 `docs/logs/2026/12-31-nop-orm-compat.md`。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dao && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `cd modules/nop-dao && export PATH="$HOME/.moon/bin:$PATH" && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `check-test-counts` | `node tools/check-test-counts.mjs <新基线>`（executor 实测 additive 新基线后回填） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-31-16000-wi13-open-audit-findings-fix-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-orm-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

上游 pin 只读 checkout @ `5b0e96ca…`（探针产物落 `_tmp/`）；`NOP_PG_LIVE_TESTS` 不设；无端口/密钥前置。

## Phase 1 — OA-2 分片 fail-closed + OA-3 读写路由投影校正（行为面）

Targets: `modules/nop-dao/src/shard/`、`modules/nop-dao/src/txn/`（源 + wbtest + README）、slug 日志

- [x] Fix: OA-2——`EShardFanoutNotSupport` 增补；`resolve_shard` physical 全集入参（空集 fail-closed、非空真展开）；`fanout_plan` 直调面零回归。
- [x] Fix: OA-2——wbtest 退化测试改钉 fail-closed + 新增空集抛错/N 表展开测试（上游实名锚）。
- [x] Fix: OA-2——shard README「空 physical 回退」表述勘误 + ISS-0059 指针。
- [x] Fix: OA-3——routing.mbt per-replica 冷却表 + 阈值 + 时钟 seam + 时间半开 + 冷却跳过不落写库 + 全冷却抛错投影（裁定 10）；头注 INV-RW1/2/3 上游逐谓词重写。
- [x] Fix: OA-3——txn_wbtest INV-RW2 重钉 + 五谓词测试族；txn README 保真表同步。
- [x] Proof: `git diff` 恰如 Targets；新测试族全绿 RAW；上游锚逐行引用贴 Execution 附注。

Exit Criteria:

- [x] OA-2：空全集 = 显式错误（同输入同结果上游），静默执行零残留；既有 shard 测试族零回归。
- [x] OA-3：五上游谓词逐项有测试背书；「回落写库」表述与测试零残留；既有 txn 测试族零回归（漂移钉死测试已重钉）。

## Phase 2 — OA-1 权威面裁定 + 编译缝最小交付 + ISS-0059

Targets: `docs/roadmaps/nop-orm-compat-roadmap.md`（裁定/勘误锚行；checkbox 零触碰）、`docs/issues/ISS-0059-eql-compile-injection-residual-faces.md`（新增）、`modules/nop-dao/src/logical_delete/logical_delete.mbt` + wbtest、`modules/nop-dao/README.mbt.md`、tenant/logical_delete 头注、owner doc、slug 日志

- [x] Decision: OA-1 裁定行落 roadmap（本体层归属 + 「归 WI6/WI7」勘误 + 双轨处置 + ISS-0059 指针）。
- [x] Fix: `compile_sql` 租户 eq 注入（disable 位透传如实投影；常量插值形诚实披露）。
- [x] Add: 租户注入/跳过/非租户模型零注入测试族（上游 GenSqlHelper L485–503 + EqlTransformVisitor L454–470 实名锚）。
- [x] Fix: ISS-0059 新增（三面分节 + 逐面重开条件）；nop-dao README Non-Goal 行 + 头注「归 WI6/WI7」全量勘误。
- [x] Proof: `docs/issues/` 仅 +1；`git diff` 恰如 Targets；checkbox 零 diff。

Exit Criteria:

- [x] 裁定落 roadmap 权威面（watchfulness ① 兑现）。
- [x] `compile_sql` 租户半件注入可观察 + disable 位测试在案；ISS-0059 形制合规。

## Phase 3 — OA-4/OA-5/OA-6/OA-7 勘误与顺手面

Targets: `docs/issues/ISS-0058`（仅 (a)3 + 重开条件）、`docs/roadmaps/nop-orm-compat-roadmap.md`（WI6 行改注 + DAR erratum 行收窄）、`modules/nop-eql/README.mbt.md`（L40）、`modules/nop-dao/src/cache/cache_wbtest.mbt`、`modules/nop-dao/src/session/orm_session.mbt`、`docs/plans/nop-orm-compat/2026-12-31-15300-wi11-open-audit-findings-fix-plan.md`（仅 Independence 一行）、slug 日志

- [x] Fix: OA-4——ISS-0058 (a)3 收窄为方言死标志单件；roadmap 同源表述收窄。
- [x] Fix: OA-5——nop-eql README L40 延期行刷新（指向 ISS-0058 唯一登记面）。
- [x] Fix: OA-6——cache_wbtest 边界测试独立期望断言（落选路径记披露注记）。
- [x] Fix: OA-7——`delete_direct` 死分支删除（零回归实证）；WI11 计划 Independence 行规范化。
- [x] Proof: 能力位交付锚 grep RAW；ISS-0058 改动面恰 (a)3；README L40 对账表 RAW。

Exit Criteria:

- [x] 登记面与交付面零矛盾；README 延期行与 ISS-0058 裁定一致。
- [x] 边界测试不再纯自证；session 测试族零回归；WI11 计划其余字节零改动。

## Phase 4 — 门禁复跑 + 收口

Targets: 本计划（Verification/Closure 回执）、slug 日志

- [x] Proof: 十一键门禁全跑（RAW 原样粘贴；moon-test 四行 additive 新基线逐位记录 + `check-test-counts <新基线>` exit 0 + 对旧基线增量对账表；moon-info mbti 零 diff；age-docs 三检、plan-check、check-plan-receipt-format、check-log-order 全 exit 0）。
- [x] Proof: payload 卫生收敛（proof line 落 Verification 节内；恰一尾换行；`-uall` 展开后 commit CLI `-- $FILES`；log prose 零字面 hash）。
- [x] Proof: bug note / lesson 评估结论（含负面）入收口日志条目。
- [x] Follow-up: coordinator 派发冷启动独立复审——executor 不勾 roadmap、不翻 plan status；复审 accepted 后 coordinator 勾选 roadmap WI13 checkbox（终快照时序按裁定 3 教训处理）；复审 findings 回本修复循环直至 pass。

Exit Criteria:

- [x] 十一键全绿且新基线 additive 对账闭合。
- [x] payload 不动点达成；plan-check + check-plan-receipt-format + check-log-order exit 0。
- [x] 收口日志条目落位；复审 dispatch 留 coordinator。

## Execution

- Executor: morm13-executor
  （2026-12-31 冷启动独立执行，round 1；全部改动落 worktree `../worktrees/nop-moonbit-nop-orm-compat` branch `nop-orm-compat`；上游 pin checkout 实 HEAD 为 c8bee6e4（非计划文首 5b0e96ca），全部行锚按实 HEAD 引用；强制级联披露：`compile_sql` 签名扩形迫使 slice 两调用点最小更新（`src/slice/bridge.mbt` + `slice_wbtest.mbt`，租户关零行为差异，超出原 Targets 列表——诚实披露，git diff 可核）；`logical_delete/moon.pkg` 增 tenant import 为编译缝交付前置。）

## Independence Record

- Plan author: morm13-planner · Plan review: <待派> · Executor: morm13-executor · 复审/收口审计: <待派>（互异、冷启动；排除本 roadmap WI1–WI12 全部 actor + 跨 roadmap 在案 actor + 本计划自有 actor）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-16000-wi13-open-audit-findings-fix-plan-1-8f1e4b2a to morm13-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-16000-wi13-open-audit-findings-fix-plan-1-8f1e4b2a
  （冷启动独立复审通过：七 findings 路由逐条吻合冻结审计报告；全部 KEY 探针独立实读复证——上游注入两层分布（EQL 编译层 + GenSqlHelper driver 层）实锤，混合路线裁定 8 成立（nop-eql moon.pkg 零模型依赖实证）；OA-2/OA-3 现态全实锤（上游两错误码字面 verbatim 命中、ReplicaChannel 谓词实读吻合）；ISS-0058 (a)3 与 Capability 已交付矛盾、README L40 stale carriers、delete_direct 死分支实证；格式面 11 键过 regex、占位零伪 id、ISS-0059 空位。非阻塞观察三条已折入裁定：(a) 基准 HEAD 统一 f591e71（cosmetic）；(b) 上游 pin checkout 实 HEAD c8bee6e4，executor 行锚引用前先确认 checkout HEAD；(c) Closure dispatch 行收口时无尾注落——尾注形会使 ledger 判 malformed，且 dispatch 行落位后 Executor 不得为 <待派>；裁定 10 附注：route() 现无生产调用方（仅 wbtest 消费），「调用方同批更新」空集可满足。）

## Verification

RAW（executor morm13-executor，2026-12-31，worktree branch `nop-orm-compat` 实跑，全部 exit 0）：`moon check --deny-warn`；`moon check --deny-warn --target all`；`moon fmt --check`；`moon test --target all`（wasm 2665 全过 / wasm-gc 2608 = 2604 + 4 unsupported / js 2610 全过 / native 2670 = 2668 + 2 unsupported）；`moon test --target all`（modules/nop-dao 成员级，同上四行）；`moon info` + `git diff --exit-code -- '*.mbti'` tracked mbti 零 diff；`node tools/check-test-counts.mjs 2665,2608,2610,2670`；age-docs 三检（references / timeliness / garbled --blocking）；`plan-status --check`；`check-plan-receipt-format docs/plans/nop-orm-compat`；`check-log-order`。
additive 新基线对账（对旧基线 `2658,2601,2603,2663`）：wasm 2658→2665（+7）/ wasm-gc 2601→2608（+7）/ js 2603→2610（+7）/ native 2663→2670（+7）。增量 +7/后端 = shard +1（删「FANOUT 空集回退」旧钉 1、增空全集 fail-closed + 非空 N 表展开 2）+ txn +2（INV-RW2 五谓词族拆入 + per-replica 键控 + 空池显式失败）+ logical_delete +4（compile_sql 租户注入可观察/disable 位透传/非租户零注入/上下文无租户 fail-closed）；cache 边界测试独立断言为原测试内增量（零净块数变化）。unsupported 4/2 为 target 依赖既有位，非本计划引入。

- pass moon-check morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass moon-check-all morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass moon-fmt morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass moon-test-all morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass moon-test-member morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass moon-info morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass check-test-counts morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass age-docs morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass plan-check morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass check-plan-receipt-format morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d
- pass check-log-order morm13-exec-1 exit=0 payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d

- payload d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d base=1bb292bd4048855b530477dbbd003689bce82264 paths=["docs/issues/ISS-0058-eql-syntax-residual-gap.md","docs/issues/ISS-0059-eql-compile-injection-residual-faces.md","docs/logs/2026/12-31-nop-orm-compat.md","docs/moonbit-guide/05-nop-platform/persistence-and-orm.md","docs/plans/nop-orm-compat/2026-12-31-15300-wi11-open-audit-findings-fix-plan.md","docs/plans/nop-orm-compat/2026-12-31-16000-wi13-open-audit-findings-fix-plan.md","docs/roadmaps/nop-orm-compat-roadmap.md","modules/nop-dao/README.mbt.md","modules/nop-dao/src/cache/cache_wbtest.mbt","modules/nop-dao/src/logical_delete/logical_delete_wbtest.mbt","modules/nop-dao/src/logical_delete/logical_delete.mbt","modules/nop-dao/src/logical_delete/moon.pkg","modules/nop-dao/src/logical_delete/README.mbt.md","modules/nop-dao/src/session/orm_session.mbt","modules/nop-dao/src/shard/README.mbt.md","modules/nop-dao/src/shard/shard_wbtest.mbt","modules/nop-dao/src/shard/shard.mbt","modules/nop-dao/src/slice/bridge.mbt","modules/nop-dao/src/slice/slice_wbtest.mbt","modules/nop-dao/src/tenant/README.mbt.md","modules/nop-dao/src/tenant/tenant.mbt","modules/nop-dao/src/txn/README.mbt.md","modules/nop-dao/src/txn/routing.mbt","modules/nop-dao/src/txn/txn_wbtest.mbt","modules/nop-dao/src/txn/txn.mbt","modules/nop-eql/README.mbt.md"]

（proof line 落本节内；plan-status executor 位由 Execution 节 bare 行承载。）

## Closure Findings
- 零 findings（复审 pass，九项门独立复验；含事故复原）。**事故记入**：复审者门禁复跑中误执行 `git checkout -- .` 回滚 25 个已跟踪脏文件（未跟踪 ISS-0059 幸存；无已提交副本）；复原自会话逐字捕获 diffs，经 canonical commit-plan payload 不动点双跑字节级证明复原态 = 事故前已审态（全部审计结果保持有效）；lesson-18 类事件，WI14 复盘评估是否晋升 lesson。非阻塞观察 1 条已折入：README 测试入口行「8 块/合计 135」为毛增/净计口径混用（净计 +7 精确），建议 WI14 sweep。

（占位：复审 findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-16000-wi13-open-audit-findings-fix-plan-1-e59a2d84 to morm13-fix-auditor
- accepted #audit-20261231-2026-12-31-16000-wi13-open-audit-findings-fix-plan-1-e59a2d84: 复审 FIX AUDIT VERDICT pass 零 findings（开放式审核 findings 修复计划全项独立复验：零触碰 26 路径恰等（slice 级联裁定最小且行为中性——tenant_disable=true 路径 catch 不可达 + slice_wbtest 断言字节同）；faces 读码核验（OA-2 EShardFanoutNotSupport 字面投影 + 空集 fail-closed + fanout 直调面零回归；OA-3 五谓词重写——per-replica 冷却表/阈值/时钟 seam/时间半开/冷却恒不落写库/全冷却抛错、pick 签名破坏无生产调用方 grep 实证；OA-1 compile_sql 租户注入 TENANT_PARAM 槽 + disable 透传 + 缺失上下文 fail-closed + 注入序 + 常量插值披露 + roadmap 裁定行 checkbox 零触碰；ISS-0059 三面零 ISS-0054；OA-4..OA-7 全落）；上游锚 c8bee6e4 抽验三件（OrmErrors L358/DaoErrors L73/ReplicaChannel 谓词组）；测试审计者自跑新基线 2665/2608=2604+4/2610/2670=2668+2 + case spot-verify 五件；事故复原经 payload 不动点双跑字节级证明；门禁 RAW 全绿；payload 终态见 proof 行；语法诚实全过）payload=d72d8d21717948a6d300e80e5ed1cf266634d2cf3225ace7709a6d7f9a4e061d ownership=whole-files

## Deferred But Adjudicated

### 一般 EQL AST 默认过滤注入 / ShardMarkerInjector 表标记改写 / fanout 归并执行引擎资格面（SELECT-only、ROW_LIMIT）

- 分类：`registered gap`（唯一登记面 = ISS-0059 + roadmap OA-1 裁定锚行）。
- Successor Required: `conditional`（重开条件见 ISS-0059 逐面条目）。

### `tenant_filter`/`compile_sql` 常量插值形（INV-S6 并存口径）

- 分类：`watch-only residual`（常量插值无注入面；扩展注入面须走参数通道——ISS-0059 重开条件已载）。
- 需要后续计划：`no`（登记闭环）。
