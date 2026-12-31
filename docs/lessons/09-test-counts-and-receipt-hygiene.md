# Lesson 09: 测试计数与回执卫生——取原始行、写后必验

## 模式
nop-kernel-runtime 阶段交付中，测试计数手工转写、文本替换静默 no-op 后虚称已修、哈希 token 混入前缀文本、行尾空格卡 pre-commit——同一失败族复发 4+ 次（ISS-0044 追记族）。

## 规则
1. **计数取原始行**：`moon test --target <t> 2>&1 | tail -1` 原样粘贴，禁止人工合成四元组；成员级口径须标注「workspace 全量」或包级 `-p` 求和。
   - **计数口径三精度**（WI29 F-7③）：①member 计数——workspace 成员条目数（`moon.work` 的 `members` 列表条数，含 `"."` 根条目）与「module 数（不含 `.`）」是两个口径，写数字必须标口径（先例：L91「26 members」实为 27 个 member 条目 = 26 module + `.`）；②测试计数——workspace 级全量与包级 `-p` 求和不可混写；③复跑对账一律走 `tools/check-test-counts.mjs`（基线作为默认参数钉在脚本内），不再手抄。
   - **计数口径第四精度——毛增 vs 净计**（WI14 增补，WI13 收口观察）：增量叙述中「本次新增 N 块」必须声明是毛增（触碰的 test 块总数，含改写/替换的旧块）还是净计（包级合计的真实位移）。混用即失真：WI13 增量叙述「shard 2 + txn 2 + logical_delete 4 = 8 块」是毛增口径，但 shard 实为删旧钉 1 + 增 2（净 +1），净位移是 +7（128→135）——先例：`modules/nop-dao/README.mbt.md` 测试入口增量行「8 块」与「合计 135」同句混用两口径（WI13 计划 `## Closure Findings` 非阻塞观察在案，WI14 D-1 已双标注规范化）。写增量行时要么只写净计，要么双标注（毛增 N / 净计 M），禁止单口径数字与合计位移并置。
   - **简报面计数不信，以仓内权威面现值逐项重推**（WI12 增补；三振：WI8 F-3/F-1、WI9 裁定 2、WI11 OA-3/OA-6）：委派简报/审核转述携带的计数（GAP 条数、族计数、命中处数）只是线索不是事实——落笔前一律对仓内权威面（inventory/guard 脚本/grep 现值）重推。三振实证：WI8 深审 F-3 简报「GAP 19」实为 20 + F-1 roadmap 叙述面 11008 残留（简报未引发现态）；WI9 裁定 2 简报/深审「三处」实为四处（L35 WI8 行漏计）；WI11 OA-3/OA-6 roadmap L53 与 slicing owner doc 六族 pre-re-pin 旧值整批残留。写错处数的勘误本身也要重数（WI9 F-1「三处→四处」即勘误勘误）。
2. **写后必验**：任何对计划/文档的脚本化订正，替换后必须 grep 验证目标串已变、plan-status --check 必跑。
   - **折叠/声明以 grep + git status 逐条实证**（WI14 增补，WI13 round-2 两振）：「script exit 0」≠「edit landed」——评审声明的每条 claimed fold（折叠/落盘项）必须对 fold 本体逐条 grep 实证内容在盘，工作区态必须 `git status` 实证（staged 未提交 ≠ 已提交；delta 编辑后 HEAD 未动即未落定）。反例：WI13 评审 round-2 记「B 实际未折叠——Phase 2 原四 bullet 无勘误指令，Draft Review Record 记载与文件不符（评审抓出）；delta 编辑 staged 未提交（HEAD 仍 b1379d9）」（WI13 计划 `## Draft Review Record` :122）；round-3 复核 A/B 折叠实证通过（:125）为正例形。
   - **grep exit-criterion 以判据意图裁定**（WI12 增补，WI9 先例）：修面判据形如「grep 旧值仅剩锚行 N 处」时，冻结记录面（Deep Audit Record 冻结回执引述行、audits/ 报告）的历史引述命中不算活残留——如实逐处登记「活叙述面已清零 + 冻结引述行不回改」即判据意图达成，不为凑零回改冻结面（WI9 计划 L79 冻结回执行 executor 注记 + 复审裁定 intent-satisfied，WI9 计划 `## Closure` 复审行在案）。
3. **token 纯度**：写入计划的 payload/base 须为纯 `[0-9a-f]{64}`；来源变量文件不得夹带标签文本。
4. **门禁前置**：交付前本地预跑 `moon fmt`（行尾空格）与 pre-commit 同族检查，避免交付被卡。

## 晋级路径
AGENTS 规则 9：本 lesson 为第一环；check 脚本（tools/check-test-counts.mjs 实跑四 target 对账）待复发面收敛后立项（ISS-0044 载体）。
