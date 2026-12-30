# Lesson 09: 测试计数与回执卫生——取原始行、写后必验

## 模式
nop-kernel-runtime 阶段交付中，测试计数手工转写、文本替换静默 no-op 后虚称已修、哈希 token 混入前缀文本、行尾空格卡 pre-commit——同一失败族复发 4+ 次（ISS-0044 追记族）。

## 规则
1. **计数取原始行**：`moon test --target <t> 2>&1 | tail -1` 原样粘贴，禁止人工合成四元组；成员级口径须标注「workspace 全量」或包级 `-p` 求和。
   - **计数口径三精度**（WI29 F-7③）：①member 计数——workspace 成员条目数（`moon.work` 的 `members` 列表条数，含 `"."` 根条目）与「module 数（不含 `.`）」是两个口径，写数字必须标口径（先例：L91「26 members」实为 27 个 member 条目 = 26 module + `.`）；②测试计数——workspace 级全量与包级 `-p` 求和不可混写；③复跑对账一律走 `tools/check-test-counts.mjs`（基线作为默认参数钉在脚本内），不再手抄。
2. **写后必验**：任何对计划/文档的脚本化订正，替换后必须 grep 验证目标串已变、plan-status --check 必跑。
   - **折叠/声明以 grep + git status 逐条实证**（WI14 增补，WI13 round-2 两振）：「script exit 0」≠「edit landed」——评审声明的每条 claimed fold（折叠/落盘项）必须对 fold 本体逐条 grep 实证内容在盘，工作区态必须 `git status` 实证（staged 未提交 ≠ 已提交；delta 编辑后 HEAD 未动即未落定）。反例：WI13 评审 round-2 记「B 实际未折叠——Phase 2 原四 bullet 无勘误指令，Draft Review Record 记载与文件不符（评审抓出）；delta 编辑 staged 未提交（HEAD 仍 b1379d9）」（WI13 计划 `## Draft Review Record` :122）；round-3 复核 A/B 折叠实证通过（:125）为正例形。
3. **token 纯度**：写入计划的 payload/base 须为纯 `[0-9a-f]{64}`；来源变量文件不得夹带标签文本。
4. **门禁前置**：交付前本地预跑 `moon fmt`（行尾空格）与 pre-commit 同族检查，避免交付被卡。

## 晋级路径
AGENTS 规则 9：本 lesson 为第一环；check 脚本（tools/check-test-counts.mjs 实跑四 target 对账）待复发面收敛后立项（ISS-0044 载体）。
