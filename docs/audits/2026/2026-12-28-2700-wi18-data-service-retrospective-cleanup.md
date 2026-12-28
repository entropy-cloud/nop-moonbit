# WI18 复盘：MoonBit 设计模式 / 语言陷阱提炼 + 行为保持代码清理

> Actor: wi18ds-retrospector（冷启动独立，非本 roadmap 任一 wi*ds 执行/复审/审计 actor、非 lead）
> Date: 2026-12-28 · HEAD（本次工作时点，未 commit）
> 输入去重基线: `docs/age-guides/lesson-writing.md` + `docs/lessons/01–10` + WI14/WI16 报告 WI18 预扫候选 + roadmap WI6/WI8/WI16 记录行

## Verdict

**delivered**——候选 9 项：promoted 6（3 新 lesson + 1 lesson 扩节 + 3 guide 主题节 + 1 guard 脚本）、skipped/dedup 3（逐项理由在案）、cleanup 1 项落地（wbtest fixture 命名，行为保持）、维持 1 项（probe_fixed 复评）。全量门禁实跑逐位合基线，无 skipped-by-gate 项。

## 一、Promoted（候选 → 去重 → 落点）

| # | 候选（来源） | 去重结论 | 落点 |
| --- | --- | --- | --- |
| 1 | deps 措辞三振「声明未消费 vs 预留边未声明」（WI5 F-3 → WI13 F-1/F-2，WI16 复证晋级条件成立） | 无既有 lesson 覆盖（09 是计数面） | `docs/lessons/11-deps-cell-wording-follows-probed-declaration.md`（compact register，README 已登记） |
| 2 | 同步 trait vs async 宿主 I/O 桥函数承载（WI12 偏差①，WI14 候选②） | 语言/工程事实非误判故事 → guide 路由（lesson-writing 判据 1 不满足：无 wrong judgment） | `docs/moonbit-guide/03-engineering/async-and-concurrency.md` §9（新增 `[V]` 节） |
| 3 | typed-raise 跨包非协变 + 只读 suberror（WI9/WI10/WI11 三例复发，WI14 建议并入「跨包 typed-raise 与异步边界」） | 同上 guide 路由；与 09 实践 §5（只读 suberror API 面）互链不重复——02 讲语言机制、09 讲发布面 | `docs/moonbit-guide/02-language/errors-and-effects.md` §8（新增，决策清单→§9、证据→§10 顺延，无外部 §8/§9 引用受影响，已 grep 复核） |
| 4 | 方案 b 首例跨模块抽取裁决（WI1，WI8 候选） | 归档型工程先例 → 09 实践文件（该文件已承载原型→module 提升裁决） | `docs/moonbit-guide/09-nop-porting-practices.md` §10（新增） |
| 5 | 上游面误记（WI4）+ isUselessDiff 证据简化（WI4）+ WI2 基线误跑对账（WI8 候选三合一） | 三例同族「二手转述当证据」合并为一条 lesson；与 lesson 01（编译器实证）同族，显式互链并声明扩展面（上游代码库+基线计数），不重复 01/09 | `docs/lessons/12-evidence-must-be-probed-primary-source.md`（README 已登记） |
| 6 | 日志日期组失序三振（WI28 F-2 家族 → WI7 F-5 → WI16 F-4） | 按 AGENTS 规则 9 三振条款**直接晋级 guard**（不再第四篇 lesson），同时留 compact lesson 记录规则与 guard 指针 | `docs/lessons/13-log-date-groups-monotonic-with-guard.md` + `tools/check-log-order.mjs`（实跑 exit 0，全仓日志当前合规） |
| 7 | payload 交付后重放衰减（WI16 F-3，ISS-0050 已登记） | 与 lesson 10 同文件演进：lesson 10 覆盖交付前 converge-then-commit，本条补交付后衰减节，工具修复留 ISS-0050 不重复 | `docs/lessons/10-receipt-fixed-point-renewal-flow.md` 追加「交付后重放衰减」节 |

## 二、Skipped / Dedup（理由在案）

1. **wbtest fixture 跨包去重（`chk`×4、`g`×2、`default_query`×2）——skip，结构性理由**。重复分布在**不同包**（orm-model model/ddl、dbtool meta/sync、nop-query model/exec）；MoonBit wbtest 是包级隔离测试面，helper 不跨包可见，去重只有两条路：新建 test-helper 包（结构污染 + 破坏「生产零 helper 包」口径）或将 fixture 提升为 pub 主代码面（污染 pub face）。两者均以结构换 4 行重复，判不值得；按「无法行为保持且不加结构即 skip 并登记」规则执行。跨包措辞级统一（exec 侧 `@mdl.` 限定变体）已通过命名清理部分达成（见三）。
2. **probe_fixed priv stub 复评——维持现位（`modules/nop-dbtool/src/meta/probe.mbt` pub 面）**。复评确认：priv 化会复现 WI4 偏差①的工具链死代码 deny-warn（priv trait/helper 仅 wbtest 消费不计入存活分析），pub 面正是登记在案的工具链 workaround；消费面仅 meta_wbtest + mbti（`probe_fixed` 一行），语义=固定目录探测入口（INV-B1/B2，未来 JDBC 宿主适配点）。维持，不再列为 debt。
3. **dead code / TODO 扫描——零命中，无清理项**。`TODO|FIXME|XXX|unimplemented` 全 7 module + examples/nop-service src 仅命中一处 doc comment 内 `ERR_XXX` 字样（nop-core error.mbt，非 TODO）；生产 `fn` 跨包同签名重复零命中（WI5/WI7/WI14 三轮口径复证维持）。

## 三、Cleanup applied（行为保持）

- `modules/nop-query/src/model/model_wbtest.mbt`、`modules/nop-query/src/exec/exec_wbtest.mbt`：wbtest fixture 命名去晦涩——`fn g(` → `fn grp(`、`fn f(` → `fn fld(`（exec 侧与 model 侧命名对齐；exec 本有 `owned` 保持）。纯 rename + moon fmt 重排，无 test 块增删。
  - diff stat：exec_wbtest.mbt 76 行变动（rename + fmt 换行）、model_wbtest.mbt 17 行变动（+54/−39 合计）。
- 计数逐位保持：**root 1326 / 1287=1283+4 / 1289 / 1331=1329+2**、example **150/135/135/150**，与基线 bitwise 一致（rename 前基线先跑一次、rename 后复跑一次，双逐位）。

## 四、Gates（RAW tails，NOP_PG_LIVE_TESTS unset，实跑）

```
root moon test --target all:
Total tests: 1326, passed: 1326, failed: 0. [wasm]
Total tests: 1287, passed: 1283, failed: 0, unsupported: 4. [wasm-gc]
Total tests: 1289, passed: 1289, failed: 0. [js]
Total tests: 1331, passed: 1329, failed: 0, unsupported: 2. [native]
node tools/check-test-counts.mjs 1326,1287,1289,1331 → exit 0
root moon check --deny-warn → exit 0（no work to do）
root moon check --deny-warn --target all → exit 0
root moon fmt --check → exit 0（首轮 rename 后红——BSD sed \b no-op 无关、长行需 fmt 重排；moon fmt 后复跑绿）
examples/nop-service: check --deny-warn / --deny-warn --target all / fmt --check → exit 0 ×3
examples/nop-service moon test --target all: 150/135/135/150 uniform 绿
node tools/check-log-order.mjs → exit 0（新 guard，全仓日志合规）
age-docs 检查: check-doc-references / check-doc-timeliness / check-docs-garbled / age-drift → exit 0 ×4
node tools/check-plan-receipt-format.mjs docs/plans/nop-data-service → exit 0（8 plans, 0 malformed）
```

## 五、边界与未做项

- 未 commit（交付归 coordinator）；未触碰冻结面（审计报告/plans/roadmap/frontmatter 零改动）。
- `docs/architecture/moonbit-dev-guide.md` 未改：typed-raise/suberror/async 桥事实已由 guide 主题文件承载，速查文件按其自身流程另行收敛，本次不扩面。
- WI16 F-2（multi-roadmap owner-doc intro 图例坏替换）已由 WI17 修复，本次仅以「替换后 grep-verify」既有规则在 lesson 09/12 语境下再强化，不另立文。
