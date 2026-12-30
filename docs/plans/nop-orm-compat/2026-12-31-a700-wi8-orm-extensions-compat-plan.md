---
status: active
mission: nop-orm-compat
work-item: WI8
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-31-a700-wi8-orm-extensions-compat-plan ORM 扩展模型与端到端竖切片兼容

> 来源: `docs/roadmaps/nop-orm-compat-roadmap.md` WI8（全行实读：ORM 扩展模型与端到端竖切片兼容（`DynamicOrmEntity`、计算/component/view/domain 支持边界、自定义实体/DAO/方言扩展点；ORM 运行时读/写/事务/租户→真实或桥接 DB 的端到端可观察结果））；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`。
> 相关: deps WI3 ✓（CRUD/查询/拦截器链）+ WI4 ✓（事务/读写路由）+ WI5 ✓（多租户/逻辑删除/分片）+ parity WI1 ✓。对账已交付 `modules/nop-dao`（driver/session/txn/tenant/logical_delete/shard 六包，WI2–WI5 面）与 `modules/nop-orm-model`（WI1 模型面——Entity 17 xmeta-only 字段降级 + **View/Component/Compute/Domain 族当时显式排除**，本 WI 交付其支持边界）；锚上游 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 实名文件（`nop-persistence/nop-orm`）。
> Coordinator rulings（2026-12-31，lead）：(1) bare `WI8`（roadmap 工作项名裸形）；plan-id `a700`（orm 现最高 a000，+700 步进；目录实扫无冲突）。(2) **主载体模块 = 扩展现有 `modules/nop-dao`**（WI7 扩展现有 module 先例；不立项新 module——OQ1 裁定）。(3) **桥接 DB = 注入 Driver + 确定性内存桥**（MockDriver 先例形；`nop-duckdb` tabular 桥为可选形态非强制——OQ2 裁定）。(4) 竖切片报告落位 = `modules/nop-dao/README.mbt.md` 竖切片节 + 本计划附 case 表双承载（OQ3 裁定；one fact one surface：case 表权威在 README 节，计划存摘要）。(5) 无 live DB 键（NOP_PG_LIVE_TESTS 不设——OQ4 裁定；live 面归 db-schema WI5 矩阵）。(6) worktree `../worktrees/nop-moonbit-nop-orm-compat`（branch `nop-orm-compat`，coordinator 重建确认——OQ5 裁定）；日志 `docs/logs/2026/12-31-nop-orm-compat.md`（slug 后缀形）。(7) receipt 语法全集 + 累积教训内嵌：canonical 节名；dispatch 行精确文法 `- dispatch review #id to actor`；conclusion canonical 行 `- <date>：iteration N，共识 <verdict> #<full-id>`；占位行禁伪 id（纯 prose 占位）；proof line 落 `## Verification` 节内（compact JSON sorted paths 含计划文件恰一次）；pass 行严格语法 `- pass <key> <runId> exit=0 payload=<hash>`；文件恰一尾换行；payload converge-then-commit 不动点双跑 + 64 字符逐 token 核验 + 旧 hash 清单扫描；commit CLI `-- $FILES` 形（FILES 含计划文件恰一次去重）；Closure accepted 行禁 `findings=` 字面 token；**log prose 零字面 hash**（lesson 10 规则 6，WI11 F-1 教训）。(8) check-inventory 承继裁定**不适用**（本 roadmap 无 inventory registry 键——框架节声明消费 nop-model-compat 全量清单）；若执行中发现新登记需求走 `docs/issues/`。(9) WI9 缓存边界不吞：二级缓存/失效/事件投影/批量一致性归 WI9；竖切片触 session 一级缓存即止，缓存可观察位以「WI9 carrier」声明占位不实现。(10) ISS-0054 冻结面零触碰；Nop 侧只读（pin checkout 探针；live 探针产物落 `_tmp/`）。(11) 上游 pin 祖先关系执行前复跑 `git merge-base --is-ancestor` 确认无漂移。(12) 审计者排除 = 本 roadmap WI1–WI7 全部 actor（norm1–norm5 + ndb* 及 WI7 Independence Record 在案集）+ 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(13) roadmap WI8 勾选 = coordinator 交付时专属。

## Current Baseline

- moon.work 64 成员；runner adapter ✓。
- 上游 pin：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` HEAD=`b735923c…`，pin `5b0e96ca…`（祖先关系 WI7 已验证；执行前复跑确认）。
- 已交付（WI1–WI7）：`modules/nop-orm-model`（WI1；View/Component/Compute/Domain 族显式排除→本 WI 交付）；`modules/nop-dao` 六包（driver/session 7 状态机+identity map+flush 写序/txn TxTemplate+REQUIRES_NEW+afterCommit+读写路由/tenant fill+protect+filter+隔离缓存/logical_delete/shard 缺键 fail-fast+fanout）；`modules/nop-eql`（WI6 全语法语义面+方言能力位）；`modules/nop-query`（WI7 QueryBean/sql-lib/count/exists 41 测试块）。
- 增量残留（本 WI 交付；上游锚 `nop-persistence/nop-orm/src/main/java/io/nop/orm/`）：`support/DynamicOrmEntity.java` 动态实体面（map 承载属性存取、动态 prop get/set、经同一 session 面接线）；计算 prop（compute 位只读投影不落 flush 写集）/component 嵌入组件（嵌套列映射进主表 SQL、session 级联）/view 字段（只读不进 INSERT/UPDATE）/domain 自定义数据域类型四类边界；自定义实体/DAO（`dao/` IEntityDao 扩展注册/替换点）/方言（消费 WI6 `SqlDialect`/`Capability` 注册面）三扩展点；端到端竖切片（读/写/事务/租户 → 桥接 DB 可观察结果 case 表）。
- 门禁基线：WI7 后全树现值（executor 实测记录；本计划 additive 漂移按实数对账）。
- WI9 边界（裁定 9）与 ISS-0054 冻结（裁定 10）如裁定所述。

## Goals

- `DynamicOrmEntity` 动态实体面 + 计算/component/view/domain 四类支持边界（逐类进/不进边界表 + 测试族，锚上游实名文件）。
- 自定义实体/DAO/方言三扩展点注册/替换面（方言扩展 wire 消费 WI6 能力位，零重建 SQL 生成）+ 测试族。
- 端到端竖切片示例 + 报告：读/写/事务/租户 → 桥接 DB 逐字可观察断言（case 表：操作序→SQL 派发序/结果集/错误投影）。
- 证据：契约测试族逐族对应残留行；README/INV/mbti/owner doc 状态同步；module-map 行同步。
- 发布要件：四后端全绿不回退 + 新增全绿（RAW）；全树门禁不回退；Nop 侧零触碰；suite 只读零触碰。

## Non-Goals

- WI9 缓存与失效语义（carrier=WI9）；真实 DB 物理连接/JDBC（宿主 + db-schema WI5 live 矩阵）；多数据源物理路由。
- ISS-0054 三项（channel-gap 冻结）；CrudBizModel biz 方法面（service-runtime 已交付）；GraphQL/REST 传输（api）。
- 既有已交付语义重做；nop-compat 套件语料扩容（parity 承载）。

## Task Route

- Type: `implementation`（ORM 扩展面契约扩展 + 竖切片证据）
- Owner Docs: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`（MoonBit 交付对照节同步或显式记录无需更新）
- Skill Selection Basis: `nop-git` + WI7 先例。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`/Volumes/data2/app/worktrees/nop-moonbit-nop-orm-compat`（branch `nop-orm-compat`）；主 checkout 不触碰；日志 `docs/logs/2026/12-31-nop-orm-compat.md`。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dao && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `cd modules/nop-dao && export PATH="$HOME/.moon/bin:$PATH" && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-31-a700-wi8-orm-extensions-compat-plan.md` |

上游 pin 只读 checkout `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ pin `5b0e96ca…`（探针产物落 `_tmp/`）；`NOP_PG_LIVE_TESTS` 不设；无端口/密钥前置。

## Phase 1 — 扩展面契约 + 竖切片证据 + 全树验证

Targets: `modules/nop-dao/**`（additive 扩展面）、`modules/nop-orm-model`（如四类边界需模型位接线）、owner doc、`modules/nop-dao/README.mbt.md`、module-map、本计划

- [ ] Add: `DynamicOrmEntity` 动态实体面（锚 `support/DynamicOrmEntity.java`）+ 四类支持边界（逐类边界表；锚 `EntityColumnModel` compute/component 位、`IOrmComponent`、view/domain 模型位）+ 测试族。
- [ ] Add: 自定义实体/DAO/方言三扩展点注册/替换面（锚 `dao/` IEntityDao 族 + WI6 `SqlDialect`/`Capability` wire 消费声明）+ 测试族。
- [ ] Add: 端到端竖切片：读/写/事务/租户 → 桥接 DB（注入 Driver 确定性桥）逐字可观察断言（case 表）；WI9 缓存位 carrier 声明占位。
- [ ] Add: README/INV/mbti/owner doc/module-map 更新（偏差声明沿用 nop-dao 保真/降级表形）。
- [ ] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check`/`age-docs`/`plan-check` exit 0；Nop 侧零触碰（git 实证）；pin 祖先关系复跑通过。

Exit Criteria:

- [ ] 增量三族契约就位（逐族上游实名锚）、四类边界表钉定、竖切片 case 表落位、全树四后端绿。
- [ ] owner doc 对照节同步（WI1 排除族改「支持边界已交付」口径）或显式记录无需更新。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-31-nop-orm-compat.md`、本计划

- [ ] Follow-up: coordinator 派发独立复审（对照上游语义逐项 + 门禁复跑 + WI9 不吞边界核查 + ISS-0054 冻结面核查）→ 复审回执；复审 findings 回本计划修复循环直至 pass。
- [ ] Proof: 复审 accepted；payload 不动点双跑复现；`plan-check` exit 0。

Exit Criteria:

- [ ] 复审通过；全树门禁不回退；`plan-check` exit 0。

## Execution

- Executor: <待派>

## Independence Record

- Plan author: morm8-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（互异、冷启动；排除 norm1–norm5 + ndb1–ndb4 + WI7 Independence Record 在案集 + 跨 roadmap 在案 actor + 本计划自有 actor）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-a700-wi8-orm-extensions-compat-plan-1-b3e79c15 to morm8-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-a700-wi8-orm-extensions-compat-plan-1-b3e79c15
  （独立冷启动复审逐项重推全 pass：frontmatter 8 键与 WI7 键集对齐（moon-test-member/moon-info 目标随载体换 nop-dao）；canonical 节全集在位、占位纯 prose 无伪 id；裁定 (7) 累积教训全嵌入。roadmap WI8 行保真逐项覆盖 + WI9 缓存边界不吞（Non-Goals carrier=WI9 + Deferred 本体条目）。证据实测全命中：nop-dao 六包实存、nop-orm-model 排除记录 README L70–72（View 范围外/Component-ComputeProp 降级/Domain 降级）+ L67 xmeta-only 17 字段降级、上游 pin DynamicOrmEntity.java 实存、WI6 SqlDialect/Capability 实存、plan-id a700 无冲突、worktree 实存、ISS-0054 在案。裁定 (1)–(13) 一致（check-inventory 不适用成立——roadmap inventory 零命中自洽；勾选 coordinator-only 无越权）。反敷衍与范围诚实全过（逐族测试族/边界表/case 表逐字断言/owner doc 同步义务/pin 祖先复跑/Nop 零触碰 git 实证/单一 work item 不拆分）。pass。）

## Verification

（执行后落全键 RAW pass 行 + payload 行；proof line 落本节内，compact JSON sorted paths 含计划文件恰一次。）

## Closure Findings

（复审 findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

（audit dispatch + accepted 回执落此；accepted 行禁字面 `findings=` 记号；行尾携 `payload=<收敛哈希> ownership=whole-files`。）

## Deferred But Adjudicated

### WI9 缓存与失效语义

- 分类：carrier 边界（deps WI3+WI5 ✓，row order 下一个实现 WI）。
- 需要后续计划：`yes`（WI9 本体）。

### view/domain 上游模型位探针不足时

- 分类：`watch-only residual`（可先钉「显式不支持 + fail-loud 错误投影」边界并声明，不构成兼容缺口静默）。
- 需要后续计划：`yes`（carrier：WI10 深度审核或 owner doc 维护触面）。

### 真实 DB/JDBC live 面

- 分类：`watch-only residual`（宿主边界；db-schema WI5 real 矩阵承载）。
- 需要后续计划：`no`（既有 carrier）。
